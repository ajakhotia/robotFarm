#pragma once

#include <cstddef>
#include <cstdint>
#include <filesystem>
#include <onnxruntime_cxx_api.h>
#include <string>
#include <string_view>
#include <vector>

namespace example_project::engine
{

/// @brief What runs a network: the processor, or the GPU through CUDA or TensorRT.
enum class Provider : std::uint8_t
{
  Cpu,
  Cuda,
  TensorRt
};

/// @brief Converts to a Provider from its name: `cpu`, `cuda` or `tensorrt`.
///
/// @throws std::invalid_argument for any other name.
[[nodiscard]] Provider providerFromName(std::string_view name);

/// @brief Runs a neural network stored in an ONNX file.
///
/// The network must have one input and one output, both of type float and of fixed shape.
///
/// Example:
///
///     auto engine = InferenceEngine{"resources/smallNetwork.onnx", Provider::Cuda};
///     const auto output = engine.run(std::vector<float>(engine.inputSize()));
class InferenceEngine
{
public:
  /// @brief Loads the network and prepares it to run on @p provider.
  ///
  /// @throws std::exception if the GPU cannot run every part of the network. ONNX Runtime would
  /// otherwise run those parts on the CPU without saying so.
  InferenceEngine(const std::filesystem::path& modelPath, Provider provider);

  /// @brief The number of values the network takes as input.
  [[nodiscard]] std::size_t inputSize() const noexcept;

  /// @brief Runs the network once and returns its output.
  ///
  /// @throws std::invalid_argument if @p input does not hold inputSize() values.
  [[nodiscard]] std::vector<float> run(std::vector<float> input);

private:
  /// ONNX Runtime's logging and threads. Every session needs one.
  Ort::Env mEnvironment;

  /// The loaded network.
  Ort::Session mSession;

  std::string mInputName;

  std::string mOutputName;

  /// The size of each dimension of the input, for example {1, 3, 32, 32}.
  std::vector<std::int64_t> mInputShape;

  std::size_t mInputSize;
};

} // namespace example_project::engine
