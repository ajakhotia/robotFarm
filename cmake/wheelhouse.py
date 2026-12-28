"""Fills robotFarm's wheelhouse, the flat directory of wheels pip and uv install from.

pack:    builds a wheel from installed import packages and modules (glob patterns under a
         directory), for bindings whose project installs them instead of producing a wheel. With
         no patterns it builds an empty wheel, which aliases a distribution through --requires.
adopt:   takes the wheel of a distribution that suits this interpreter, given as a file or in a
         directory of wheels, prebuilt or built from source, and republishes it under robotFarm's
         name and version. It can drop bundled copies of libraries robotFarm installs and add the
         prefix to the RPATH of the shared objects, so they load robotFarm's copies instead.
extract: installs the C++ side of a wheel (its headers, libraries and CMake package) into the prefix,
         for a project whose only build is its wheel. The wheel is then adopted without the libraries.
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
import zipfile

import packaging.tags
from packaging.utils import canonicalize_name, parse_wheel_filename


def site_packages(prefix, directory):
    python = f"python{sys.version_info.major}.{sys.version_info.minor}"
    return pathlib.Path(prefix, "lib", python, directory)


def add_rpath(tree, rpath):
    patchelf = pathlib.Path(sys.prefix, "bin", "patchelf")
    for path in tree.rglob("*"):
        if not path.is_file():
            continue
        with open(path, "rb") as file:
            is_elf = file.read(4) == b"\x7fELF"
        if is_elf:
            subprocess.run([patchelf, "--add-rpath", rpath, path], check=True)


def pack(name, version, requirements, root, patterns, pure, rpath, outdir):
    interpreter = f"cp{sys.version_info.major}{sys.version_info.minor}"
    platform = sysconfig.get_platform().replace("-", "_").replace(".", "_")
    tag = "py3-none-any" if pure else f"{interpreter}-{interpreter}{sys.abiflags}-{platform}"
    distribution = name.replace("-", "_")

    with tempfile.TemporaryDirectory() as staging:
        for pattern in patterns:
            matches = sorted(root.glob(pattern))
            if not matches:
                sys.exit(f"{pattern} matches nothing under {root}.")
            for path in matches:
                target = pathlib.Path(staging, path.relative_to(root))
                if path.is_dir():
                    shutil.copytree(path, target, ignore=shutil.ignore_patterns("__pycache__"))
                else:
                    target.parent.mkdir(parents=True, exist_ok=True)
                    shutil.copy2(path, target)
        if rpath:
            add_rpath(pathlib.Path(staging), rpath)

        dist_info = pathlib.Path(staging, f"{distribution}-{version}.dist-info")
        dist_info.mkdir()
        metadata = ["Metadata-Version: 2.1", f"Name: {name}", f"Version: {version}"]
        metadata += [f"Requires-Dist: {requirement}" for requirement in requirements]
        (dist_info / "METADATA").write_text("\n".join(metadata) + "\n")
        (dist_info / "WHEEL").write_text(
            "Wheel-Version: 1.0\n"
            "Generator: robotFarm\n"
            f"Root-Is-Purelib: {str(pure).lower()}\n"
            f"Tag: {tag}\n")

        pathlib.Path(outdir).mkdir(parents=True, exist_ok=True)
        subprocess.run([sys.executable, "-m", "wheel", "pack", "--dest-dir", outdir, staging],
                       check=True)


def find_wheel(distribution, source):
    supported = set(packaging.tags.sys_tags())
    wheels = [wheel for wheel in (sorted(source.glob("*.whl")) if source.is_dir() else [source])
              if parse_wheel_filename(wheel.name)[0] == canonicalize_name(distribution)
              and supported & parse_wheel_filename(wheel.name)[3]]
    if len(wheels) != 1:
        sys.exit(f"Expected one {distribution} wheel for this interpreter in {source}, found {wheels}.")
    return wheels[0]


def extract(name, root, prefix, patterns, source):
    with zipfile.ZipFile(find_wheel(name, source)) as wheel, \
            tempfile.TemporaryDirectory() as staging:
        wheel.extractall(staging)
        for pattern in patterns:
            matches = sorted(pathlib.Path(staging, root).glob(pattern))
            if not matches:
                sys.exit(f"{pattern} matches nothing under {root} of the {name} wheel.")
            for path in matches:
                target = prefix / path.relative_to(pathlib.Path(staging, root))
                if path.is_dir():
                    shutil.copytree(path, target, dirs_exist_ok=True)
                else:
                    target.parent.mkdir(parents=True, exist_ok=True)
                    shutil.copy2(path, target)


def adopt(name, version, rpath, exclude, upstream, source, outdir):
    upstream_wheel = find_wheel(upstream, source)
    distribution = name.replace("-", "_")
    with tempfile.TemporaryDirectory() as staging:
        subprocess.run([sys.executable, "-m", "wheel", "unpack", "--dest", staging, upstream_wheel],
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
        for pattern in exclude:
            for bundled in tree.rglob(pattern):
                bundled.unlink()
        if rpath:
            add_rpath(tree, rpath)
        pathlib.Path(outdir).mkdir(parents=True, exist_ok=True)
        subprocess.run([sys.executable, "-m", "wheel", "pack", "--dest-dir", outdir, tree],
                       check=True)


def publish(uv, wheelhouse, dist):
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

        subprocess.run([uv, "pip", "install", "--python", sys.executable,
                        "--find-links", wheelhouse, *published], check=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    verbs = parser.add_subparsers(dest="verb", required=True)

    pack_parser = verbs.add_parser("pack")
    pack_parser.add_argument("--name", required=True, help="Distribution name, as on PyPI.")
    pack_parser.add_argument("--version", required=True)
    pack_parser.add_argument("--requires", action="append", default=[], help="A requirement.")
    pack_root = pack_parser.add_mutually_exclusive_group()
    pack_root.add_argument("--prefix", type=pathlib.Path,
                           help="Install prefix whose site-packages holds the packages.")
    pack_root.add_argument("--root", type=pathlib.Path, help="Directory holding the packages.")
    pack_parser.add_argument("--site-directory", default="site-packages",
                             help="Name of --prefix's site directory, such as dist-packages.")
    pack_parser.add_argument("--pure", action="store_true", help="Pure Python, for any platform.")
    pack_parser.add_argument("--rpath", help="Directory to add to the RPATH.")
    pack_parser.add_argument("--outdir", required=True)
    pack_parser.add_argument("patterns", nargs="*", help="Packages and modules, as glob patterns.")

    adopt_parser = verbs.add_parser("adopt")
    adopt_parser.add_argument("--name", required=True, help="Distribution name, as on PyPI.")
    adopt_parser.add_argument("--version", required=True)
    adopt_parser.add_argument("--upstream-name", help="Distribution name of the prebuilt wheel, "
                              "when it differs from --name.")
    adopt_parser.add_argument("--rpath", help="Directory to add to the RPATH.")
    adopt_parser.add_argument("--exclude", action="append", default=[],
                              help="Glob of bundled files to drop, such as libOpen3D.so*.")
    adopt_parser.add_argument("--outdir", required=True, type=pathlib.Path)
    adopt_parser.add_argument("source", type=pathlib.Path, help="A wheel, or a directory of them.")

    extract_parser = verbs.add_parser("extract")
    extract_parser.add_argument("--name", required=True, help="Distribution name of the wheel.")
    extract_parser.add_argument("--root", required=True,
                                help="Directory in the wheel laid out like an install prefix.")
    extract_parser.add_argument("--prefix", required=True, type=pathlib.Path)
    extract_parser.add_argument("source", type=pathlib.Path, help="A wheel, or a directory of them.")
    extract_parser.add_argument("patterns", nargs="+",
                                help="What to install, as glob patterns under --root.")

    publish_parser = verbs.add_parser("publish")
    publish_parser.add_argument("--uv", required=True, help="The uv executable to install with.")
    publish_parser.add_argument("wheelhouse", type=pathlib.Path)
    publish_parser.add_argument("dist", type=pathlib.Path, help="Directory of built wheels.")

    arguments = parser.parse_args()
    if arguments.verb == "pack":
        if arguments.patterns and not (arguments.root or arguments.prefix):
            parser.error("pack needs --root or --prefix to find its patterns.")
        root = arguments.root
        if arguments.prefix:
            root = site_packages(arguments.prefix, arguments.site_directory)
        pack(arguments.name, arguments.version, arguments.requires, root, arguments.patterns,
             arguments.pure, arguments.rpath, arguments.outdir)
    elif arguments.verb == "adopt":
        adopt(arguments.name, arguments.version, arguments.rpath, arguments.exclude,
              arguments.upstream_name or arguments.name, arguments.source, arguments.outdir)
    elif arguments.verb == "extract":
        extract(arguments.name, arguments.root, arguments.prefix, arguments.patterns,
                arguments.source)
    else:
        publish(arguments.uv, arguments.wheelhouse, arguments.dist)


if __name__ == "__main__":
    main()
