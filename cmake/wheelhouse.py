"""Fills robotFarm's wheelhouse, the flat directory of wheels pip and uv install from.

pack:    builds a wheel from import packages installed under a prefix, for bindings whose
         project installs a module instead of producing a wheel.
rename:  renames the wheels of a directory to another distribution name and version, for
         projects whose wheel name or version cannot be configured.
publish: copies a directory of wheels into the wheelhouse and installs them into the running
         interpreter, so later wheels can build against them. The wheelhouse's constraints.txt
         pins every distribution to its robotFarm version, since pip otherwise prefers a newer
         release on PyPI.
"""

import argparse
import fcntl
import pathlib
import shutil
import subprocess
import sys
import sysconfig
import tempfile

from packaging.utils import parse_wheel_filename


def pack(name, version, requirements, prefix, packages, outdir):
    python = f"python{sys.version_info.major}.{sys.version_info.minor}"
    site_packages = pathlib.Path(prefix, "lib", python, "site-packages")
    interpreter = f"cp{sys.version_info.major}{sys.version_info.minor}"
    platform = sysconfig.get_platform().replace("-", "_").replace(".", "_")
    distribution = name.replace("-", "_")

    with tempfile.TemporaryDirectory() as staging:
        for package in packages:
            shutil.copytree(site_packages / package, pathlib.Path(staging, package),
                            ignore=shutil.ignore_patterns("__pycache__"))

        dist_info = pathlib.Path(staging, f"{distribution}-{version}.dist-info")
        dist_info.mkdir()
        metadata = ["Metadata-Version: 2.1", f"Name: {name}", f"Version: {version}"]
        metadata += [f"Requires-Dist: {requirement}" for requirement in requirements]
        (dist_info / "METADATA").write_text("\n".join(metadata) + "\n")
        (dist_info / "WHEEL").write_text(
            "Wheel-Version: 1.0\n"
            "Generator: robotFarm\n"
            "Root-Is-Purelib: false\n"
            f"Tag: {interpreter}-{interpreter}{sys.abiflags}-{platform}\n")

        pathlib.Path(outdir).mkdir(parents=True, exist_ok=True)
        subprocess.run([sys.executable, "-m", "wheel", "pack", "--dest-dir", outdir, staging],
                       check=True)


def rename(name, version, dist):
    distribution = name.replace("-", "_")
    for wheel in sorted(dist.glob("*.whl")):
        with tempfile.TemporaryDirectory() as staging:
            subprocess.run([sys.executable, "-m", "wheel", "unpack", "--dest", staging, wheel],
                           check=True)
            tree = next(pathlib.Path(staging).iterdir())
            dist_info = next(tree.glob("*.dist-info"))
            metadata = dist_info / "METADATA"
            lines = metadata.read_text().splitlines(keepends=True)
            lines = [f"Name: {name}\n" if line.startswith("Name: ") else
                     f"Version: {version}\n" if line.startswith("Version: ") else line
                     for line in lines]
            metadata.write_text("".join(lines))
            dist_info.rename(tree / f"{distribution}-{version}.dist-info")
            wheel.unlink()
            subprocess.run([sys.executable, "-m", "wheel", "pack", "--dest-dir", dist, tree],
                           check=True)


def publish(wheelhouse, dist):
    wheels = sorted(dist.glob("*.whl"))
    if not wheels:
        sys.exit(f"No wheels in {dist}.")

    # Projects build in parallel and share the wheelhouse and this interpreter.
    with open(pathlib.Path(sys.prefix, ".robotFarmLock"), "w") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        wheelhouse.mkdir(parents=True, exist_ok=True)
        published = [shutil.copy2(wheel, wheelhouse) for wheel in wheels]

        pins = sorted("{}=={}".format(*parse_wheel_filename(wheel.name)[:2])
                      for wheel in wheelhouse.glob("*.whl"))
        (wheelhouse / "constraints.txt").write_text("\n".join(pins) + "\n")

        subprocess.run([sys.executable, "-m", "pip", "install", "--find-links", wheelhouse,
                        *published], check=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    verbs = parser.add_subparsers(dest="verb", required=True)

    pack_parser = verbs.add_parser("pack")
    pack_parser.add_argument("--name", required=True, help="Distribution name, as on PyPI.")
    pack_parser.add_argument("--version", required=True)
    pack_parser.add_argument("--requires", action="append", default=[], help="A requirement.")
    pack_parser.add_argument("--prefix", required=True, help="Install prefix of the packages.")
    pack_parser.add_argument("--outdir", required=True)
    pack_parser.add_argument("packages", nargs="+", help="Import package directories.")

    rename_parser = verbs.add_parser("rename")
    rename_parser.add_argument("--name", required=True, help="Distribution name, as on PyPI.")
    rename_parser.add_argument("--version", required=True)
    rename_parser.add_argument("dist", type=pathlib.Path, help="Directory of built wheels.")

    publish_parser = verbs.add_parser("publish")
    publish_parser.add_argument("wheelhouse", type=pathlib.Path)
    publish_parser.add_argument("dist", type=pathlib.Path, help="Directory of built wheels.")

    arguments = parser.parse_args()
    if arguments.verb == "pack":
        pack(arguments.name, arguments.version, arguments.requires, arguments.prefix,
             arguments.packages, arguments.outdir)
    elif arguments.verb == "rename":
        rename(arguments.name, arguments.version, arguments.dist)
    else:
        publish(arguments.wheelhouse, arguments.dist)


if __name__ == "__main__":
    main()
