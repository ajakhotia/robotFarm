"""The network every example in this project runs."""

import torch
from torch import nn


class SmallNetwork(nn.Module):
    """A convolution followed by attention, the building blocks of most vision networks."""

    input_shape = (1, 3, 32, 32)

    def __init__(self) -> None:
        super().__init__()
        self.convolution = nn.Conv2d(3, 16, kernel_size=8, stride=8)
        self.attention = nn.MultiheadAttention(16, num_heads=2, batch_first=True)
        self.classifier = nn.Linear(16, 10)

    def forward(self, image: torch.Tensor) -> torch.Tensor:
        patches = self.convolution(image).relu().flatten(2).transpose(1, 2)
        attended, _ = self.attention(patches, patches, patches, need_weights=False)
        return self.classifier(attended.mean(dim=1))
