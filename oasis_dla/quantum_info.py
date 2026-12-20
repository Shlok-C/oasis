import numpy as np
import scipy as sp

from functools import reduce
from itertools import product

import operator

import qiskit

# Pauli Matrices
I = np.eye(2)

X = np.array([
    [0, 1],
    [1, 0]
], dtype=complex)

Y = np.array([
    [0, -1j],
    [1j, 0]
], dtype=complex)

Z = np.array([
    [1, 0],
    [0, -1]
], dtype=complex)

H = np.array([
    [1, 1],
    [1, -1]
], dtype=complex) / np.sqrt(2)


ketbra00 = [
    [1, 0],
    [0, 0]
]
ketbra11 = [
    [0, 0],
    [0, 1]
]

CX = np.kron(ketbra00, I) + np.kron(ketbra11, X)
CZ = np.kron(ketbra00, I) + np.kron(ketbra11, Z)

pauli_matrices = [I, X, Y, Z]

# n qubit pauli group
def Pn(n_qubits):
    Pn_str = product(pauli_matrices, repeat=n_qubits)

    operators = [reduce(np.kron, pauli_string) for pauli_string in Pn_str]
    return operators


SINGLE_QUBIT_GENERATORS = {
    'rx': X,
    'ry': Y,
    'rz': Z,
}

SINGLE_QUBIT_MATRICES = {
    'h': H
}

def CONTROLLED_GATE(control, target, nq, U=X):

    # controlled term
    control_term = [I] * nq
    control_term[control] = ketbra00
    control_term = reduce(np.kron, control_term)

    # target term
    target_term = [I] * nq
    target_term[control] = ketbra11
    target_term[target] = U
    target_term = reduce(np.kron, target_term)

    return control_term + target_term


TWO_QUBIT_GENERATORS = {
    'rxx': np.kron(X, X),
    'ryy': np.kron(Y, Y),
    'rzz': np.kron(Z, Z),
}


def extract_generators(circuit: qiskit.QuantumCircuit) -> list[np.ndarray]:
    n = circuit.num_qubits
    generators = []

    for instruction in circuit.data:
        gate_name = instruction.operation.name.lower()
        qubits = [circuit.find_bit(q).index for q in instruction.qubits]

        if gate_name in SINGLE_QUBIT_GENERATORS:
            gen = SINGLE_QUBIT_GENERATORS[gate_name]
            op = np.eye(1, dtype=complex)
            for i in range(n):
                op = np.kron(op, gen if i == qubits[0] else I)
            generators.append(op)

        elif gate_name in TWO_QUBIT_GENERATORS:
            op1, op2 = TWO_QUBIT_GENERATORS[gate_name]
            op = np.eye(1, dtype=complex)
            for i in range(n):
                if i == qubits[0]:
                    op = np.kron(op, op1)
                elif i == qubits[1]:
                    op = np.kron(op, op2)
                else:
                    op = np.kron(op, I)
            generators.append(op)

    return generators
