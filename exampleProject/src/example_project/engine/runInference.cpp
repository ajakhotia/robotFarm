#include "inferenceEngine.hpp"

#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <exception>
#include <functional>
#include <iostream>
#include <numeric>
#include <random>
#include <span>
#include <stdexcept>
#include <vector>

namespace
{
/// @brief The largest difference allowed between a GPU's result and the CPU's.
constexpr auto kTolerance = 1e-3F;

std::vector<float> randomInput(const std::size_t size)
{
  auto generator = std::mt19937{0U};
  auto distribution = std::uniform_real_distribution<float>{0.0F, 1.0F};
  auto input = std::vector<float>(size);
  std::ranges::generate(input, [&] { return distribution(generator); });
  return input;
}

float largestDifference(const std::vector<float>& left, const std::vector<float>& right)
{
  return std::transform_reduce(
    left.begin(),
    left.end(),
    right.begin(),
    0.0F,
    [](const float a, const float b) { return std::max(a, b); },
    [](const float a, const float b) { return std::abs(a - b); });
}

}  // namespace

/// Runs a network on the GPU and checks the result against the CPU's.
int main(int argc, char* argv[])
{
  using example_project::InferenceEngine;
  using example_project::Provider;

  const auto arguments = std::span{argv, static_cast<std::size_t>(argc)};
  if(arguments.size() != 3)
  {
    std::cerr << "Usage: runInference <model.onnx> <cuda|tensorrt>" << std::endl;
    return EXIT_FAILURE;
  }

  try
  {
    auto cpuEngine = InferenceEngine{arguments[1], Provider::Cpu};
    auto gpuEngine =
      InferenceEngine{arguments[1], example_project::providerFromName(arguments[2])};

    const auto input = randomInput(cpuEngine.inputSize());
    const auto difference = largestDifference(gpuEngine.run(input), cpuEngine.run(input));

    if(not(difference <= kTolerance))
    {
      throw std::runtime_error{"The GPU's result differs from the CPU's."};
    }

    std::cout << "C++ with " << arguments[2] << " matches the CPU. Largest difference: "
              << difference << std::endl;
    return EXIT_SUCCESS;
  }
  catch(const std::exception& error)
  {
    std::cerr << error.what() << std::endl;
    return EXIT_FAILURE;
  }
}
