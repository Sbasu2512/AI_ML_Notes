# EMC 5202 – Numerical Linear Algebra and Optimization Techniques

## 1. Matrix algebra and linear algebra foundations
- [ ] Scalars, vectors, matrices and matrix operations
- [ ] Matrix multiplication, transpose, inverse and determinant
- [ ] Diagonal, triangular, symmetric, orthogonal and positive-definite matrices
- [ ] Linear independence, basis, rank and null space
- [ ] Eigenvalues and eigenvectors: basic definitions
- [ ] Orthogonality, inner products and projections
- [ ] Vector and matrix norms
- [ ] Induced matrix norms and norm properties
- [ ] Condition numbers of matrices
- [ ] Sensitivity of linear systems to perturbations

## 2. Computer arithmetic, numerical error and stability
- [ ] Floating-point representation and machine precision
- [ ] Rounding error and truncation error
- [ ] Absolute error and relative error
- [ ] Error propagation in numerical computations
- [ ] Conditioning of a mathematical problem
- [ ] Stability of a numerical algorithm
- [ ] Backward error and forward error
- [ ] Relationship between conditioning and stability
- [ ] Sources of numerical instability and cancellation

## 3. Systems of linear equations
- [ ] Formulating a linear system as Ax = b
- [ ] Existence and uniqueness of solutions
- [ ] Gaussian elimination
- [ ] Elementary row operations and elimination matrices
- [ ] Partial pivoting and the need for pivoting
- [ ] LU factorization
- [ ] PLU factorization and permutation matrices
- [ ] Cholesky factorization and its applicability
- [ ] Solve multiple systems using a factorization
- [ ] Numerical cost and limitations of direct methods

## 4. Iterative solvers
- [ ] Motivation for iterative methods
- [ ] Jacobi method: derivation and iteration steps
- [ ] Gauss-Seidel method: derivation and iteration steps
- [ ] Successive over-relaxation (SOR)
- [ ] Choosing the relaxation parameter
- [ ] Convergence of iterative methods
- [ ] Diagonal dominance and sufficient convergence conditions
- [ ] Residual-based stopping criteria
- [ ] Compare Jacobi, Gauss-Seidel and SOR

## 5. Orthogonalization, QR factorization and least squares
- [ ] Orthogonal and orthonormal vectors
- [ ] Gram-Schmidt orthogonalization
- [ ] Modified Gram-Schmidt and numerical considerations
- [ ] QR factorization
- [ ] Householder reflections: introductory treatment
- [ ] Givens rotations: introductory treatment
- [ ] Overdetermined systems and least-squares formulation
- [ ] Normal equations and their limitations
- [ ] Solve least-squares problems using QR
- [ ] Residuals and geometric interpretation of least squares

## 6. Eigenvalue computation
- [ ] Eigenvalues, eigenvectors and characteristic polynomial
- [ ] Dominant eigenvalue and spectral radius
- [ ] Power method
- [ ] Inverse iteration
- [ ] Rayleigh quotient and Rayleigh quotient iteration
- [ ] Reduction to Hessenberg form
- [ ] Reduction to tridiagonal form
- [ ] QR algorithm without shifts
- [ ] QR algorithm with shifts
- [ ] Convergence and numerical considerations in eigenvalue algorithms

## 7. Singular Value Decomposition (SVD) and applications
- [ ] Singular values and singular vectors
- [ ] SVD factorization and geometric interpretation
- [ ] Relationship between SVD and eigenvalue decomposition
- [ ] Rank and numerical rank
- [ ] Low-rank approximation
- [ ] Pseudoinverse and solving least-squares problems
- [ ] Applications of SVD in data compression
- [ ] Applications in dimensionality reduction and PCA
- [ ] Numerical interpretation of small singular values

## 8. Nonlinear programming and convexity
- [ ] Linear versus nonlinear programming
- [ ] Objective functions and decision variables
- [ ] Feasible regions and constraints
- [ ] Convex sets and examples
- [ ] Convex combinations and affine sets
- [ ] Convex functions and their properties
- [ ] First-order and second-order conditions for convexity
- [ ] Local minima versus global minima
- [ ] Recognizing convex optimization problems

## 9. Unconstrained multivariable optimization
- [ ] Multivariable objective functions
- [ ] Gradient and directional derivatives
- [ ] Hessian matrix and second-order information
- [ ] Stationary points and critical points
- [ ] Local minima, maxima and saddle points
- [ ] Classical optimality conditions
- [ ] Taylor expansion for multivariable functions

## 10. One-dimensional numerical search methods
- [ ] Unimodal functions and bracketing an optimum
- [ ] One-dimensional search problem formulation
- [ ] Golden Section Search
- [ ] Fibonacci search
- [ ] Iteration traces and interval reduction
- [ ] Stopping criteria and accuracy
- [ ] Compare Golden Section and Fibonacci search

## 11. Numerical methods for unconstrained optimization
- [ ] Basic descent methods
- [ ] Gradient descent and step-size selection
- [ ] Line search and descent direction
- [ ] Conjugate-direction methods
- [ ] Conjugate Gradient method: core idea and steps
- [ ] Newton's method for multivariable optimization
- [ ] Hessian-based updates and convergence considerations
- [ ] Quasi-Newton methods
- [ ] BFGS update: purpose and intuition
- [ ] Compare gradient, conjugate-direction, Newton and quasi-Newton methods

## 12. Constrained optimization
- [ ] Equality and inequality constraints
- [ ] Feasible points and active constraints
- [ ] Lagrange multiplier method
- [ ] Geometric interpretation of Lagrange multipliers
- [ ] Karush-Kuhn-Tucker (KKT) conditions
- [ ] Stationarity, primal feasibility, dual feasibility and complementary slackness
- [ ] Constraint qualifications
- [ ] Convex optimization and sufficient optimality conditions
- [ ] Worked examples of constrained optimization

## 13. Merit functions and barrier methods
- [ ] Motivation for merit functions
- [ ] Penalty and merit-function approaches to constrained minimization
- [ ] Logarithmic barrier functions for inequality constraints
- [ ] Barrier parameter and central-path intuition
- [ ] Basic barrier-function algorithm
- [ ] Strengths and limitations of penalty and barrier approaches

## 14. Numerical-computing practice
- [ ] Use Python/NumPy or an equivalent numerical-computing environment
- [ ] Solve linear systems using direct factorization
- [ ] Implement Jacobi, Gauss-Seidel and SOR
- [ ] Compare numerical residuals and convergence
- [ ] Compute QR and least-squares solutions
- [ ] Compute eigenvalues using iterative methods
- [ ] Explore SVD and low-rank approximation
- [ ] Implement Golden Section Search
- [ ] Compare gradient descent and Newton-type optimization
- [ ] Solve constrained problems and verify KKT conditions
- [ ] Record numerical errors, stopping criteria and computational cost

## 15. Revision and examination preparation
- [ ] Practise Gaussian elimination with pivoting
- [ ] Practise LU, PLU and Cholesky factorization
- [ ] Solve iterative-method numerical problems by hand
- [ ] Practise Gram-Schmidt and QR factorization
- [ ] Solve least-squares problems
- [ ] Trace power method and inverse iteration
- [ ] Revise QR eigenvalue algorithm and SVD
- [ ] Solve Golden Section and Fibonacci search exercises
- [ ] Practise gradient, Newton and quasi-Newton calculations
- [ ] Solve Lagrange multiplier and KKT problems
- [ ] Revise conditioning, stability and numerical-error concepts
