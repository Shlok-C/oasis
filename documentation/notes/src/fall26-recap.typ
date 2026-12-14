#import "@preview/quill:0.8.0": *
#import "@preview/cetz:0.5.2"
#import "@preview/physica:0.9.8": *
#import "@preview/cheq:0.4.0": checklist
#import "@preview/numty:0.1.0" as nt
#import "@preview/lovelace:0.3.1": *

#show: checklist
#show link: underline

#title[Oasis]
= A study of variational quantum algorithms and their dynamical Lie algebras to analyze different ansatz and cost functions for barren plateau emergence
\
Studying and testing different variational quantum algorithms (the initial plan):
- [/] VQLS
- [ ] QAOA
- [ ] QC-PINN (some implementation for a PDE? Not sure but it's pretty interesting to think about variational layers in PINNs )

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

- Began implementing the variational quantum linear solver (VQLS)

= Fall 2026

This semester's directed study and research efforts were split into two ideas: understanding VQLS and the variational paradigm, and building foundations in the math behind variational algorithms, mainly Lie algebras and representation theory.

First I'll go over all of the effort into building out VQLS, understanding the basics of the dynamical Lie algebra (DLA), and all the analytical + computational work behind it. Starting with my notes on the #link("https://arxiv.org/abs/1909.05820", [VQLS paper]):

For a quantum linear systems problem (QLSP), $ A ket(x) = ket(b) $ 

Where A can be decomposed into unitary matrices, $ A = sum_(l=1)^(L) c_l A_l, "where" A_l in \SU(2) $ and $ket(b)$ can be composed by some unitary $ U ket(0) = ket(b) $

This is similar to the assumption with the Variational Quantum Eigensolver where the Hamiltonian (observable measured to get the energy eigenstates) is given as a linear combination of Pauli operators, $ H = sum_L c_l sigma_l $
Where L is a polynomial function of the \# of qubits (system size).

#let params = $bold(arrow(alpha))$

To solve this problem, VQLS uses an ansatz $V(#params)$ s/t $ V(#params) ket(0) = ket(x(#params)) = ket(x) $ #params is a parameter vector of the ansatz which, as an input to a quantum computer, prepares a potential solution state and runs an efficient circuit that estimates some cost function, $C(#params)$. In simple terms, $C(#params)$ measures how much the component $A ket(x)$ is orthogonal to $ket(b)$.

\
\
=== Cost functions

A simple cost function just measures the overlap of the projector $ ketbra(psi)", "ket(psi) = A ket(x) $ with $ket(b)$. AKA: $ hat(C)_G = "Tr"(ketbra(psi)(II - ketbra(b))) = expval(H_g, x) $ where $ H_g = A^dagger (II - ketbra(b))A $

#block(
  fill: luma(230),
  inset: 10pt,
  radius: 4pt,
)[*Aside for some nontrivial math*: the use of the matrix trace here takes in two density matrices ($ketbra(psi)$ and $ketbra(b)$) and outputs an overlap measure of the two states. This is known as the Hilbert-Schmidt inner product, $ innerproduct(rho, sigma)_("HS") = "Tr"(rho sigma) $ $ rho = ketbra(psi), sigma = ketbra(phi) $]

This cost function is small if $ket(psi)$ is nearly proportional to $ket(b)$ or if the norm of $ket(psi)$ is small. This leads to the cost function being divided by the norm of $ket(psi)$ to get $ C_G = hat(C)_G \/ braket(psi) = 1 - abs(braket(b, bold(psi)))^2 $ 

Where $bold(psi)$ is a normalized state. Global cost functions like this however tend to exhibit barren plateaus when training, so to improve, you can use local cost functions instead, using $H_L$ rather than $H_G$, where the effective local Hamiltonian is $ H_L = A^dagger U (II - 1/n sum_(j=1)^(n) ketbra(0_j) times.o II_(macron(j))) U^dagger A  $

The global cost function can be broken down like the following: $ C_G = 1 - abs(braket(b, bold(psi)))^2 $ $ = 1 - abs(expval(U^dagger A space V, 0))^2 / expval(V^dagger A^dagger A space V,0) $ $ = 1 - (bra(0) U^dagger A V bold(ketbra(0)) V^dagger A U ket(0)) / expval(V^dagger A^dagger A space V,0) $

where P replaces the bolded $ketbra(0)$, $ P = 1/2 - 1/(2n) sum^(n-1)_j Z_j $

This can be derived from the local Hamiltonian, $H_L$, specifically the inner portion, $ 1/n sum_j^n ketbra(0_j) times.o II_macron(j) $ where j is the qubit and $macron(j)$ is all other qubits.
$ ketbra(0) = (II - Z) / 2  &=> 1/n sum_j^n (II_j - Z_j) / 2 times.o II_macron(j) \
  &= 1/n (sum_j^n 1/2 II_j times.o II_macron(j) - 1/2 Z_j times.o II_macron(j)) \
  &= 1/n (sum_j^n 1/2 II - sum_j^n 1/2 Z_j) \
  &= 1/n (n/2 II - 1/2 sum_j^n Z_j) \
  &= 1/2 - 1/(2n) sum_j^n Z_j quad "(where" II "is assumed)" 
$
Any cost function can be evaluated using a Hadamard-Test Circuit, where the real part of an expectation value of any Hamiltonian can be extracted with some classical postprocessing.

#block(
  fill: luma(230),
  inset: 10pt,
  radius: 4pt
)[ 
  For some observable, U, the *Hadamard-Test* is a way to extract the expectation value of some observable by directly measuring a circuit by use of controlled gates and an ancilla (extra) qubit

  #quantum-circuit(
      lstick($ket(psi)$, n: 2), 1, mqgate($U$, n: 2, target: 2), 1, [\ ],
      lstick($$), [\ ],
      lstick($ket(0)$), $H$, ctrl(), $H$, 1, meter(), setwire(2), rstick($$)
  )

  Measuring the bottom qubit of this circuit you get $ P(0) = 1/4 (2 + expval(U + U^dagger, psi)) $ and $ P(1) = 1/4 (2 - expval(U + U^dagger, psi)) $ where the expectation value is $ EE = P(0) - P(1) &= 1/2 expval(U + U^dagger, psi) \ &= 1/2 Re(expval(U, psi)) $ The imaginary part of the expectation value can also be extracted by applying a phase gate of $e^(-i pi/2)$ to $ket(psi)$ before the control.
]

