

#include <pybind11/pybind11.h>
#include <pybind11/eigen.h>
#include <pybind11/stl.h>
#include <pybind11/stl_bind.h>

#include <Eigen/Sparse>
#include <complex>

#include <vector>
#include <ranges>
#include <cmath>
#include <iostream>

namespace py = pybind11;

using int64 = std::int64_t;

using SpMat = Eigen::SparseMatrix<std::complex<float>>; // shorthand for complex sparse matrices
using SpVec = Eigen::SparseVector<std::complex<float>>; // shorthand for complex sparse vectors
using SpMatVec = std::vector<SpMat>; // shorthand for a list of sparse matrices

/* helper functions */

// lie bracket for SU(n)
SpMat commutator(const SpMat& A, const SpMat& B) {
    return (A * B) - (B * A);
}

// helper function for reshaping sparse matrices
SpMat reshape(const SpMat& og, int rows, int cols) {
    SpMat new_mat(rows, cols);

    new_mat.reserve(og.nonZeros());

    using InnerIterator = SpMat::InnerIterator;
    for (int k = 0; k < og.outerSize(); ++k) {
        for (InnerIterator it(og, k); it; ++it) {
            int64 pos = int64(it.col()) * og.rows() + it.row();

            int col = int(pos / rows);
            int row = int(pos % rows);

            new_mat.insert(row, col) = it.value();
        }
    }

    new_mat.makeCompressed();
    return new_mat;
}

// check if list of matrices are linearly independent or not
bool linear_indep(const SpMatVec& S) {

    int rows = S[0].cols() * S[0].cols();
    int cols = S.size();
    SpMat stacked_matrix(rows, cols);
    // column stack the matrices

    for (auto [index, mat] : std::views::enumerate(S)) {
        int size = mat.cols() * mat.cols(); // same as rows in a square matrices
        SpMat reshaped = reshape(mat, size, 1);

        stacked_matrix.col(index) = reshaped;
    }

    // QR decomposition to get rank

    stacked_matrix.makeCompressed(); 
    Eigen::SparseQR<SpMat, Eigen::COLAMDOrdering<int>> qr;
    qr.compute(stacked_matrix);
    int rank = qr.rank();

    return rank == stacked_matrix.cols();
}

// Hilbert Schmidt inner product Tr(A^dag B)
std::complex<float> inner_product(const SpMat& A, const SpMat& B) {
    return A.conjugate().cwiseProduct(B).sum();
}

SpMat project(const SpMat& g, const SpMatVec& V) {
    SpMat projg_V(g.rows(), g.cols());
    for (SpMat Vl : V) {
        projg_V += inner_product(Vl, g) * Vl;
    }
    return projg_V;
}

/* DLA Algorithms*/

// compute DLA w/ basic algorithm from larocca et al
SpMatVec compute_dla_larocca(const SpMatVec& generators) {
    
    SpMatVec basis = generators;
    SpMatVec basis_prev = generators;
    SpMatVec basis_new;

    SpMat C;
    int size_new = 1;
    
    while (size_new > 0) {
        basis_new = {};

        for (SpMat gen : generators) {
            for (SpMat gen_0 : basis_prev) {
                C = commutator(gen, gen_0);

                SpMatVec basis_app = basis;
                basis_app.push_back(C); 
                if (linear_indep(basis_app)) {
                    basis.push_back(C);
                    basis_new.push_back(C);
                }
            }
        }

        size_new = basis_new.size();
        basis_prev = basis_new;
    }

    return basis;
}


// fast numerical algorithm using the orthonormalization method in Iiyama (2025)
SpMatVec compute_dla_fast_numerical(const SpMatVec& generators, const bool& ortho = false) {
    SpMatVec basis;
    SpMatVec ortho_basis;
    const float tol = 1e-4f; 

    // make sure initial generators are linearly independent
    for (SpMat g : generators) {
        g /= g.norm();
        SpMat ortho_g = g - project(g, ortho_basis);
        if (ortho_g.norm() > tol) {
            basis.push_back(g);
            ortho_basis.push_back(ortho_g / ortho_g.norm());
        }
    }

    // go through nested commutators
    int l = 1;
    
    while (l < basis.size()) {
        for (int m = 0; m < l; m++) {
            SpMat h = commutator(basis[l], basis[m]);
            if (h.norm() <= tol) continue;
            h /= h.norm();

            SpMat ortho_h = h - project(h, ortho_basis);
            if (ortho_h.norm() > tol) {
                basis.push_back(h);
                ortho_basis.push_back(ortho_h / ortho_h.norm());
            }
        }
        l++;
    }
    return (ortho) ? ortho_basis : basis;
}

PYBIND11_MODULE(compute_dla, m) {
    m.doc() = "pybind11 matrix multiplication example";

    m.def(
        "compute_dla_larocca", 
        &compute_dla_larocca, 
        // py::call_guard<py::gil_scoped_release>(),
        py::arg("Generators")
    );

    m.def(
        "compute_dla_fast_numerical", 
        &compute_dla_fast_numerical, 
        // py::call_guard<py::gil_scoped_release>(),
        py::arg("Generators"), 
        py::arg("orthonormal basis") = false
    );
}