"""Runs the C++ program runInference once for each way to use the GPU."""

import argparse
import subprocess
import sys
from pathlib import Path


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--model", required=True, help="The network to run, an ONNX file.")
    model_path = parser.parse_args().model

    # CMake puts the C++ programs beside the Python interpreter, in build/bin and in install/bin.
    program = Path(sys.prefix) / "bin" / "runInference"
    if not program.exists():
        sys.exit(f"{program} does not exist. Build the project with cmake and start this program "
                 "from build/bin or install/bin.")

    for provider in ["cuda", "tensorrt"]:
        subprocess.run([program, "--model", model_path, "--provider", provider], check=True)


if __name__ == "__main__":
    main()
