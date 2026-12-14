#import "@preview/quill:0.8.0"
#import "@preview/cetz:0.5.2"
#import "@preview/physica:0.9.8": *
#import "@preview/cheq:0.4.0": checklist


#show: checklist
#show link: underline

#title[Oasis]
= A study of variational quantum algorithms and their dynamical Lie algebras to analyze different ansatz and cost functions for barren plateau emergence
\
Studying and testing different variational quantum algorithms (the initial plan):
- [/] VQLS
- [ ] QAOA
- [ ] QC-PINN (some implementation for a PDE? Not sure but its pretty interesting to think about variational layers in PINNs )

= Summer

- Took the IBM Variational Quantum Design Course
  - Basics of variational algorithms:
    - Ansatz Design
    - Cost functions
    - Optimization loops

- Studied basics of representation theory with Fulton and Harris
  - Read through chapters 1, 7, and 8 
    - Representations, subrepresentations, maps between representations, reducibility
    - Lie groups
    - Lie algebras
    - Little bit of Lie algebra representations

- Began implementing the variational linear solver

= Fall 2026

This semester's directed study and research efforts were split into two ideas: Understanding VQLS and the variational paradigm, and building foundations in the math behind variational algorithms, mainly Lie algebras and Representation theory

First I'll go over all of the effort into building out 

- Began with the 3-qubit implementation given by the #link("https://pennylane.ai/demos/tutorial_vqls", [Pennylane guide])
- In this guide, a basic 

