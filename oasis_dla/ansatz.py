import numpy as np
import scipy as sp

import qiskit
from qiskit import QuantumCircuit
from qiskit.circuit import Parameter, ParameterVector

class Ansatz:

    def __init__(self, num_qubits, layers=1, type="HEA"):
        self.num_qubits = num_qubits
        self.type = type
        self.layers = layers

        self.circuit = self.build_ansatz()

    def build_ansatz(self):
        if self.type == "HEA":
            ansatz = QuantumCircuit(self.num_qubits)

            theta = ParameterVector("θ", self.layers * self.num_qubits)

            for layer in range(self.layers):
                for qubit in range(self.num_qubits):

                    ansatz.ry(theta[qubit + 1 * layer + 1], qubit)

        return ansatz
