"""Runs the network on the GPU with PyTorch, as written and compiled by torch.compile."""

import torch

from example_project.models.small_network import SmallNetwork


@torch.inference_mode()
def main() -> None:
    network = SmallNetwork().eval()
    image = torch.rand(SmallNetwork.input_shape)
    cpu_scores = network(image)

    gpu_network = network.cuda()
    gpu_scores = gpu_network(image.cuda())
    torch.testing.assert_close(gpu_scores.cpu(), cpu_scores, rtol=1e-3, atol=1e-3)
    print("PyTorch on the GPU matches the CPU.")

    compiled_network = torch.compile(gpu_network, fullgraph=True)
    compiled_scores = compiled_network(image.cuda())
    torch.testing.assert_close(compiled_scores.cpu(), cpu_scores, rtol=1e-3, atol=1e-3)
    print("torch.compile on the GPU matches the CPU.")


if __name__ == "__main__":
    main()
