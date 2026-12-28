"""Compiles the network with TensorRT from within PyTorch, and runs it on the GPU."""

import torch
import torch_tensorrt

from example_project.models.small_network import SmallNetwork


def main() -> None:
    network = SmallNetwork().eval()
    image = torch.rand(SmallNetwork.input_shape)
    with torch.inference_mode():
        cpu_scores = network(image)

    # require_full_compilation: fail if TensorRT cannot run a part of the network.
    # decompose_attention: GPUs older than CUDA capability 8.0 lack TensorRT's attention layer.
    tensorrt_network = torch_tensorrt.compile(
        network.cuda(), ir="dynamo", inputs=[image.cuda()], min_block_size=1,
        require_full_compilation=True, decompose_attention=True)

    with torch.inference_mode():
        gpu_scores = tensorrt_network(image.cuda())
    torch.testing.assert_close(gpu_scores.cpu(), cpu_scores, rtol=1e-3, atol=1e-3)
    print("Torch-TensorRT on the GPU matches the CPU.")


if __name__ == "__main__":
    main()