=== Ansatz

In the VQLS algorithm, $ket(x)$ is prepared by acting on the zero state with a trainable gate sequence, $V(#params)$, with *$arrow(alpha)$* being a vector of continuous parameters. Typically the ansatz is dependent on gate overhead in the hardware that the algorithm is implemented on, known as a Hardware-Efficient Ansatz.

#block(
  fill: luma(230),
  inset: 10pt,
  radius: 4pt,
)[In addition to the HEA, you can also use the Quantum Alternating Operator Ansatz (QAOA), which takes the $H^(times.o n) ket(0)$ state (equal superposition over all qubits) and evolves it by two Hamiltonians for a number of layers. 
\ To evolve a state by a Hamiltonian means to use the unitary gates generated by the Hamiltonians, $H_D, H_M$ $ e^(-i alpha_i H_D), e^(-i alpha_j H_M) $ where $alpha_i$ is a continuous parameter and $i$ is the round in total rounds, $p$, where the ansatz is $ V(arrow(bold(alpha))) = product_l^(2p)  e^(-i alpha_l H_D) e^(-i alpha_(l+1) H_M)  $ where the generated unitaries alternate Hamiltonians to form an ansatz. ]
// ket(+)^(times.o n)
=== Training algorithm

In the paper they mention that there are multiple different classical optimizers you could use to train $V(#params)$. One of these algorithms (which I later implement for the 10-qubit VQLS) uses a method that, at each iteration, chooses a random direction, $arrow(bold(w))$ in the parameter space and performs a line search, solving $min_(s in RR) C(arrow(bold(alpha)) + s arrow(bold(w)))$. They also talk about gradient-based methods and derive the gradients of the cost functions (local and global) to show that the same circuits that calculate cost functions can be used to compute gradients. For the QAOA ansatz as well, specific training is used.

=== Resilience to noise

In the paper they mention how some VQAs have been shown to be resilient to noise, in the way that the optimal parameters for the algorithms are unaffected by different noise models, known as Optimal Parameter Resilience (OPR). In the appendix they show that VQLS exhibits OPR with the normalized cost functions. Both are resilient to global depolarizing noise, and $C_L$ is resilient to measurement noise (good because $C_L$ is the cost function actually used for implementations at scale). In the paper they talk about an error mitigation procedure called Probabilistic Error Cancellation (PEC) in which they represent an ideal gate through a basis of noisy gates that a quantum computer can implement. Basically they show that for certain noise models, VQLS can still obtain the optimal solution. 

After reading through the paper I implemented 1- and 3-qubit versions.


First I'm gonna take some random A and $ket(b)$, so let's say that $ A &= II + 0.5X + 0.5Z \ ket(b) &= H ket(0) $

So in matrix form this means that $ A = mat(1.5, 0.5; 0.5, 0.5, delim: "[") "and" ket(b) = vec(1/sqrt(2), 1/sqrt(2)) $


So the solution to this equation is: $ ket(x) = A^(-1) ket(b) = vec(0, sqrt(2)) $


I'm starting with trying to build this circuit without a Hadamard test. Since it's only 1-qubit, it makes sense that I should just be able to calculate the expectation value directly for the cost function. 

In this implementation I'm using a simple ansatz of just a Hadamard gate and a single rotation gate around the y-axis.

#quantum-circuit(
  lstick($ket(0)$), $H$, $R_y (theta)$, rstick($$)
)

