#include <algorithm>
#include <boost/program_options.hpp>
#include <cmath>
#include <cstdlib>
#include <example_project/engine/inferenceEngine.hpp>
#include <exception>
#include <functional>
#include <iostream>
#include <random>
#include <ranges>
#include <string>
#include <vector>

namespace
{
namespace engine = example_project::engine;
namespace po = boost::program_options;

/// @brief The largest difference accepted between the GPU's result and the CPU's.
constexpr auto kTolerance = 1e-3F;

po::options_description cliOptions()
{
  auto options = po::options_description{
      "Runs a neural network on the GPU and compares the result with the CPU's"};

  options.add_options()("help,h", "Show this text.");
  options.add_options()(
      "model",
      po::value<std::string>()->required(),
      "The network to run, an ONNX file.");
  options.add_options()(
      "provider",
      po::value<std::string>()->required(),
      "What runs it on the GPU: cuda or tensorrt.");

  return options;
}

std::vector<float> randomInput(const std::size_t size)
{
  auto generator = std::mt19937{std::random_device{}()};
  auto distribution = std::uniform_real_distribution{0.0F, 1.0F};

  auto input = std::vector<float>(size);
  std::ranges::generate(input, [&] { return distribution(generator); });
  return input;
}

float largestDifference(const std::vector<float>& left, const std::vector<float>& right)
{
  const auto difference = [](const float leftValue, const float rightValue)
  { return std::abs(leftValue - rightValue); };

  return std::ranges::max(std::views::zip_transform(difference, left, right));
}

int runInference(const std::string& modelPath, const std::string& providerName)
{
  auto cpuEngine = engine::InferenceEngine{modelPath, engine::Provider::Cpu};
  auto gpuEngine = engine::InferenceEngine{modelPath, engine::providerFromName(providerName)};

  const auto input = randomInput(cpuEngine.inputSize());
  const auto difference = largestDifference(gpuEngine.run(input), cpuEngine.run(input));

  // Written this way around so that an invalid result (NaN) also fails.
  if(not(difference <= kTolerance))
  {
    std::cerr << "The result of " << providerName << " differs from the CPU's by " << difference
              << ".\n";
    return EXIT_FAILURE;
  }

  std::cout << "C++ with " << providerName << " matches the CPU.\n";
  return EXIT_SUCCESS;
}

} // namespace

int main(int argC, char** argV)
{
  try
  {
    const auto options = cliOptions();
    auto variableMap = po::variables_map{};
    po::store(po::parse_command_line(argC, argV, options), variableMap);

    if(variableMap.contains("help"))
    {
      std::cout << options;
      return EXIT_SUCCESS;
    }

    // Reports a required option that is missing.
    po::notify(variableMap);

    return runInference(
        variableMap.at("model").as<std::string>(),
        variableMap.at("provider").as<std::string>());
  }
  catch(const std::exception& exception)
  {
    std::cerr << exception.what() << '\n';
    return EXIT_FAILURE;
  }
}
