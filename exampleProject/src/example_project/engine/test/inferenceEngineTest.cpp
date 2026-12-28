#include <cmath>
#include <example_project/engine/inferenceEngine.hpp>
#include <gtest/gtest.h>
#include <stdexcept>
#include <vector>

namespace example_project::engine
{
namespace
{

/// The network's input is one image of 32 x 32 pixels with 3 colours.
constexpr auto kInputSize = std::size_t{3} * 32 * 32;

/// The network's output is one score for each of 10 classes.
constexpr auto kOutputSize = std::size_t{10};

InferenceEngine cpuEngine()
{
  return InferenceEngine{"resources/smallNetwork.onnx", Provider::Cpu};
}

TEST(InferenceEngine, readsTheInputSizeFromTheModel)
{
  EXPECT_EQ(cpuEngine().inputSize(), kInputSize);
}

TEST(InferenceEngine, returnsOneFiniteScorePerClass)
{
  const auto output = cpuEngine().run(std::vector<float>(kInputSize, 0.5F));

  EXPECT_EQ(output.size(), kOutputSize);
  for(const auto score: output)
  {
    EXPECT_TRUE(std::isfinite(score));
  }
}

TEST(InferenceEngine, rejectsAnInputOfTheWrongSize)
{
  auto engine = cpuEngine();
  EXPECT_THROW(static_cast<void>(engine.run({})), std::invalid_argument);
  EXPECT_THROW(
      static_cast<void>(engine.run(std::vector<float>(kInputSize + 1))),
      std::invalid_argument);
}

TEST(InferenceEngine, rejectsAMissingModel)
{
  EXPECT_THROW((InferenceEngine{"resources/missing.onnx", Provider::Cpu}), std::exception);
}

TEST(ProviderFromName, knowsEveryProvider)
{
  EXPECT_EQ(providerFromName("cpu"), Provider::Cpu);
  EXPECT_EQ(providerFromName("cuda"), Provider::Cuda);
  EXPECT_EQ(providerFromName("tensorrt"), Provider::TensorRt);
}

TEST(ProviderFromName, rejectsAnUnknownName)
{
  EXPECT_THROW(static_cast<void>(providerFromName("gpu")), std::invalid_argument);
}

} // namespace
} // namespace example_project::engine
