

#include <pybind11/pybind11.h>
#include <pybind11/eigen.h>

#include <Eigen/Sparse>
#include <complex>

#include <iostream>

namespace py = pybind11;

using SpMatCXd = Eigen::SparseMatrix<std::complex<float>>;
using MatXd = Eigen::MatrixXd;

SpMatCXd matmul(const SpMatCXd& A, const SpMatCXd& B) {
    if (A.cols() != B.rows()) {
        throw std::invalid_argument("matrix dimensions must be compatible");
    }

    return A * B;
}

PYBIND11_MODULE(compute_dla, m) {
    m.doc() = "pybind11 matrix multiplication example";

    m.def("matmul", &matmul, py::arg("A"), py::arg("B"));
}