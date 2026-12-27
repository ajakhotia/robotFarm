"""Runs an ONNX file on the GPU with this project's own C++ engine."""

import sys

import numpy as np

from example_project.engine.bindings import InferenceEngine
from example_project.models.small_network import SmallNetwork


def main(model_path: str) -> None:
    image = np.random.default_rng(0).random(SmallNetwork.input_shape, dtype=np.float32)
    cpu_scores = InferenceEngine(model_path, "cpu").run(image)

    for provider in ["cuda", "tensorrt"]:
        gpu_scores = InferenceEngine(model_path, provider).run(image)
        np.testing.assert_allclose(gpu_scores, cpu_scores, rtol=1e-3, atol=1e-3)
        print(f"The C++ engine with {provider} matches the CPU.")


if __name__ == "__main__":
    main(sys.argv[1])
