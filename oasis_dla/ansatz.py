import numpy as np
import scipy as sp

import qiskit
from qiskit import QuantumCircuit

class Ansatz:

    def __init__(self, num_qubits, type='HEA'):
        self.num_qubits = num_qubits
        self.type = type

        self.ansatz = self.build_ansatz()

    def build_ansatz(self, nqubits, type):
        pass