So only 1 parameter is being optimized in this algorithm. 

From here we use the Pauli decomposition of A to find out what measurement data we need from the circuit, so with $A = II + 0.5X + 0.5Z$, we need expectation values, $ expval(A) = 1 + 0.5 expval(X) + 0.5 expval(Z) $ So two measurements #expval($X$) and #expval($Z$) (since #expval($II$) is constant)

Using these expectation values and some Pauli decomposition we can build the cost function: $ C(theta) = 1 - abs(braket(b, A, x))^2 / expval(A^dagger A, x) $ where the numerator comes out to $ braket(x, A^dagger, b) braket(b, A, x) $ So the two expectation values we care about are, $ N &= A^dagger ketbra(b) A \ D &= A^dagger A $ Where both can be decomposed into $ N &= alpha_0 I + alpha_1 X + alpha_2 Z \ D &= beta_0 I + beta_1 X + beta_2 Z $ Where $alpha$ and $beta$ can be extracted via the formula: $ alpha_i &= 1/2 "Tr"(N P) \ beta_i &= 1/2 "Tr"(D P), P in {I, X, Z} $

Using this Pauli string decomposition of the two observables we care about, we can directly measure for the observables using Qiskit's SparsePauliOp class. Doing this we can get the expectation value of the numerator and denominator and then calculate the cost function.

With this computation we can then optimize the cost function of the single parameter $theta$. In this example I used scipy's minimize method in its optimize library, and eventually get to the optimal solution. To extract the classical vector answer, though, some postprocessing is necessary with the value that we get for the norm, aka the expectation value of D, $expval(A^dagger A, x)$

The answer that is measured from the optimal parameters is a normalized statevector, $ket(x)$ of the probabilities of each bitstring, which in the case of 1 qubit is just 0 and 1. We can expand this measurement and retrieve the answer x as follows, $ x/(||x||) = ket(x) \ x = ||x|| ket(x) $ So when I got the final measurement as $vec(0, 1)$ this makes sense as a normalized output, which we can un-normalize using the norm, $||x|| = 1/sqrt(2)$. With this we get our final answer, $ x = vec(0, sqrt(2)) $

== Testing the algorithm with 2 different ansatzes

For proper testing, let's first determine an intuitive analysis of how the accuracy of this algorithm with the specific ansatz chosen should work. 

With the base algorithm we use the following ansatz:

#quantum-circuit(
  lstick($ket(0)$), $H$, $R_y (theta)$, rstick($$)
)

And for the second algorithm, we'll use a slightly modified one, with an added $R_z (theta)$ gate appended to the circuit

#quantum-circuit(
  lstick($ket(0)$), $H$, $R_y (theta_0)$, $R_z (theta_1)$, rstick($$)
)

