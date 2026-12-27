#include "inferenceEngine.hpp"

#include <filesystem>
#include <pybind11/numpy.h>
#include <pybind11/pybind11.h>
#include <pybind11/stl/filesystem.h>
#include <span>
#include <string_view>

namespace
{
namespace py = pybind11;
using example_project::InferenceEngine;

using FloatArray = py::array_t<float, py::array::c_style | py::array::forcecast>;

InferenceEngine makeEngine(const std::filesystem::path& modelPath, const std::string_view provider)
{
  return InferenceEngine{modelPath, example_project::providerFromName(provider)};
}

py::array_t<float> run(InferenceEngine& engine, const FloatArray& input)
{
  const auto output = engine.run(std::span{input.data(), static_cast<std::size_t>(input.size())});
  return py::array_t<float>{static_cast<py::ssize_t>(output.size()), output.data()};
}

}  // namespace

PYBIND11_MODULE(bindings, module)
{
  py::class_<InferenceEngine>(module, "InferenceEngine")
    .def(py::init(&makeEngine),
         py::arg("model_path"),
         py::arg("provider"))
    .def("run", &run, py::arg("input"));
}
