"""Writes the network to an ONNX file, which ONNX Runtime and the C++ engine load."""

import sys

import torch

from example_project.models.small_network import SmallNetwork


def main(model_path: str) -> None:
    torch.manual_seed(0)
    network = SmallNetwork().eval()
    image = torch.rand(SmallNetwork.input_shape)

    torch.onnx.export(
        network, (image,), model_path, input_names=["image"], output_names=["scores"],
        dynamo=True, external_data=False)
    print(f"Wrote {model_path}.")


if __name__ == "__main__":
    main(sys.argv[1])
