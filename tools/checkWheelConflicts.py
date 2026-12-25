"""Fails when installing Python packages beside robotFarm's wheels would load a second copy of a
library robotFarm provides.

Each consumer is resolved, dependencies included, against the wheelhouse and its constraints.
pip resolves here because its choice between those wheels and PyPI's is what is under test.
Every resolved wheel that robotFarm did not build is then inspected against what robotFarm ships,
the prefix's libraries and the contents of its wheels; a conflict is a shared object that

- carries the soname of a library robotFarm's objects load (one copy wins, the others break),
- is a copy of a library robotFarm ships, or
- exports C++ symbols a library of robotFarm exports (a compiled-in copy).

The core runtime (glibc, libstdc++, libgcc) and header-only code are not counted.
"""

import argparse
import json
import pathlib
import re
import subprocess
import sys
import tempfile
import zipfile
from collections import defaultdict

RUNTIME = re.compile(r"^(ld-linux|libc|libm|libdl|libpthread|librt|libutil|libstdc\+\+|libgcc_s)\b")
# Header-only code (the C++ standard library, pybind11) that any C++ object may export.
HEADER_ONLY = re.compile(r"^_ZNK?(St|9__gnu_cxx|10__cxxabiv1|8pybind11)")


def is_elf(path):
    with open(path, "rb") as stream:
        return stream.read(4) == b"\x7fELF"


def soname(path):
    out = subprocess.run(["readelf", "-d", str(path)], capture_output=True, text=True).stdout
    match = re.search(r"\(SONAME\)\s+Library soname: \[(.+)\]", out)
    return match.group(1) if match else path.name


def stem(name):
    """libfoo-1a2b3c4d.so.1.2 and libfoo.so.1 both become foo."""
    return re.sub(r"(-[0-9a-f]{8})?\.so(\.[0-9.]+)?$", "", re.sub(r"^lib", "", name))


def cxx_symbols(path):
    out = subprocess.run(["nm", "-D", "--defined-only", str(path)], capture_output=True,
                         text=True).stdout
    return {fields[2] for fields in map(str.split, out.splitlines())
            if len(fields) == 3 and fields[1] == "T" and fields[2].startswith("_ZN")
            and not HEADER_ONLY.match(fields[2])}


def shared_objects(tree):
    for path in tree.rglob("*.so*"):
        if path.is_file() and not path.is_symlink() and is_elf(path):
            yield path


def provided(prefix, wheelhouse, scratch):
    """Sonames robotFarm builds, sonames they load, and the C++ symbols they export."""
    shipped = scratch / "shipped"
    for wheel in wheelhouse.glob("*.whl"):
        zipfile.ZipFile(wheel).extractall(shipped / wheel.name)
    built, loaded, symbols = {}, set(), {}
    for library in [*shared_objects(prefix), *shared_objects(shipped)]:
        name = soname(library)
        built[stem(name)] = name
        for symbol in cxx_symbols(library):
            symbols[symbol] = name
        out = subprocess.run(["ldd", str(library)], capture_output=True, text=True).stdout
        loaded |= {line.split()[0] for line in out.splitlines() if "=>" in line}
    loaded = {name for name in loaded if not RUNTIME.match(name)}
    return built, loaded, symbols


def resolve(python, wheelhouse, consumers, scratch):
    venv = scratch / "venv"
    subprocess.run([python, "-m", "venv", venv], check=True)
    report = scratch / "report.json"
    subprocess.run([venv / "bin" / "python", "-m", "pip", "install", "--quiet", "--dry-run",
                    "--ignore-installed", "--report", report, "--find-links", wheelhouse,
                    "--constraint", wheelhouse / "constraints.txt", *consumers], check=True)
    return json.loads(report.read_text())["install"]


def download(url, scratch):
    """Fetches a wheel through pip, which retries dropped connections."""
    subprocess.run([scratch / "venv" / "bin" / "python", "-m", "pip", "download", "--quiet",
                    "--no-deps", "--dest", scratch / "downloads", url], check=True)
    return next((scratch / "downloads").iterdir())


def inspect(wheel, scratch, built, loaded, symbols):
    findings = []
    with zipfile.ZipFile(wheel) as archive:
        for member in archive.namelist():
            if ".so" not in member.rsplit("/", 1)[-1]:
                continue
            path = pathlib.Path(archive.extract(member, scratch / "unpacked"))
            if not is_elf(path):
                continue
            name = soname(path)
            if name in loaded or name in built.values():
                findings.append(f"{member}: soname {name} is robotFarm's")
            elif stem(name) in built:
                findings.append(f"{member}: a copy of {built[stem(name)]}")
            else:
                shared = defaultdict(int)
                for symbol in cxx_symbols(path) & symbols.keys():
                    shared[symbols[symbol]] += 1
                findings += [f"{member}: exports {count} symbols of {library}"
                             for library, count in sorted(shared.items())]
    return findings


def main():
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--prefix", type=pathlib.Path, default=pathlib.Path("/opt/robotFarm"))
    parser.add_argument("--python", default="python3.14")
    parser.add_argument("consumers", nargs="+", help="Requirements to install, such as open3d.")
    arguments = parser.parse_args()
    wheelhouse = arguments.prefix / "share" / "robotFarm" / "wheels"

    conflicts = {}
    with tempfile.TemporaryDirectory() as directory:
        scratch = pathlib.Path(directory)
        built, loaded, symbols = provided(arguments.prefix, wheelhouse, scratch)
        for item in resolve(arguments.python, wheelhouse, arguments.consumers, scratch):
            metadata, url = item["metadata"], item["download_info"]["url"]
            if "+robotfarm" in metadata["version"] or not url.endswith(".whl"):
                continue
            wheel = download(url, scratch)
            findings = inspect(wheel, scratch, built, loaded, symbols)
            if findings:
                conflicts[f"{metadata['name']} {metadata['version']}"] = findings
            wheel.unlink()

    for distribution, findings in sorted(conflicts.items()):
        print(f"{distribution}:")
        print("\n".join(f"  {finding}" for finding in findings))
    print(f"{len(conflicts)} conflicting distributions for {' '.join(arguments.consumers)}.")
    sys.exit(1 if conflicts else 0)


if __name__ == "__main__":
    main()
