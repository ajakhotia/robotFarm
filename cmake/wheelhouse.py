"""Fills robotFarm's wheelhouse, the flat directory of wheels pip and uv install from.

pack:    builds a wheel from import packages installed under a prefix, for bindings whose
         project installs a module instead of producing a wheel.
rename:  renames the wheels of a directory to another distribution name and version, for
         projects whose wheel name or version cannot be configured.
adopt:   takes the wheel of a distribution that suits this interpreter from a directory of
         prebuilt wheels and republishes it under robotFarm's name and version, optionally adding
         a directory to the RPATH of its shared objects, for vendors that ship only wheels.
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

import packaging.tags
from packaging.utils import canonicalize_name, parse_wheel_filename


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


def rewrite(wheel, outdir, name, version, rpath=None):
    distribution = name.replace("-", "_")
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
        if rpath:
            patchelf = pathlib.Path(sys.prefix, "bin", "patchelf")
            for shared_object in tree.rglob("*.so*"):
                subprocess.run([patchelf, "--add-rpath", rpath, shared_object], check=True)
        pathlib.Path(outdir).mkdir(parents=True, exist_ok=True)
        subprocess.run([sys.executable, "-m", "wheel", "pack", "--dest-dir", outdir, tree],
                       check=True)


def rename(name, version, dist):
    for wheel in sorted(dist.glob("*.whl")):
        rewrite(wheel, dist, name, version)
        wheel.unlink()


def adopt(name, version, rpath, upstream, source, outdir):
    supported = set(packaging.tags.sys_tags())
    wheels = [wheel for wheel in sorted(source.glob("*.whl"))
              if parse_wheel_filename(wheel.name)[0] == canonicalize_name(upstream)
              and supported & parse_wheel_filename(wheel.name)[3]]
    if len(wheels) != 1:
        sys.exit(f"Expected one {upstream} wheel for this interpreter in {source}, found {wheels}.")
    rewrite(wheels[0], outdir, name, version, rpath)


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

    adopt_parser = verbs.add_parser("adopt")
    adopt_parser.add_argument("--name", required=True, help="Distribution name, as on PyPI.")
    adopt_parser.add_argument("--version", required=True)
    adopt_parser.add_argument("--upstream-name", help="Distribution name of the prebuilt wheel, "
                              "when it differs from --name.")
    adopt_parser.add_argument("--rpath", help="Directory to add to the RPATH.")
    adopt_parser.add_argument("--outdir", required=True, type=pathlib.Path)
    adopt_parser.add_argument("source", type=pathlib.Path, help="Directory of prebuilt wheels.")

    publish_parser = verbs.add_parser("publish")
    publish_parser.add_argument("wheelhouse", type=pathlib.Path)
    publish_parser.add_argument("dist", type=pathlib.Path, help="Directory of built wheels.")

    arguments = parser.parse_args()
    if arguments.verb == "pack":
        pack(arguments.name, arguments.version, arguments.requires, arguments.prefix,
             arguments.packages, arguments.outdir)
    elif arguments.verb == "rename":
        rename(arguments.name, arguments.version, arguments.dist)
    elif arguments.verb == "adopt":
        adopt(arguments.name, arguments.version, arguments.rpath,
              arguments.upstream_name or arguments.name, arguments.source, arguments.outdir)
    else:
        publish(arguments.wheelhouse, arguments.dist)


if __name__ == "__main__":
    main()