Where the rotation matrices are defined as follows:

$ R_y (theta) = mat(cos(theta/2), -sin(theta/2); sin(theta/2), cos(theta/2), delim: "["), R_z (theta) = mat(1, 0; 0, e^(i theta), delim: "[") $

The intuition behind this is simple. If I want to test this 1 qubit VQLS on a suite of random matrices, then I should think about the possibility for the optimizer to reach the true solution. If the matrix is complex, then it makes sense that just an $R_y$ gate cannot reach the complex solutions, whereas if you add a phase rotation gate with $R_z$ then you get more expressiveness in the ansatz and the ability to 'see' relative phase with complex numbers. 

In testing the algorithm, let's first look at what the output is and how the measurements are put together to form the solution.

#let plots_path = "../../../vqls/plots"
#figure(
  image(plots_path + "/1qbt_measurement_boxplot.png")
)

As seen in the above box and whisker plots, the measurement probabilities are properly concentrated near the classical solution 'probabilities', showing that measurements can be accurately 'recomposed' into classical solutions.

Next, we test the algorithm with the first ansatz on a suite of random real matrices. To do this we have to define a notion of 'correctness'.

In these tests, we define 'accuracy' as follows:

```python
def compute_accuracy(self, quantum_solution, classical_solution):
        return 1 - np.linalg.norm(classical_solution - quantum_solution)
```

Then to generate the random matrices, we use the built-in random module to form a matrix with all four entries randomized to use as our A. In these tests we keep the $ket(b)$ constant as the $ket(plus)$ state. 

#figure(
  image(plots_path + "/real_tests.png")
)

This plot shows the results of testing 100 random real matrices with a constant $ket(b)$ in the single qubit VQLS algorithm with an ansatz of just $H$, $R_y (theta)$. For the YZ-ansatz, the same test performed yields similar results. 

As expected, the average accuracy compared to classical solutions is determined to be $>0.999$ for both ansatz types, with the Y-ansatz slightly winning out.

$ "Average Accuracy for Y-ansatz" = 0.999958 \ "Average Accuracy for YZ-ansatz" = 0.999921 $

// It can be seen for this data set that both algorithms dropped in accuracy for the same matrix around the 50th iteration of testing. 

To extend this testing, we move to random complex matrices.

#figure(
  image(plots_path + "/complex_tests.png")
)

Now we're getting somewhere!

From this testing we determine $ "Average Accuracy for Y-ansatz" = 0.26 \ "Average Accuracy for YZ-ansatz" = 0.99 $

So we can see that the Y-ansatz is clearly underparameterized for this specific problem. Now it does put into question, why is the accuracy for the Y-ansatz not just 0? Especially when you look at the graph and can see that the accuracy is mostly driven down by some especially bad outliers. Maybe at some point in the DLA computations this root cause can be found and addressed? Perhaps something in the algorithm itself. 

From here we want to move onto DLA analysis to characterize the Variance of the cost function, the dimension of the DLA, the $frak(g)$-Purities, and the annihilators of $ket(b)$ to try and interpret and understand the results we've found. 

== DLA Analysis

To compute the dynamical Lie algebra (DLA) we take our ansatz, $V(arrow(theta)) = product U_i (theta_i)$ and extract the generators from each gate. The generator of a gate $ U = e^(-i theta H/2) $ is $H$, where $ H in [sigma_1, sigma_2, sigma_3] $ The sigmas being Pauli matrices X, Y, and Z. This representation of the Lie group $"SU"(2)$ gives way for the idea of the Euler parameterization of a special unitary, $ U(phi, theta, psi) = e^(-i phi/2 sigma_1) e^(-i theta/2 sigma_2) e^(-i psi/2 sigma_3) $ Also showing that $"SU"(2)$ is isomorphic to the three-sphere, $S^3$ with three parameters. 


So to compute the dynamical Lie algebra we take the Lie closure of generators of the rotational gates in the ansatz. 

