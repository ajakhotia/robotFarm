#include "inferenceEngine.hpp"

#include <array>
#include <format>
#include <onnxruntime_cxx_api.h>
#include <onnxruntime_session_options_config_keys.h>
#include <stdexcept>
#include <string>

namespace example_project
{
namespace
{
Ort::SessionOptions sessionOptions(const Provider provider)
{
  auto options = Ort::SessionOptions{};

  if(provider == Provider::Cpu)
  {
    return options;
  }

  options.AddConfigEntry(kOrtSessionOptionsDisableCPUEPFallback, "1");

  if(provider == Provider::Cuda)
  {
    options.AppendExecutionProvider_CUDA(OrtCUDAProviderOptions{});
    return options;
  }

  const auto& api = Ort::GetApi();
  OrtTensorRTProviderOptionsV2* tensorRtOptions = nullptr;
  Ort::ThrowOnError(api.CreateTensorRTProviderOptions(&tensorRtOptions));
  const auto owner = std::unique_ptr<OrtTensorRTProviderOptionsV2,
                                     decltype(api.ReleaseTensorRTProviderOptions)>{
    tensorRtOptions,
    api.ReleaseTensorRTProviderOptions};
  options.AppendExecutionProvider_TensorRT_V2(*owner);

  return options;
}

}  // namespace

struct InferenceEngine::Implementation
{
  Ort::Env mEnvironment;
  Ort::Session mSession;
  std::string mInputName;
  std::string mOutputName;
  std::vector<std::int64_t> mInputShape;
  std::size_t mInputSize;

  Implementation(const std::filesystem::path& modelPath, const Provider provider)
    : mEnvironment{ORT_LOGGING_LEVEL_WARNING, "exampleProject"}
    , mSession{mEnvironment, modelPath.c_str(), sessionOptions(provider)}
    , mInputName{mSession.GetInputNameAllocated(0, Ort::AllocatorWithDefaultOptions{}).get()}
    , mOutputName{mSession.GetOutputNameAllocated(0, Ort::AllocatorWithDefaultOptions{}).get()}
    , mInputShape{mSession.GetInputTypeInfo(0).GetTensorTypeAndShapeInfo().GetShape()}
    , mInputSize{mSession.GetInputTypeInfo(0).GetTensorTypeAndShapeInfo().GetElementCount()}
  {
  }
};

Provider providerFromName(const std::string_view name)
{
  if(name == "cpu")
  {
    return Provider::Cpu;
  }

  if(name == "cuda")
  {
    return Provider::Cuda;
  }

  if(name == "tensorrt")
  {
    return Provider::TensorRt;
  }

  throw std::invalid_argument{
    std::format("Unknown provider '{}'. Use 'cpu', 'cuda' or 'tensorrt'.", name)};
}

InferenceEngine::InferenceEngine(const std::filesystem::path& modelPath, const Provider provider)
  : mImplementation{std::make_unique<Implementation>(modelPath, provider)}
{
}

InferenceEngine::InferenceEngine(InferenceEngine&&) noexcept = default;

InferenceEngine::~InferenceEngine() = default;

InferenceEngine& InferenceEngine::operator=(InferenceEngine&&) noexcept = default;

std::size_t InferenceEngine::inputSize() const noexcept
{
  return mImplementation->mInputSize;
}

std::vector<float> InferenceEngine::run(const std::span<const float> input)
{
  if(input.size() != inputSize())
  {
    throw std::invalid_argument{
      std::format("The network takes {} values, but {} were given.", inputSize(), input.size())};
  }

  // ONNX Runtime reads the input through a non-const pointer and does not change it.
  const auto inputTensor = Ort::Value::CreateTensor<float>(
    Ort::MemoryInfo::CreateCpu(OrtArenaAllocator, OrtMemTypeDefault),
    const_cast<float*>(input.data()),
    input.size(),
    mImplementation->mInputShape.data(),
    mImplementation->mInputShape.size());

  const auto inputNames = std::array{mImplementation->mInputName.c_str()};
  const auto outputNames = std::array{mImplementation->mOutputName.c_str()};
  const auto outputTensors = mImplementation->mSession.Run(
    Ort::RunOptions{}, inputNames.data(), &inputTensor, 1, outputNames.data(), 1);

  const auto& outputTensor = outputTensors.front();
  const auto output = std::span{outputTensor.GetTensorData<float>(),
                                outputTensor.GetTensorTypeAndShapeInfo().GetElementCount()};
  return {output.begin(), output.end()};
}

}  // namespace example_project
