import numpy as np
import scipy as sp

import qiskit
from qiskit import QuantumCircuit
from qiskit.circuit import Parameter, ParameterVector

class Ansatz:
    """
    Hardware efficient Ansatz
    
    """

    def __init__(self, num_qubits: int, layers: int=1, type: str="HEA", rotation: str="ry", no_barrier: bool=False):
        self.num_qubits = num_qubits
        self.type = type
        self.layers = layers
        self._no_barrier = no_barrier

        match type:

            case "HEA":
                self.circuit = self.hardware_efficient(rotation)

    def hardware_efficient(self, rotation="ry"):
        if self.type == "HEA":
            ansatz = QuantumCircuit(self.num_qubits)    

            rotation_layers = rotation.split(' ')
            # print(rot_layers)

            theta = ParameterVector("θ", self.layers * self.num_qubits * len(rotation_layers))

            n = 0
            for layer in range(self.layers):
                # rotations
                for rotation_layer in rotation_layers:
                    for qubit in range(self.num_qubits):
                        if "rx" in rotation_layer:
                            ansatz.rx(theta[n], qubit) # self.num_qubits + (len(rotation) // 2) * layer + qubit
                            n += 1  
                        if "ry" in rotation_layer:    
                            ansatz.ry(theta[n], qubit) # self.num_qubits * layer + qubit
                            n += 1    
                        if "rz" in rotation_layer:
                            ansatz.rz(theta[n], qubit) # self.num_qubits + (len(rot) // 2) * layer + qubit
                            n += 1   
                # entangling gates
                if self.num_qubits >= 2:
                    ansatz.cx(self.num_qubits-1, 0)
                    for qubit in range(self.num_qubits - 1):
                        ansatz.cx(qubit, qubit+1)
                if not self._no_barrier: ansatz.barrier()
        
        return ansatz