#block(
  fill: luma(230),
  inset: 10pt,
  radius: 2pt,
)[Another aside, *the Lie Closure* of a set of generators is the Lie subalgebra generated by those generators (trippy). Elements of the Lie algebra (which in the context of quantum is always $frak("su")(2)$) are called generators because they generate the Lie group $"SU"(2)$. The Lie subalgebra is generated by the Lie brackets of the elements and themselves until the set is closed, forming a subalgebra of $frak("su")(2)$. So for elements/generators X, Y $ X,Y in frak("su")(2) \ chevron.l X, Y chevron.r_"Lie" <= frak("su")(2) $]

The DLA computation algorithm as formalized in the paper goes as follows:

#figure(
  kind: "algorithm",
  supplement: [],

  pseudocode-list(
    booktabs: true, 
    title: [DLA Construction Algorithm]
  )[
    + compute_dla(generators: [] $in$ #math.frak($s u$)$(2)$):
      + \# Initialize the dynamical Lie algebra
      + #math.frak($g$) = {}
      + *for* gen $in$ generators:
        + *if* $frak(g) + {"gen"}$ is linearly independent *then*:
          + $frak(g) "+=" {"gen"}$
        + *end*
      + \# Now all of the linearly independent generators are in our DLA basis. 
      + From here we perform the Lie brackets of every element with itself and
      + check for linear independence to make sure that our subalgebra is closed under \ the Lie bracket 
      
      + $l = 1, r = 0$
      + *while* $l < |frak(g)|$ *do*:
        + *for* m = $0 ... r$ *do*:
          + \# compute Lie bracket of the $l^("th")$ and $m^("th")$ elements
          + $h = [frak(g)[l], frak(g)[m]]$
          + *if* $frak(g) + {h}$ is linearly independent *then*:
            + $frak(g) "+=" {h}$
          + *end*

          
  ]
)

The motivation for studying the DLA of this 1-qubit algorithm comes from testing it on a suite of both real and complex matrices.

So with the current ansatz in the algorithm, $R_y (theta) H$, the intuition is that the single Y-rotation gate does not have the capability to reach certain states. The Y-rotation gate cannot reach complex numbers since it's a purely real matrix, so intuitively, complex matrices should have much lower accuracy of being solved. 

So what I did was I took the VQLS algorithm and instantiated two versions of it. One with the same ansatz we've been talking about,

#quantum-circuit(
  lstick($ket(psi)$), 2, $H$, $R_y (theta)$, 1
)

And one of them with a different ansatz, including a Z-rotation gate, that varies the phase of the state, allowing complex amplitudes to be reachable

#quantum-circuit(
  lstick($ket(psi)$), 3, $H$, $R_y (theta_0)$, $R_z (theta_1)$
)

== Lie Closure Results
An important distinction to make is that in these ansatz, the gates that matter are the ones that actually create rotation that allow us to look at the 'directions' that the ansatz can take, so the Hadamard gate generators are not included. 

From here we can look at the generators of two gates, $R_y "and" R_z$, where 
$ R_y = e^(-i/2 theta Y) \ R_z = e^(-i/2 theta Z) $

So the generators of the rotation gates are the Pauli gates in their respective 'direction'. Since $frak(s u)(2)$ is a real Lie algebra we can take out the real factors ($-1/2$ in this case) and just look at the generators,

$ cal(G)_y = {i Y} \ cal(G)_(y z) = {i Y, i Z} $

Taking Lie closure you can see by knowing the standard Pauli matrix Lie bracket rules (see table below) that 

$ frak(g)_y = "span"{i Y} <= frak(s u)(2) \ frak(g)_(y z) = "span"{i Y, i Z, i X} = frak(s u)(2) $

*Pauli Bracket rules*
#table(
  columns: (auto, auto, auto, auto),
  inset: 10pt,
  align: horizon,
  table.header(
    [$[X, Y] = X Y - Y X $], [X], [Y], [Z],
  ),
  
  $ X $, $0$, $2i Z$, $-2i Y$,
  $ Y $, $-2i Z$, $0$, $2i X$,
  $ Z $, $2i Y$, $-2i X$, $0$
)

Reminder that the equation we care about here relates the DLA, $frak(g)$, initial state, $rho$, measurement operator, $O$, and the cost function variance.

$ "Var"[cal(l)(theta)] = (cal(P)_frak(g)(rho) cal(P)_frak(g)(O)) / dim(frak(g)) $

