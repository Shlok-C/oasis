

#include <pybind11/pybind11.h>
#include <pybind11/eigen.h>

#include <Eigen/Sparse>
#include <complex>

#include <iostream>

namespace py = pybind11;

using SpMat2C = Eigen::SparseMatrix<std::complex<float>>;

SpMat2C matmul(const SpMat2C& A, const SpMat2C& B) {
    if (A.rows() != B.rows()) {
        throw std::invalid_argument("matrix dimensions must be compatible");
    }

    return A * B;
}

PYBIND11_MODULE(compute_dla, m) {
    m.doc() = "pybind11 matrix multiplication example";

    m.def("matmul", &matmul, py::arg("A"), py::arg("B"));
}