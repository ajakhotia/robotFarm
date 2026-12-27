#pragma once

#include <cstdint>
#include <filesystem>
#include <memory>
#include <span>
#include <string_view>
#include <vector>

namespace example_project
{
/// @brief The hardware and library that run a network.
enum class Provider : std::uint8_t
{
  Cpu,
  Cuda,
  TensorRt
};

/// @brief Converts to a Provider from its name: "cpu", "cuda" or "tensorrt".
///
/// @throws std::invalid_argument for any other name.
[[nodiscard]] Provider providerFromName(std::string_view name);

/// @brief Runs an ONNX network that has one input and one output, both float and of fixed shape.
class InferenceEngine
{
public:
  /// @brief Loads the network and prepares it for the provider.
  ///
  /// @throws std::exception if a GPU provider cannot run every operation of the network. ONNX
  /// Runtime would otherwise run the rest on the CPU without an error.
  InferenceEngine(const std::filesystem::path& modelPath, Provider provider);

  InferenceEngine(const InferenceEngine&) = delete;
  InferenceEngine(InferenceEngine&&) noexcept;
  ~InferenceEngine();

  InferenceEngine& operator=(const InferenceEngine&) = delete;
  InferenceEngine& operator=(InferenceEngine&&) noexcept;

  /// @brief The number of values the network takes as input.
  [[nodiscard]] std::size_t inputSize() const noexcept;

  /// @brief Runs the network once.
  ///
  /// @throws std::invalid_argument if the input does not hold inputSize() values.
  [[nodiscard]] std::vector<float> run(std::span<const float> input);

private:
  struct Implementation;
  std::unique_ptr<Implementation> mImplementation;
};

}  // namespace example_project