From here we can look at the so-called $frak(g)$-Purity, $cal(P)_frak(g)$ as the projection of an operator onto the Lie algebra, where given an orthonormal basis, $frak(g) = {G_i}_(i=0)^mu$

$ cal(P)_frak(g) (H) = sum_(i=0)^mu "Tr"[G_i H]^2 $

From here we can look back at the experiment and now compute the loss variances for each ansatz with initial state and measurement operator (observable) in mind.

With the 1-qubit VQLS algorithm, 

$ rho = ketbra(0) \ O = A^dagger (II - ketbra(b)) A $

A critical mistake here, however, is that for the variance equation to hold, it requires either the initial state or the measurement operator to lie inside of the DLA. This along with the fact that the measurement operator for VQLS changes for every equation raises some questions and important things to note for designing future experiments. For these computations, the A in O was held constant as $diag(i, i)$

This can be seen in the results, where for the variance of the cost function for the $R_y$ ansatz, the variance was computed to be 0, which would mean that the loss is just a constant function.

This error is also backed by the fact that in the testing, the $R_(y z)$ ansatz took 1.8x longer than the $R_y$ on average per VQLS solution.
#align(center)[
  #table(
    columns: (auto, auto, auto),
    inset: 10pt,
    align: horizon,
    table.header(
      [Quantities], [$frak(g)_y$], [$frak(g)_(y z)$]
    ),
    
    $ dim(frak(g)) $, $1$, $3$, 
    $ cal(P)_frak(g)(rho) $, $0$, $0.5$,
    $ cal(P)_frak(g)(O) $, $0$, $0.5$,
    $ "Var"(cal(l)) $, $0$, $0.083$
  )
]
Though this is a little disappointing looking back and realizing that the experiment was flawed to begin with, it helps with the design of the new experiment and to know that I need to keep in mind the restrictions of the DLA, along with being able to broaden tools beyond the DLA for barren plateaus.

I then went on to experiment with the idea of decomposing the DLA with respect to the initial state. 

We introduce the idea of the annihilator subalgebra, the Lie algebra analogue to the stabilizer subgroup. The intuition behind this structure is that with a group, the stabilizer is akin to multiplying by 1, the identity. Taking a Lie algebra is like taking a derivative, and so the annihilator is like multiplying by 0.

$ "Ann"_frak(g)(rho) = { G in frak(g) | g dot rho = 0} $

The corresponding 'Orbit-stabilizer theorem' for Lie algebras gives the following equation, turning $"Stab"_G$ and $"Orb"_G$ into the annihilator and tangent space of the orbit respectively.

$ frac(frak(g), ("Ann"_frak(g)(rho)), style: "skewed") tilde.equiv T_e ("Orb"_G (rho)) $

