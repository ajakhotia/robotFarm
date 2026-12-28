"""Runs each Python program of this project. A program fails if the GPU disagrees with the CPU."""

import cv2
import numpy as np
import onnxruntime
import pytest

from example_project.inference import onnx_runtime, pytorch, torch_tensorrt
from example_project.models import export_onnx
from example_project.models.small_network import SmallNetwork


# pytest calls a fixture for every test that names it as a parameter, and passes the result.
# tmp_path is a fixture of pytest's own: an empty directory for each test.
@pytest.fixture
def model_path(tmp_path) -> str:
    path = str(tmp_path / "smallNetwork.onnx")
    export_onnx.main(path)
    return path


def test_pytorch_on_the_gpu_matches_the_cpu():
    pytorch.main()


def test_torch_tensorrt_matches_the_cpu():
    torch_tensorrt.main()


def test_onnx_runtime_on_the_gpu_matches_the_cpu(model_path):
    onnx_runtime.main(model_path)


def test_opencv_matches_onnx_runtime(model_path):
    image = np.random.default_rng(0).random(SmallNetwork.input_shape, dtype=np.float32)
    session = onnxruntime.InferenceSession(model_path, providers=["CPUExecutionProvider"])
    expected_scores = session.run(None, {"image": image})[0]

    network = cv2.dnn.readNetFromONNX(model_path)
    network.setInput(image)
    scores = network.forward()

    np.testing.assert_allclose(scores, expected_scores, rtol=1e-3, atol=1e-3)
