"""Runs an ONNX file on the GPU with ONNX Runtime, through CUDA and through TensorRT."""

import argparse

import numpy as np
import onnxruntime

from example_project.models.small_network import SmallNetwork


def run(model_path: str, provider: str, image: np.ndarray) -> np.ndarray:
    options = onnxruntime.SessionOptions()
    if provider != "CPUExecutionProvider":
        # ONNX Runtime otherwise runs what the GPU cannot on the CPU, without an error.
        options.add_session_config_entry("session.disable_cpu_ep_fallback", "1")
    session = onnxruntime.InferenceSession(model_path, options, providers=[provider])
    return session.run(None, {"image": image})[0]


def main(model_path: str) -> None:
    image = np.random.default_rng(0).random(SmallNetwork.input_shape, dtype=np.float32)
    cpu_scores = run(model_path, "CPUExecutionProvider", image)

    for provider in ["CUDAExecutionProvider", "TensorrtExecutionProvider"]:
        gpu_scores = run(model_path, provider, image)
        np.testing.assert_allclose(gpu_scores, cpu_scores, rtol=1e-3, atol=1e-3)
        print(f"ONNX Runtime with {provider} matches the CPU.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--model", required=True, help="The network to run, an ONNX file.")
    main(parser.parse_args().model)