So the DLA can be decomposed into $frak(g) = frak(h) xor frak(h')$ where $frak(h) = "Ann"_frak(g)(rho)$ and $frak(h') = T_e ("Orb"_G (rho))$, the space that the ansatz actually controls. Since we now have this reduced DLA, we can introduce the idea of a reduced variance computation, replacing $frak(g) "with" frak(h')$, so 
$ "Var"[cal(l)(theta)] = (cal(P)_frak(h')(rho) cal(P)_frak(h')(O)) / dim(frak(h')) $

And possibly introduce a different ansatz gate set associated with this reduced algebra for more efficient training. 

The results for the $R_(y z)$ ansatz show that this could potentially be proven, but more testing needs to be done to know for sure, especially since this experiment was flawed. Despite the flaws, the pure algebra does demonstrate that a reduction could be possible. 

#align(center)[
  #table(
    columns: (auto, auto, auto),
    inset: 10pt,
    align: horizon,
    table.header(
      [Quantities for $cal(G)_(y z)$], [$frak(g)$], [$frak(h')$]
    ),
    
    $ dim $, $3$, $2$, 
    $ cal(P)_frak(g)(rho) $, $0.5$, $0.5$,
    $ cal(P)_frak(g)(O) $, $0.5$, $0.5$,
    $ "Var"(cal(l)) $, $0.083$, $0.125$
  )
]

So due to the lower dimension of the reduced algebra, the variance increases, which is good for better training times.

== Directed Study (Lie algebras and Representations of Lie algebras)

Along with all of this direct computation work with variational quantum algorithms, lots of directed study was done to understand the fundamentals of Lie algebras and their representations, doing 'homework' problems both by hand and computationally. 

At the beginning I studied representations of $frak(s l)(2)$, drawing the raising/lowering diagrams for representations such as $and^2 CC "and" C^2 times.o C^2$, and understanding what the raising, lowering, and Cartan operators meant, weighting, and the basics of understanding irreducibility of Lie algebra representations. 

I also did various exercises understanding Lie algebra representations as parameterizations of Lie group actions differentiated at $0$, doing exercises to understand how $frak(s l)(2)^(plus.o n) "or" frak(s u)(2)^(plus.o n)$ act on multiple qubits. 

This led into studying orbits and stabilizers of Lie groups differentiated to get the orbit's tangent space and annihilator. I did multiple analytical and computational exercises to calculate a basis for annihilators and annihilator complements to get the dimension of this orbit for Lie algebra reduction.

Now I'm going to discuss the literature review I did by listing papers I read through and the understanding I have of them, and how they apply to this work:

= DLA Theory
#link("https://arxiv.org/abs/2309.09342", [A Lie algebraic theory of Barren Plateaus for Deep Parameterized Quantum Circuits])

#link("https://arxiv.org/abs/2405.00781", [A Review of Barren Plateaus in Variational Quantum Computing])

#link("https://arxiv.org/abs/2507.22590", [Lie groups for quantum complexity and barren plateau theory])

#link("https://arxiv.org/abs/2105.14377", [Diagnosing barren plateaus with tools from quantum optimal control])

#link("https://arxiv.org/abs/1803.11173", [Barren Plateaus in quantum neural network training landscapes])

The papers above give a foundational understanding of what Barren Plateaus are, some sources of them, the current understanding of BP, and the basics of the DLA. They go over
- Sources of barren plateaus (expressivity, entanglement, noise, cost function locality)
- How the dynamical Lie algebra is formulated
- How the $frak(g)$-Purities are formulated
- The variance equation
- Decomposition of the DLA into commuting ideals
- Constraints of the DLA

#link("https://arxiv.org/abs/2610.13709",[Dynamical Lie Algebras for Fixed-Gate Quantum Ansatze])
- This paper talks about how fixed-gates in ansatzes, or non-parameterized gates, should be counted differently than parameterized rotation gates. The main example is entangling CX/CZ gates and Hadamard gates, where they conclude that the DLA should be generated by the fixed-gate conjugates of the rotational generators. 

For an ansatz with multiple layers taking the form (U a fixed angle unitary) $ U e^(-i theta H) $
Successive layers transform the trainable generator, H, by conjugation, so H becomes $U^dagger H U$. Repeating the sequence gives 
$ H, quad "Ad"_U (H), quad "Ad"_U^2 (H), quad dots \ "where Ad"_U (H) = U^dagger H U $ 


#link("https://arxiv.org/abs/2506.01120", [Fast numerical generation of Lie closure])
- This paper gives 2 different algorithms for numerical generation of the DLA, AKA Lie closure, with different methods of verifying linear independence. Both algorithms have lower complexity and memory consumption metrics than the original algorithm in the papers above this. 



= VQAs
#link("https://arxiv.org/abs/1909.05820", "Variational Quantum Linear Solver")

#link("https://arxiv.org/abs/2012.09265", "Variational Quantum Algorithms")

The first is the specific algorithm I have been initially using for testing (VQLS, as detailed above), and the second is a broader paper covering the fundamentals of VQAs and classic examples that I'll be using for future testing. 

= Beyond the DLA
#link("https://arxiv.org/abs/2609.04462", [A Representation-Theoretic Framework for Characterizing barren plateaus])

#link("https://arxiv.org/abs/2310.11505", [Showcasing a barren plateau theory beyond the DLA])

A central bottleneck in DLA theory is that either the initial state or the measurement operator must lie in the DLA for the variance equation to hold. These papers address the need for a theory of BP beyond the DLA, studying a decomposition into irreducible representations that allows for a variance formula with arbitrary initial state and measurement operator. 