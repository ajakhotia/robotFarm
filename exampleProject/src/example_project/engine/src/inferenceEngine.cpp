#include <array>
#include <example_project/engine/inferenceEngine.hpp>
#include <format>
#include <memory>
#include <onnxruntime_session_options_config_keys.h>
#include <span>
#include <stdexcept>

namespace example_project::engine
{
namespace
{

void appendTensorRt(Ort::SessionOptions& sessionOptions)
{
  const auto& api = Ort::GetApi();

  OrtTensorRTProviderOptionsV2* createdOptions = nullptr;
  Ort::ThrowOnError(api.CreateTensorRTProviderOptions(&createdOptions));

  // Releases the options at the end of this function, also when an exception leaves it.
  const auto tensorRtOptions =
      std::unique_ptr<OrtTensorRTProviderOptionsV2, decltype(api.ReleaseTensorRTProviderOptions)>(
          createdOptions,
          api.ReleaseTensorRTProviderOptions);

  sessionOptions.AppendExecutionProvider_TensorRT_V2(*tensorRtOptions);
}

Ort::SessionOptions makeSessionOptions(const Provider provider)
{
  auto sessionOptions = Ort::SessionOptions{};

  if(provider != Provider::Cpu)
  {
    // Fail instead of silently running parts of the network on the CPU.
    sessionOptions.AddConfigEntry(kOrtSessionOptionsDisableCPUEPFallback, "1");
  }

  switch(provider)
  {
    case Provider::Cpu:
      break;

    case Provider::Cuda:
      sessionOptions.AppendExecutionProvider_CUDA(OrtCUDAProviderOptions{});
      break;

    case Provider::TensorRt:
      appendTensorRt(sessionOptions);
      break;
  }

  return sessionOptions;
}

} // namespace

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

InferenceEngine::InferenceEngine(const std::filesystem::path& modelPath, const Provider provider):
  mEnvironment{ORT_LOGGING_LEVEL_WARNING, "exampleProject"},
  mSession{mEnvironment, modelPath.c_str(), makeSessionOptions(provider)},
  mInputName{mSession.GetInputNameAllocated(0, Ort::AllocatorWithDefaultOptions{}).get()},
  mOutputName{mSession.GetOutputNameAllocated(0, Ort::AllocatorWithDefaultOptions{}).get()},
  mInputShape{mSession.GetInputTypeInfo(0).GetTensorTypeAndShapeInfo().GetShape()},
  mInputSize{mSession.GetInputTypeInfo(0).GetTensorTypeAndShapeInfo().GetElementCount()}
{
}

std::size_t InferenceEngine::inputSize() const noexcept
{
  return mInputSize;
}

std::vector<float> InferenceEngine::run(std::vector<float> input)
{
  if(input.size() != mInputSize)
  {
    throw std::invalid_argument{std::format(
        "The network takes {} input values, but {} were given.",
        mInputSize,
        input.size())};
  }

  // The tensor is a view: it uses the memory of `input` instead of copying it.
  const auto inputTensor = Ort::Value::CreateTensor<float>(
      Ort::MemoryInfo::CreateCpu(OrtArenaAllocator, OrtMemTypeDefault),
      input.data(),
      input.size(),
      mInputShape.data(),
      mInputShape.size());

  const auto inputNames = std::array{mInputName.c_str()};
  const auto outputNames = std::array{mOutputName.c_str()};
  const auto outputTensors = mSession.Run(
      Ort::RunOptions{},
      inputNames.data(),
      &inputTensor,
      inputNames.size(),
      outputNames.data(),
      outputNames.size());

  const auto& outputTensor = outputTensors.front();
  const auto output = std::span{
      outputTensor.GetTensorData<float>(),
      outputTensor.GetTensorTypeAndShapeInfo().GetElementCount()};

  return {output.begin(), output.end()};
}

} // namespace example_project::engine
