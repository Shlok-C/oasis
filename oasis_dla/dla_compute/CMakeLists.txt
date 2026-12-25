cmake_minimum_required(VERSION 3.22)
project(compute_dla LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Python COMPONENTS Interpreter Development.Module REQUIRED)
find_package(pybind11 CONFIG REQUIRED)
find_package(Eigen3 3.3 REQUIRED NO_MODULE)

pybind11_add_module(compute_dla src/compute_dla.cpp)
target_link_libraries(compute_dla PRIVATE Eigen3::Eigen)

install(TARGETS compute_dla LIBRARY DESTINATION oasis_dla)
