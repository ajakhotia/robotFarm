#include <example_project/engine/inferenceEngine.hpp>
#include <filesystem>
#include <pybind11/numpy.h>
#include <pybind11/pybind11.h>
#include <pybind11/stl/filesystem.h>
#include <string_view>
#include <vector>

namespace example_project::engine
{
namespace
{
namespace py = pybind11;

/// @brief A NumPy array of float. An array of another number type is converted to it.
using FloatArray = py::array_t<float, py::array::c_style | py::array::forcecast>;

InferenceEngine makeEngine(const std::filesystem::path& modelPath, const std::string_view provider)
{
  return InferenceEngine{modelPath, providerFromName(provider)};
}

py::array_t<float> run(InferenceEngine& engine, const FloatArray& input)
{
  const auto output = engine.run(std::vector<float>(input.data(), input.data() + input.size()));
  return py::array_t<float>{static_cast<py::ssize_t>(output.size()), output.data()};
}

} // namespace

/// Python sees this as the module `example_project.engine.bindings`.
PYBIND11_MODULE(bindings, module)
{
  py::class_<InferenceEngine>(module, "InferenceEngine")
      .def(py::init(&makeEngine), py::arg("model_path"), py::arg("provider"))
      .def("run", &run, py::arg("input"));
}

} // namespace example_project::engine
