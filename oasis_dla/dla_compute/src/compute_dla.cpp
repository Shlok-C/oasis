#include <cudaq.h>
#include <cudaq/algorithm.h>
#include <cudaq/spin_op.h>

#include <map>
#include <string>

#include <pybind11/pybind11.h>
#include <pybind11/stl.h>

#include <Eigen/Dense>

#include <iostream>

namespace py = pybind11;

using Eigen::MatrixXd;

int main() {
    MatrixXd m(2, 2);

    m(0, 0) = 1;
    m(0, 1) = 2;
    m(1, 0) = 3;
    m(1, 1) = 4;

    std::cout << m << std::endl;
}