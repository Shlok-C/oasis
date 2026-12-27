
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

pauli_matrices = [I, X, Y, Z]

dagger = lambda U: U.conj().T
mpow = lambda M, n: np.linalg.matrix_power(M, n)

adj_U = lambda A, U, n=1: mpow(dagger(U), n) @ A @ mpow(U, n)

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

# standard controlled gates
CZ = np.kron(ketbra00, I) + np.kron(ketbra11, Z)
CX = np.kron(ketbra00, I) + np.kron(ketbra11, X)

CONTROLLED_GATES = {
    'cx': X,
    'cy': Y,
    'cz': Z,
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


def extract_generators(circuit: qiskit.QuantumCircuit, pauli_string: bool = False) -> list[np.ndarray] | list[str]:
    nqubits: int = circuit.num_qubits
    gate_set = []

    for instruction in circuit.data:
        if instruction.name == 'barrier':
            break
        
        gate = instruction.operation  # or instruction[0]
        indices = [circuit.find_bit(q).index for q in instruction.qubits]
        gate_set.append((gate.name.lower(), indices, not not instruction.params))

    # rotation layer
    generators = []
    for gate in gate_set:
        if gate[2]:
            # print(gate)
            ops = [I] * nqubits
            # print(gate[1])
            if len(gate[1]) == 1:
                # single qubit
                ops[gate[1][0]] = SINGLE_QUBIT_GENERATORS[gate[0]]
                
                generators.append(reduce(np.kron, ops))
            if len(gate[1]) == 2:
                # 2 qubit rotations
                pass

    # fixed gate layer
    fixed_gates = []
    for gate in gate_set:
        if not gate[2]:
            if len(gate[1]) == 1:
                # single qubit fixed gates
                pass
            
            if len(gate[1]) == 2:
                # two qubit fixed gates
                control = gate[1][0]
                target = gate[1][1]

                controlled_gate = CONTROLLED_GATE(control, target, nq=nqubits, U=CONTROLLED_GATES[gate[0]])
                fixed_gates.append(controlled_gate)

    G = []

    if fixed_gates:
        fixed_gate = reduce(np.matmul, fixed_gates[::-1])

        # num layers
        L = sum(1 for inst in circuit.data if inst.name == 'barrier')

        L_lie = 4 if nqubits % 3 == 0 else 2
    
        # get effective generators from adjoints
        for l in range(L):
            G = G + list(adj_U(generators, fixed_gate, l))
    else:
        G = generators

    G = np.unique(np.stack(G), axis=0)

    
    return G
