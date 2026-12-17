**| [Canvas](https://canvas.sussex.ac.uk/courses/38867/pages/optimisation-summary?module_item_id=1669833) | [Recording](https://sussex.cloud.panopto.eu/Panopto/Pages/Viewer.aspx?id=06c42aea-87ac-48d2-a843-b4ff00d66f70) |**
This week we start **optimisation theory.** This is the mathematical (and coding!) framework for how to solve optimisation problems. What's an optimisation problem? The problem of extremising (minimising/maximising) quantities subject to constraints. For instance:
- How do I minimise fuel usage while designing multiple lorry trips that arrive at different warehouses in a given order?
- How do I minimise money on my supermarket shop while having sufficient calories and nutrients? And also exactly two burgers for my cheat days?
There is a lot of mathematical theory on optimisation. This covers when an optimal solution is/not guaranteed, and how fast different optimisation algorithms converge (i.e. find a solution). We aren't going to cover this. Instead, we are going to look at optimisation as a **user.**
# Goals
- Understand the meaning of the **standard form** of a given optimisation algorithm
- Know some of the tricks that can be used to massage a problem into a standard form
- Understand terminology: optimisation variables, objective, min vs arg min, in/equality constraints.
- Understand the concept of a stationary point. Note that not all stationary points are local maxima/minima
- Understand the concept of a directional derivative, jacobian, partial derivative, and Taylor series. Be able to calculate them in code.
---
# Files
- [[Intro to optimisation.pdf]]
- [[Vector_calculus_week7.pdf]]
- [[Calculus2_cheatsheet.pdf]]
---
# Links
- [Optimisation Textbook](https://web.stanford.edu/~boyd/vmls/vmls.pdf)
[3B1B Calculus Series](https://www.3blue1brown.com/?topic=calculus) (6,7,8,14)
- [ ] [What's so special about Euler's number e?](https://www.3blue1brown.com/?topic=calculus&lesson=eulers-number)
- [x] [Implicit differentiation, what's going on here?](https://www.3blue1brown.com/?topic=calculus&lesson=implicit-differentiation)
- [x] [Limits and the definition of derivatives](https://www.3blue1brown.com/?topic=calculus&lesson=limits)
- [x] [Taylor series](https://www.3blue1brown.com/?topic=calculus&lesson=taylor-series)

---
# Lecture
**Structure:**
- Introduction to Optimisation: Training, Defining the types of Optimisation Problems
- Vector Calculus: How to train, gradient descent. 
---
#### Content
1. [[#Optimisation Theory Extremising quantities subject to Constraints]]
	- [[#Optimisation Objective/Loss Function]]
	- [[#Vector Input (Unbounded Problem)]]
	- [[#Optimisation Constraints]]
		- [[#Inequality Constraints]]
		- [[#Equality Constraints]]
	- [[#Standard Form]]
	- [[#General Form of Optimisation]]
		- [[#General Form of a Linear Optimisation Problem (Linear Program)]]
	- [[#Feasible Set & Infeasibility]]
	- [[#Quadratic Programs (QP)]]
		- [[#1. The Building Block Quadratic Form ($ underline{x} T Q underline{x}$)]]
		- [[#2. Worked Example Least-Squares Polynomial Fitting]]
	- [[#The Optimisation Landscape ("Zoology")]]
	- [[#Solving Unconstrained Optimisation (1D Intuition)]]
		- [[#1. First-Order Necessary Condition ($f'(x) = 0$)]]
		- [[#2. Stepping Downhill (Linear Approximation)]]
		- [[#3. The Second Derivative Test (Curvature)]]
2. [[#Vector Calculus]]
	- [[#1. Multiple Optimisation Variables & Function Types]]
	- [[#2. Contour Plots & Cross Sections]]
	- [[#3. Partial Derivatives ($ partial$)]]
	- [[#4. Directional Derivatives & The Gradient ($ nabla$)]]
	- [[#5. Finding the Flat Bottom (First-Order Optimality Condition)]]
	- [[#6. Vector-Valued Functions & The Jacobian Matrix]]
	- [[#7. Second Derivatives in Multiple Dimensions The Hessian & Eigenvalues]]
		- [[#Worked Example Hessian & Second Derivative Test]]
		- [[#Worked Example 2 Saddle Points & Non-Constant Hessians]]
3. [[#Taylor Series]]
	- [[#1. The Tunnel Scenario (Setting Up the Problem)]]
	- [[#2. First-Order Taylor Expansion (Linear Approximation)]]
	- [[#3. Second-Order Taylor Expansion (Adding Acceleration)]]
	- [[#4. Summary & General Formula]]



---
## Optimisation Theory: Extremising quantities subject to Constraints:
Optimisation theory is about extremising quantities subject to constraints:
- Maximise profits over a portfolio of investments (money, risk constraints)
- Minimise delivery times subject to locations (amazon)
- Minimise classification error by changing network weights (unconstrained)
---
### Optimisation Objective/Loss Function
Every optimisation problem has an **objective function** (also called a **loss function** or **cost function**). This is the quantity we want to **minimise**. Its output is a **scalar** (a single number), such as total money spent:
$$f(X) = c^T x \quad \quad c^T = [3.99, 1.49, 4.99]$$In maths, we write the minimum possible cost as:
$$\min_{\underline{x} \in \mathbb{R}^3} f(\underline{x})$$
This says we want to find the smallest scalar output of $f(\underline{x})$ by choosing an input vector $\underline{x}$ from the set $\mathbb{R}^3$. However, $\min$ only gives us the lowest **output value** (the minimum cost), not the **input vector** (the basket of items) that produces it. To ask for the input that achieves the minimum, we write:
$$\underline{x}^* = \arg\min_{\underline{x} \in \mathbb{R}^3} f(\underline{x})$$
Here, $\arg\min$ stands for argument of the minimum — it returns the optimal input vector $\underline{x}^*$ (e.g., $\underline{x}^* = [2, 1, 3]$) that produces that lowest cost.

---
### Vector Input (Unbounded Problem)
What is the input vector that produces the minimum for this problem?
$$f(\underline{x}) = \underline{c}^T \underline{x}, \qquad \underline{c}^T = [3.99,\; 1.49,\; 4.99]$$
$$\underline{x}^* = \arg\min_{\underline{x} \in \mathbb{R}^3} f(\underline{x}) \;=\; ?$$
Because we haven't specified any constraints, $\underline{x}$ can take arbitrarily large negative values (heading toward $[-\infty, -\infty, -\infty]$), pushing $f(\underline{x}) \to -\infty$. This makes it an **unbounded problem**—there is no true minimum because we can always go lower and lower.

---
### Optimisation Constraints
Optimisations is fundamentally a constrained problem. If we have an unconstrained problem, we need to constrain it in some way to make it possible. 

There are two types of constraints:
- Inequality Constraints ($\tilde{g}(\underline{x}) \ge 2000$) 
- Equality Constraints ($h(\underline{x}) = 0$, e.g., $x_1 - 1 = 0$)
---
#### Inequality Constraints
Suppose we add a requirement of **at least 2000 calories per day** to our shopping problem: 
* **Objective:** $f(\underline{x}) = \underline{c}^T \underline{x}$, where $\underline{c}^T = [3.99,\; 1.49,\; 4.99]$ 
* **Decision variables:** $\underline{x} = [x_1,\; x_2,\; x_3]^T = [\text{🍔},\; \text{🥑},\; \text{🧀}]^T$ (solve for) 
* **Calorie values:** $\text{🍔} = 450\text{ kcal}$, $\text{🥑} = 300\text{ kcal}$, $\text{🧀} = 700\text{ kcal}$ 
* **Constraint ($\text{kcal} \ge 2000$):** $$\tilde{g}_1(\underline{x}) = [450,\; 300,\; 700] \begin{bmatrix} x_1 \\ x_2 \\ x_3 \end{bmatrix} \ge 2000$$
> **Notation convention:** By convention, $f$ denotes the objective function, $g$ (or $\tilde{g}$ before rearrangement) denotes inequality constraints, and $h$ denotes equality constraints.
---
#### Equality Constraints
Equality constraints force a combination of variables to hit an exact target value, written in the form $h(\underline{x}) = 0$. For example, if we must buy **exactly 1 burger** ($x_1 = 1$), we write: 
$$h_1(\underline{x}) = [1,\; 0,\; 0] \begin{bmatrix} x_1 \\ x_2 \\ x_3 \end{bmatrix} - 1 = 0$$
---
### Standard Form 
When expressing an optimisation problem in a form that computer solvers (in Python or Julia) expect, **all inequality constraints are typically written as less than or equal to zero** ($g(\underline{x}) \le 0$). To convert our calorie constraint ($\tilde{g}_1(\underline{x}) \ge 2000$) into standard form, we subtract $\tilde{g}_1(\underline{x})$ from $2000$: $$g_1(\underline{x}) = 2000 - \tilde{g}_1(\underline{x}) = 2000 - [450,\; 300,\; 700] \begin{bmatrix} x_1 \\ x_2 \\ x_3 \end{bmatrix} \le 0$$ This works because if $\tilde{g}_1(\underline{x})$ must be at least $2000$, subtracting it from $2000$ guarantees the result is less than or equal to $0$.

---
### General Form of Optimisation
Using this standard-form convention, almost any optimisation problem—linear or nonlinear—can be framed as: $$\begin{aligned} \min_{\underline{x} \in \mathbb{R}^n} \quad & f(\underline{x}) \\ \text{subject to} \quad & g(\underline{x}) \le 0 \quad \text{(inequality constraints)} \\ & h(\underline{x}) = 0 \quad \text{(equality constraints)} \end{aligned}$$ where $g$ and $h$ are vector-valued functions (evaluated element-wise).

---
#### General Form of a Linear Optimisation Problem (Linear Program) 
When the objective $f$ and all constraints are linear (or affine), the problem is called a **Linear Program (LP)**. Here, $f(\underline{x})$ is the dot product of fixed cost weights $\underline{c}$ and decision variables $\underline{x}$: $$\begin{aligned} \min_{\underline{x} \in \mathbb{R}^n} \quad & f(\underline{x}) = \underline{c}^T \underline{x} \\ \text{subject to} \quad & A\underline{x} \le \underline{b} \end{aligned}$$**No separate equality category is needed:** Any single equality constraint can be rewritten as two opposing inequality constraints and absorbed directly into $A\underline{x} \le \underline{b}$ (which can also be written in standard inequality form as $g(\underline{x}) = A\underline{x} - \underline{b} \le 0$): $$h(\underline{x}) = 0 \iff \begin{cases} h(\underline{x}) \le 0 \\ -h(\underline{x}) \le 0 \end{cases}$$Packing all of our shopping constraints—calories, protein, buying **exactly 1 burger** ($x_1 \le 1$ and $x_1 \ge 1$), and non-negative item counts ($x_i \ge 0$)—into a single $A\underline{x} \le \underline{b}$ matrix system gives: $$\underline{c}^T = [3.99,\; 1.49,\; 4.99]$$$$A\underline{x} = \begin{bmatrix} -450 & -300 & -700 \\ -9 & 0 & -4 \\ 1 & 0 & 0 \\ -1 & 0 & 0 \\ -1 & 0 & 0 \\ 0 & -1 & 0 \\ 0 & 0 & -1 \end{bmatrix} \begin{bmatrix} x_1 \\ x_2 \\ x_3 \end{bmatrix} \le \begin{bmatrix} -2000 \\ -100 \\ 1 \\ -1 \\ 0 \\ 0 \\ 0 \end{bmatrix} \quad \begin{pmatrix} \text{-calories} \le -2000 \;\; (\text{at least 2000 kcal}) \\ \text{-protein} \le -100 \;\; (\text{at least 100g protein}) \\ x_1 \le 1 \;\; (\text{at most one burger}) \\ -x_1 \le -1 \;\; (\text{at least one burger}) \\ -x_1 \le 0 \;\; (\text{non-negativity: } x_1 \ge 0) \\ -x_2 \le 0 \;\; (\text{non-negativity: } x_2 \ge 0) \\ -x_3 \le 0 \;\; (\text{non-negativity: } x_3 \ge 0) \end{pmatrix}$$ The size of this matrix demonstrates a key practical reality of optimisation: much of the work lies in massaging real-world rules into the exact standard matrix form a solver expects.

> We make the parameters negative because the solver only accepts `≤` (less-than-or-equal-to) signs, where as, most real-world problems are **`≥` (greater-than-or-equal-to)**. Note that the 3$^{rd}$ rule remains positive, thats because "at least one burger" is already a $A\underline{x} \le \underline{b}$ constraint. 
---
### Feasible Set & Infeasibility
_Once we add constraints, what valid options are actually left—and what happens when the constraints contradict each other?_

The **feasible set** is the set of all input options $\underline{x}$ that satisfy every constraint simultaneously.
##### Case 1: A Trivial (Single-Point) Feasible Set
Consider the following constrained problem:

$$\begin{aligned}
\min_{\underline{x} \in \mathbb{R}^2} \quad & f(\underline{x}) \\
\text{subject to} \quad & \begin{bmatrix} 1 & 2 \\ 3 & 5 \end{bmatrix} \underline{x} = \underline{0}
\end{aligned}$$
Because the constraint is $A\underline{x} = \underline{0}$, the feasible options are the vectors in the **kernel (null space)** of $A$:
* **Rank = 2:** The two columns of $A$ are linearly independent, so $A$ is invertible and its columns form a basis for $\mathbb{R}^2$.
* **Image = $\mathbb{R}^2$:** The outputs $A\underline{x}$ can reach all of $\mathbb{R}^2$ ($\dim(\text{Im}(A)) = 2$).
* **Nullity = 0:** By the **Rank–Nullity Theorem** ($\text{rank}(A) + \text{nullity}(A) = 2$), we get $2 + 0 = 2$, so $\dim(\ker(A)) = 0$.
* **Trivial Kernel:** $\ker(A) = \{\underline{0}\}$, meaning the only vector mapped to $\underline{0}$ is the zero vector itself.

Therefore, the feasible set contains **only 1 option**: $\underline{x} = \begin{bmatrix} 0 \\ 0 \end{bmatrix}$ (no matter what $f(\underline{x})$ is).
##### Case 2: Infeasibility (Empty Feasible Set)
If we over-constrain a problem so that no vector can satisfy all constraints at once—for example, requiring both $x < 2$ and $x > 3$—the feasible set is empty ($\emptyset$). In this case, no solution exists and the problem is **infeasible**.

---
### Quadratic Programs (QP) 
A **Quadratic Program (QP)** minimises a cost function made of a **quadratic form** ($\underline{x}^T Q \underline{x}$) plus an optional **linear term** ($\underline{c}^T \underline{x}$), subject to **linear constraints**: $$\begin{aligned} \min_{\underline{x} \in \mathbb{R}^n} \quad & f(\underline{x}) = \underline{x}^T Q \underline{x} + \underline{c}^T \underline{x} \\ \text{subject to} \quad & A\underline{x} \le \underline{b} \end{aligned}$$**Quadratic objective + linear constraints:** Keeping the constraints linear preserves **convexity** (when $Q$ is positive semi-definite), which makes solving fast and reliable. 

---
#### 1. The Building Block: Quadratic Form ($\underline{x}^T Q \underline{x}$) 
A **quadratic form** takes a square matrix $Q$ and a vector $\underline{x}$ and collapses them into a single **scalar** expression: $$\underbrace{\begin{bmatrix} x_1 & x_2 \end{bmatrix}}_{1 \times 2} \underbrace{\begin{bmatrix} 1 & 3 \\ 2 & 5 \end{bmatrix}}_{2 \times 2} \underbrace{\begin{bmatrix} x_1 \\ x_2 \end{bmatrix}}_{2 \times 1} \;\longrightarrow\; (1 \times 1 \text{ scalar})$$ In summation notation, it pairs every $x_i$ with every $x_j$, multiplies by $Q_{ij}$, and sums them all up: 
$$\underline{x}^T Q \underline{x} = \sum_{i=1}^{n} \sum_{j=1}^{n} Q_{ij} x_i x_j$$

| Stage                                                                                  | Description                                                                                                               | Formula                                                                                                                                           |
| :------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------ | :------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Stage 1:** Matrix $\times$ Column Vector ($Q\underline{x}$)                          | Produces a vector of degree-1 (linear) expressions.                                                                       | $\begin{bmatrix} 1 & 3 \\ 2 & 5 \end{bmatrix} \begin{bmatrix} x_1 \\ x_2 \end{bmatrix} = \begin{bmatrix} x_1 + 3x_2 \\ 2x_1 + 5x_2 \end{bmatrix}$ |
| **Stage 2:** Row Vector $\times$ New Column Vector ($\underline{x}^T(Q\underline{x})$) | Multiplies every degree-1 term by another $x$, bumping every term to degree 2.                                            | $\begin{bmatrix} x_1 & x_2 \end{bmatrix} \begin{bmatrix} x_1 + 3x_2 \\ 2x_1 + 5x_2 \end{bmatrix} = x_1(x_1 + 3x_2) + x_2(2x_1 + 5x_2)$            |
| **Stage 3:** Expand & Combine Like Terms                                               | Grouping the off-diagonal cross-terms ($3x_1x_2 + 2x_2x_1 = 5x_1x_2$) gives a pure **degree-2 multivariable polynomial**. | $= x_1^2 + 5x_1x_2 + 5x_2^2$                                                                                                                      |

---
#### 2. Worked Example: Least-Squares Polynomial Fitting 
A classic example of an unconstrained QP is fitting a polynomial curve to data points $(x_i, y_i)$. 

**Step 1 — Write predictions as matrix multiplication:** 
We represent a cubic polynomial as a dot product with learned weights $\underline{w}$, and stack all data instances into a design matrix $A$ (pre-computing powers of $x$): $$A = \begin{bmatrix} 1 & x_1 & x_1^2 & x_1^3 \\ 1 & x_2 & x_2^2 & x_2^3 \\ 1 & x_3 & x_3^2 & x_3^3 \\ \vdots & \vdots & \vdots & \vdots \end{bmatrix}, \qquad \underline{w} = \begin{bmatrix} w_0 \\ w_1 \\ w_2 \\ w_3 \end{bmatrix}, \qquad \underline{y} = \begin{bmatrix} y_1 \\ y_2 \\ y_3 \\ \vdots \end{bmatrix}$$ Our model's predictions for every row are simply $\hat{\underline{y}} = A\underline{w}$. 

**Step 2 — Minimise the squared residuals ($L_2$ norm squared):** 
Least-squares regression minimises the squared $L_2$ norm of the residual vector $\underline{v} = \underline{y} - A\underline{w}$ (remembering that $\|\underline{v}\|_2^2 = \underline{v}^T \underline{v} = \sum v_i^2$): $$\min_{\underline{w} \in \mathbb{R}^4} \|\underline{y} - A\underline{w}\|_2^2 = (\underline{y} - A\underline{w})^T (\underline{y} - A\underline{w})$$ **Step 3 — Expand into QP standard form:** 
Multiplying out the transpose product gives: $$= \underline{y}^T \underline{y} - 2\underline{y}^T A\underline{w} + \underline{w}^T A^T A\underline{w}$$Because $\underline{y}$ and $A$ are **known data** and $\underline{w}$ is the **decision variable**, the constant $\underline{y}^T \underline{y}$ doesn't affect where the minimum occurs and can be dropped. 

This leaves an **unconstrained Quadratic Program**: $$\min_{\underline{w}} \quad \underline{w}^T Q \underline{w} + \underline{c}^T \underline{w} \qquad \text{where } Q = A^T A \;\text{ and }\; \underline{c}^T = -2\underline{y}^T A$$ **What each piece is doing intuitively:** 
* **Linear pull ($\underline{c}^T = -2\underline{y}^T A$):** Multiplying known targets $\underline{y}^T$ by known features $A$ collapses all raw data into a single fixed row vector (e.g., $[-14.2,\; -38.5,\; -112.0,\; -340.1]$), measuring how strongly each basis feature ($1, x, x^2, x^3$) correlates with $\underline{y}$ and pulling $\underline{w}$ toward matching the data. 
* **Quadratic curvature ($Q = A^T A$):** Penalises large weights quadratically so $\underline{w}$ settles at a finite minimum rather than overshooting to $-\infty$. > 

> **Key Takeaway:** A huge part of being effective at optimisation is using linear algebra manipulations like this to massage a messy real-world objective into a standard LP or QP template that a solver can handle out of the box.

--- 
### The Optimisation Landscape ("Zoology")
Before jumping into how solvers actually find answers, it helps to see how problem types fit together:
$$\text{Linear Programs (LP)} \;\subset\; \text{Quadratic Programs (QP)} \;\subset\; \text{Convex Problems} \;\subset\; \text{General Non-Convex (e.g., Neural Networks)}$$
* **Why not jump straight to Neural Network optimisers?** Whenever a problem can be framed as a **convex problem** (like an LP or QP), convex solvers are vastly superior: they are **faster**, mathematically guarantee finding the **true global optimum** (rather than getting stuck in local minima), and are **easy to specify** in solver packages (such as `CVXPY` in Python or `JuMP` in Julia).
* **The Art of Formulation:** Looking back at the general constrained form ($\min f(\underline{x})$ s.t. $g(\underline{x}) \le 0, \; h(\underline{x}) = 0$), the more mathematical structure you preserve in $f$, $g$, and $h$, the stronger the algorithm you can use. Much of real-world optimisation is the art of **relaxation**—slightly modifying a hard problem so it fits into a fast convex class.
* **The Solver Roadmap:** Constrained problems are harder to solve directly, so we start by learning **unconstrained optimisation** (ignoring $g$ and $h$). Later, we will use a clever trick called the **Lagrangian** to convert constrained problems into unconstrained ones.

---
### Solving Unconstrained Optimisation (1D Intuition)
Consider a simple unconstrained function like $f(x) = x^2$. How does an algorithm find the minimum without seeing the whole graph at once?
#### 1. First-Order Necessary Condition ($f'(x) = 0$)
At a smooth minimum, the tangent line is completely flat—the rate of change is zero:
$$f'(x) = 0$$
* **Is $f'(x) = 0$ a *necessary* condition?** **Yes** (for smooth unconstrained functions, you cannot be at the bottom of a valley if the ground is still sloping).
* **Is $f'(x) = 0$ a *sufficient* condition?** **No.** A flat slope only tells you that you are at a **stationary point**—you could be at a minimum, the peak of a hill (like the top of a sine wave), or a flat terrace in the middle of a slope.
#### 2. Stepping Downhill (Linear Approximation)
By the definition of a derivative, if we take a small step $\Delta x$, the change in our function is approximately the slope times the step:
$$f(x + \Delta x) \approx f(x) + f'(x)\Delta x$$
To make $f(x + \Delta x)$ smaller than $f(x)$, we always step in the **opposite direction of the slope**:
* If $f'(x) > 0$ (sloping up to the right), choose $\Delta x < 0$ (step left).
* If $f'(x) < 0$ (sloping down to the right), choose $\Delta x > 0$ (step right).
* Repeat until $f'(x) \approx 0$.
#### 3. The Second Derivative Test (Curvature)
Because stopping at $f'(x) = 0$ could land us on a peak instead of a valley, we check the **second derivative** $f''(x)$—the rate of change of the slope, which measures **curvature**:

| Curvature at $f'(x) = 0$ | Geometric Shape | Classification |
| :--- | :--- | :--- |
| **$f''(x) > 0$** (positive) | Upward bowl ($\cup$) | **Local Minimum** (a valley bottom) |
| **$f''(x) < 0$** (negative) | Downward arch ($\cap$) | **Local Maximum** (a hill peak) |
| **$f''(x) = 0$** (zero) | Flat terrace / inflection (e.g., $x^3$ at $0$) | **Inconclusive / Inflection Point** (neither min nor max) |

> **Local vs. Global Minima:** Even when $f'(x) = 0$ and $f''(x) > 0$, calculus only guarantees a **local minimum** (the lowest point in your immediate neighborhood). In non-convex functions, there may be a much deeper valley elsewhere—the **global minimum**. (In convex problems, any local minimum is automatically the global minimum.)

To clarify, to find the minima we have a second check that the second derivative is ($f''(x) > 0$), this ensures that any movements ($f(x + \Delta x)$) are sloping upwards, meaning we are in a valley/minima

Note, we only say this is sufficient. This means **$f'(x) = 0$ and $f''(x) > 0$** $\implies$ **100% sufficient for a _local_ minimum** (lowest point in its immediate neighborhood). 

**Local $\to$ Global:** To know if that valley is the **global** minimum across the entire function, you either need **convexity** (which guarantees only one bowl exists) or you have to compare all local minima and boundary points.

The gradient and the derivative is local information. It's information about exactly where you are. It doesn't give you global information.

Finding the global minima of functions that are non-trivial, like neural networks, is what's known as an NP hard problem in the general case.

---
## Vector Calculus
So far, we have worked with single-variable calculus—functions mapping one input ($x$) to one output ($y$). **Vector calculus** blends linear algebra with calculus to handle functions with **multiple inputs** and potentially **multiple outputs** (starting here with a single scalar output).

---
### 1. Multiple Optimisation Variables & Function Types 
When optimising over multiple decision variables, our input becomes a vector: $$f(\underline{x}) = x_1^2 + 3x_2^2, \qquad \underline{x} = \begin{bmatrix} x_1 \\ x_2 \end{bmatrix}$$
Visualising two inputs ($x_1, x_2$) against one output ($f(\underline{x})$) requires a **3D surface**, or a **2D contour plot** that represents output height using colour bands and level curves: 

![[3d_2_vars.png|3d playn with two vars against the output f(x)|255]]                     ![[contour_plot.png|contour plot|example of a contour plot birds eye view|173]]

Just like in 1D, the minimum sits at the **flat bottom** of the bowl—except now we must define "flatness" across multiple independent variables at once. **Multivariable Function Classifications:** 
* **Scalar-valued function** (multiple inputs $\rightarrow$ single scalar output): 
$$f(x_1, x_2) = 3x_1^2 + 5x_1 x_2$$
* **Vector-valued function** (multiple inputs $\rightarrow$ vector of outputs): 
* $$\underline{f}(x_1, x_2) = \begin{bmatrix} 3x_1^2 + 5x_1 x_2 \\ x_2^2 + 3x_1 \sin(x_2) \end{bmatrix}$$
---
### 2. Contour Plots & Cross Sections 
Think of a contour plot like a topographic map: $z = f(x_1, x_2)$, where $x_1$ is longitude, $x_2$ is latitude, and $z$ is altitude. On a surface, **steepness depends on which direction you walk**. To measure steepness along a single axis, we slice the surface with a **cross section** by freezing one variable at a constant value (e.g., $x_2 = n$): 

![[cross_section_1.png| contour plot with a cross function line at x_2 = n]]

Along this slice ($x_2 = -5$), $x_2$ cannot change, turning $f(x_1, x_2) = 3x_1^2 + 5x_1 x_2$ into a standard **1D function** of $x_1$ alone: $$g(x_1) = f(x_1, -5) = 3x_1^2 - 25x_1$$ Walking along this slice on the contour plot, the height starts high (light) for very negative $x_1$, drops steeply into a wide, flat valley (large gaps between contour lines), and then rises gently again as $x_1$ grows large. * Because $g(x_1)$ is 1D, we can differentiate it normally: 
$$g'(x_1) = 6x_1 - 25$$
![[cross_section_2_fixed.png|cross section where we keep x_2 fixed and vary x_1 to change theouptut f(x_1n)|474]]


---
### 3. Partial Derivatives ($\partial$) 
Taking the derivative while holding all other variables constant is called a **partial derivative** (written with $\partial$ instead of $\mathrm{d}$). It asks: *"What is the steepness if I move purely in the $x_1$ direction?"* $$\frac{\partial f}{\partial x_1}(x_1, x_2) = 6x_1 + 5x_2$$ **Rules of thumb when differentiating with respect to $x_1$** (treat every other variable as a plain number): 
* **Standalone constants vanish to $0$:** $$\frac{\partial}{\partial x_1}(3x_1^2 + 4x_2^2) = 6x_1 + 0 = 6x_1$$ 
* **Attached constants stay as multipliers:** $$\frac{\partial}{\partial x_1}(5x_2 \cdot x_1) = 5x_2 \cdot (1) = 5x_2$$ *(This is called the **partial derivative of $f$ with respect to $x_1$**. With $n$ variables, you simply freeze the other $n - 1$ variables as constants.)* 
---
### 4. Directional Derivatives & The Gradient ($\nabla$) 
What if we want the steepness along a diagonal direction, such as $\underline{v} = \begin{bmatrix} 3 \\ 1 \end{bmatrix}$, rather than purely along $x_1$ or $x_2$? Because the axis directions form a basis, moving along $\underline{v} = [3, 1]^T$ simply means taking $3$ steps in the $x_1$ direction and $1$ step in the $x_2$ direction, adding up the slope contributions from each: $$D_{\underline{v}} f = 3\frac{\partial f}{\partial x_1} + 1\frac{\partial f}{\partial x_2} = \begin{bmatrix} 3 & 1 \end{bmatrix} \begin{bmatrix} \dfrac{\partial f}{\partial x_1} \\[1em] \dfrac{\partial f}{\partial x_2} \end{bmatrix}$$                                           ![[partial_Deriviate_basis.png|partial derivative using the cross section like on a contour plot to climb across using a partial derivative|323]]

* **The Gradient ($\nabla f$):** Stacking all partial derivatives into a single column vector gives the **gradient** (read "nabla $f$"), which maps $\nabla f : \mathbb{R}^2 \to \mathbb{R}^2$ and points in the direction of steepest ascent: 
$$\nabla f(x_1, x_2) = \begin{bmatrix} \dfrac{\partial f}{\partial x_1}(x_1, x_2) \\[1em] \dfrac{\partial f}{\partial x_2}(x_1, x_2) \end{bmatrix}$$
* **Directional Derivative:** Taking the dot product of the gradient with a direction vector $\underline{v}$ gives the rate of change along $\underline{v}$ (note: divide $\underline{v}$ by $\|\underline{v}\|$ for the true unit-step slope):  $$\langle \nabla f, \underline{v} \rangle = \underline{v}^T \nabla f$$
> The succinct understand here is that instead of having to slice a 3d surface in infinitely many diagonal directions and compute a brand-new derivative for every possible angle $\underline{v}$, you only ever need to compute **$n$ partial derivatives** (one for each coordinate axis, e.g., $x_1$ and $x_2$). Once you have those $n$ numbers, they act as a complete "basis" for slope at that point—letting you calculate the slope in **any** direction $\underline{v}$ across the entire $360^\circ$ compass using a single dot product.
> 
> Without this property, finding the downhill direction in a 1,000-variable optimisation problem (or a 1-million-parameter neural network) would be impossible—you would have to test millions of random compass directions at every single step just to see which way goes downhill.
> 
> 1. **Compute $n$ axis slopes once:** You compute $\nabla f(\underline{x})$ (which automatic differentiation does in a single pass).
> 2. **Know every direction simultaneously:** That single vector $\nabla f(\underline{x})$ instantly encodes the slope in _every_ direction $\underline{v}$ via $\nabla f(\underline{x}) \cdot \underline{v}$.
> 3. **Steepest direction is free:** By the geometry of the dot product ($\nabla f \cdot \underline{v} = \Vert{}\nabla f\Vert{}\Vert{}\underline{v}\Vert{}\cos\theta$), the dot product is maximised when $\underline{v}$ points in the **exact same direction as $\nabla f$** ($\theta = 0^\circ$), and minimised when $\underline{v}$ points in the **exact opposite direction, $-\nabla f$** ($\theta = 180^\circ$). So you don't even have to search for the steepest downhill path—$-\nabla f(\underline{x})$ hands it to you directly.

Note, I think this still assumes that $v$ is small, i.e. it is analogous to small df moves. 
$$= \begin{bmatrix} 3 & 1 \end{bmatrix} \begin{bmatrix} \dfrac{\partial f}{\partial x_1} \\[1em] \dfrac{\partial f}{\partial x_2} \end{bmatrix}$$

$$\nabla f(x) = \begin{bmatrix} \dfrac{\partial f}{\partial x_1}(x) \\ \dfrac{\partial f}{\partial x_2}(x) \\ \vdots \end{bmatrix}$$
First-Order Linear Approximation (General Directional Derivative Formula)
$$f(x + v) \approx f(x) + \langle \nabla f(x), v \rangle$$
- Angle brackets is another way to write dot product

---
### 5. Finding the Flat Bottom (First-Order Optimality Condition) 
On a multivariable surface, being at a **flat bottom** means the slope must be zero in **every** possible direction $\underline{v}$: $$\langle \nabla f, \underline{v} \rangle = \begin{bmatrix} v_1 & v_2 \end{bmatrix} \begin{bmatrix} \dfrac{\partial f}{\partial x_1} \\[1em] \dfrac{\partial f}{\partial x_2} \end{bmatrix} = 0 \qquad \forall\, \underline{v}$$ The only way this dot product equals zero for *every* direction $\underline{v}$ is if **every single partial derivative is zero**—meaning the gradient itself is the zero vector: $$\nabla f(\underline{x}) = \underline{0}$$
> **Summary Comparison (1D vs. Multivariable Necessary Condition):** > * **1D:** $f'(x) = 0$ > * **Multivariable:** $\nabla f(\underline{x}) = \underline{0}$ (all partial derivatives equal $0$ simultaneously)

---
### 6. Vector-Valued Functions & The Jacobian Matrix
When a function has **multiple inputs** and **multiple outputs** ($\underline{f} : \mathbb{R}^n \to \mathbb{R}^m$), we can break it down into stacked scalar functions $f_1, f_2, \dots, f_m$:

$$\underline{f}(\underline{x}) = \begin{bmatrix} f_1(\underline{x}) \\ f_2(\underline{x}) \\ \vdots \\ f_m(\underline{x}) \end{bmatrix}$$

Because each $f_i(\underline{x})$ is a scalar function, each one has its own gradient vector. Taking the gradient of each output function and stacking them as **rows** produces a matrix called the **Jacobian matrix** (written $J$ or $\nabla \underline{f}$):

$$J(\underline{x}) = \nabla \underline{f}(\underline{x}) = \begin{bmatrix} \nabla f_1(\underline{x})^T \\ \nabla f_2(\underline{x})^T \\ \vdots \\ \nabla f_m(\underline{x})^T \end{bmatrix}$$

**Worked Example ($2$ inputs $\rightarrow$ $2$ outputs):**
Consider the vector-valued function:

$$\underline{f}(x_1, x_2) = \begin{bmatrix} f_1(x_1, x_2) \\ f_2(x_1, x_2) \end{bmatrix} = \begin{bmatrix} 3x_1^2 + 5x_1 x_2 \\ x_2^2 + 3x_1 \sin(x_2) \end{bmatrix}$$

Differentiating each output row with respect to $x_1$ (column 1) and $x_2$ (column 2) gives a $2 \times 2$ Jacobian matrix:

$$J(x_1, x_2) = \begin{bmatrix} \dfrac{\partial f_1}{\partial x_1} & \dfrac{\partial f_1}{\partial x_2} \\[1em] \dfrac{\partial f_2}{\partial x_1} & \dfrac{\partial f_2}{\partial x_2} \end{bmatrix} = \begin{bmatrix} 6x_1 + 5x_2 & 5x_1 \\ 3\sin(x_2) & 2x_2 + 3x_1 \cos(x_2) \end{bmatrix}$$

**General Form ($n$ inputs $\rightarrow$ $m$ outputs):**
More generally, for **$n$ inputs** ($x_1, \dots, x_n$) and **$m$ outputs** ($f_1, \dots, f_m$), the Jacobian has dimensions **$m \times n$** ($\text{outputs} \times \text{inputs}$):

$$J(\underline{x}) = \begin{bmatrix} 
\dfrac{\partial f_1}{\partial x_1} & \dfrac{\partial f_1}{\partial x_2} & \cdots & \dfrac{\partial f_1}{\partial x_n} \\[1.2em] 
\dfrac{\partial f_2}{\partial x_1} & \dfrac{\partial f_2}{\partial x_2} & \cdots & \dfrac{\partial f_2}{\partial x_n} \\[0.8em] 
\vdots & \vdots & \ddots & \vdots \\[0.8em] 
\dfrac{\partial f_m}{\partial x_1} & \dfrac{\partial f_m}{\partial x_2} & \cdots & \dfrac{\partial f_m}{\partial x_n} 
\end{bmatrix} \quad \begin{matrix} \leftarrow \text{row } 1 \text{ (output } f_1\text{)} \\ \leftarrow \text{row } 2 \text{ (output } f_2\text{)} \\ \vdots \\ \leftarrow \text{row } m \text{ (output } f_m\text{)} \end{matrix}$$

* **Moving across columns ($\rightarrow$):** You change which **input variable** ($x_1, x_2, \dots, x_n$) you differentiate with respect to.
* **Moving down rows ($\downarrow$):** You move through the different **output functions** ($f_1, f_2, \dots, f_m$).

---
##### 7. Second Derivatives in Multiple Dimensions: The Hessian & Eigenvalues
In 1D, stopping at $f'(x) = 0$ wasn't enough—we needed $f''(x) > 0$ to confirm we were in a valley rather than on a peak. In multiple dimensions, stopping at $\nabla f(\underline{x}) = \underline{0}$ has the exact same problem: you could be at a **local minimum**, a **local maximum**, or a **saddle point** (curving up in one direction like a valley, and down in another like a Pringle chip).
###### The Hessian Matrix ($H$)
Because the gradient $\nabla f(\underline{x})$ is a vector-valued function ($\mathbb{R}^n \to \mathbb{R}^n$), taking its **Jacobian** gives an $n \times n$ symmetric matrix of all second-order partial derivatives, called the **Hessian matrix**:

$$H(\underline{x}) = \nabla^2 f(\underline{x}) = \begin{bmatrix} 
\dfrac{\partial^2 f}{\partial x_1^2} & \dfrac{\partial^2 f}{\partial x_1 \partial x_2} & \cdots & \dfrac{\partial^2 f}{\partial x_1 \partial x_n} \\[1.2em] 
\dfrac{\partial^2 f}{\partial x_2 \partial x_1} & \dfrac{\partial^2 f}{\partial x_2^2} & \cdots & \dfrac{\partial^2 f}{\partial x_2 \partial x_n} \\[0.8em] 
\vdots & \vdots & \ddots & \vdots \\[0.8em] 
\dfrac{\partial^2 f}{\partial x_n \partial x_1} & \dfrac{\partial^2 f}{\partial x_n \partial x_2} & \cdots & \dfrac{\partial^2 f}{\partial x_n^2} 
\end{bmatrix}$$

*(For smooth functions, mixed partials are equal—$\frac{\partial^2 f}{\partial x_1 \partial x_2} = \frac{\partial^2 f}{\partial x_2 \partial x_1}$—so $H$ is symmetric, $H = H^T$.)*

###### Curvature in Any Direction ($\underline{v}^T H \underline{v}$) & Eigenvalues
Extending the 2nd-order Taylor expansion to vectors around a stationary point ($\nabla f(\underline{x}) = \underline{0}$) shows how the function changes when we take a small step $\underline{v}$:
$$f(\underline{x} + \underline{v}) \approx f(\underline{x}) + \underbrace{\nabla f(\underline{x})^T \underline{v}}_{=\,0} + \frac{1}{2}\underline{v}^T H(\underline{x}) \underline{v}$$
Notice that the curvature term $\underline{v}^T H \underline{v}$ is a **quadratic form**! To be at a true local minimum, the surface must curve **upward** ($\underline{v}^T H \underline{v} > 0$) in **every** possible direction $\underline{v} \neq \underline{0}$.

Rather than testing infinitely many directions $\underline{v}$, we inspect the **eigenvalues** ($\lambda_1, \lambda_2, \dots, \lambda_n$) of $H$ (which represent the curvature along the surface's principal axes):

| Eigenvalues of $H(\underline{x})$ at $\nabla f(\underline{x}) = \underline{0}$ | Matrix Definiteness | Geometric Shape | Classification |
| :--- | :--- | :--- | :--- |
| **All $\lambda_i > 0$** (all strictly positive) | **Positive Definite** ($\underline{v}^T H \underline{v} > 0$) | Upward bowl in every direction | **Local Minimum** |
| **All $\lambda_i < 0$** (all strictly negative) | **Negative Definite** ($\underline{v}^T H \underline{v} < 0$) | Downward dome in every direction | **Local Maximum** |
| **Mix of $\lambda_i > 0$ and $\lambda_i < 0$** | **Indefinite** | Curves up in some directions, down in others | **Saddle Point** |
| **Some $\lambda_i = 0$** (none wrong sign) | **Semi-Definite** | Flat valley/ridge along zero-eigenvalue axis | **Inconclusive** (requires higher-order check) |

> **Connecting Everything Together (1D $\to$ Multivariable $\to$ Quadratic Programs):**
> * **1D Second Derivative Test:** $f'(x) = 0$ and $f''(x) > 0 \implies$ local minimum.
> * **Multivariable Second Derivative Test:** $\nabla f(\underline{x}) = \underline{0}$ and all eigenvalues of $H(\underline{x}) > 0$ ($H$ is positive definite) $\implies$ local minimum.
> * **Link to Quadratic Programs:** For a pure quadratic form $f(\underline{x}) = \frac{1}{2}\underline{x}^T Q \underline{x} + \underline{c}^T \underline{x}$ (with symmetric $Q$), the Hessian is simply $H(\underline{x}) = Q$. That is why a QP is **convex** (has a single global bowl) whenever $Q$ has no negative eigenvalues!

---
###### Worked Example: Hessian & Second Derivative Test
Consider the bowl-shaped function from earlier:

$$f(\underline{x}) = x_1^2 + 3x_2^2, \qquad \underline{x} = \begin{bmatrix} x_1 \\ x_2 \end{bmatrix}$$

1. **First Derivative (Gradient Vector $\nabla f$):**
   Differentiating with respect to each variable gives a $2$-output vector:
   $$\nabla f(\underline{x}) = \begin{bmatrix} \dfrac{\partial f}{\partial x_1} \\[1em] \dfrac{\partial f}{\partial x_2} \end{bmatrix} = \begin{bmatrix} 2x_1 \\ 6x_2 \end{bmatrix}$$
   Setting $\nabla f(\underline{x}) = \underline{0}$ gives the stationary point $(x_1, x_2) = (0, 0)$.

2. **Second Derivative (Hessian Matrix $\nabla^2 f$):**
   Taking the Jacobian of the gradient vector gives the $2 \times 2$ matrix of second partial derivatives:
   $$H(\underline{x}) = \nabla^2 f(\underline{x}) = \begin{bmatrix} \dfrac{\partial^2 f}{\partial x_1^2} & \dfrac{\partial^2 f}{\partial x_1 \partial x_2} \\[1em] \dfrac{\partial^2 f}{\partial x_2 \partial x_1} & \dfrac{\partial^2 f}{\partial x_2^2} \end{bmatrix} = \begin{bmatrix} 2 & 0 \\ 0 & 6 \end{bmatrix}$$

3. **Eigenvalue & Contour Plot Check at $(0, 0)$:**
   * Because $H(0, 0)$ is diagonal, its eigenvalues are simply its diagonal entries: **$\lambda_1 = 2$** and **$\lambda_2 = 6$**.
   * Both eigenvalues are strictly positive ($2 > 0$ and $6 > 0$), so $H$ is **positive definite** and $(0, 0)$ is a confirmed **local (and global) minimum**.
   * **Geometric link to the contour plot:** Because $\lambda_2 = 6 > \lambda_1 = 2$, the bowl rises three times as steeply along the $x_2$-axis as along the $x_1$-axis—which is why the contour ellipses appear squished vertically along $x_2$ and stretched horizontally along $x_1$.

---
###### Worked Example 2: Saddle Points & Non-Constant Hessians
Consider the non-convex function:
$$f(x, y) = y^3 + xy^2 - 4x$$
1. **Find Stationary Points ($\nabla f = \underline{0}$):**
$$\nabla f(x, y) = \begin{bmatrix} y^2 - 4 \\ 3y^2 + 2xy \end{bmatrix} = \begin{bmatrix} 0 \\ 0 \end{bmatrix}$$
   * Top row: $y^2 - 4 = 0 \implies y = \pm 2$.
   * Bottom row ($3y^2 + 2xy = 0$):
     * When $y = -2 \implies 12 - 4x = 0 \implies x = 3$, giving **$(3, -2)$**.
     * When $y = 2 \implies 12 + 4x = 0 \implies x = -3$, giving **$(-3, 2)$**.

2. **Compute & Evaluate the Hessian ($\nabla^2 f$):**
   Unlike a pure quadratic bowl, this Hessian varies with $(x, y)$ and has non-zero off-diagonal mixed partials:
$$H(x, y) = \begin{bmatrix} 0 & 2y \\ 2y & 6y + 2x \end{bmatrix}$$
   * **At $(3, -2)$:** $H(3, -2) = \begin{bmatrix} 0 & -4 \\ -4 & -6 \end{bmatrix}$
   * **At $(-3, 2)$:** $H(-3, 2) = \begin{bmatrix} 0 & 4 \\ 4 & 6 \end{bmatrix}$

3. **Classify via Eigenvalues ($\det(H) = \lambda_1 \lambda_2$):**
   At both points, $\det(H) = 0 - 16 = -16 < 0$. Because the product $\lambda_1 \lambda_2$ is negative, the eigenvalues have **mixed signs** ($\lambda_1 > 0$ and $\lambda_2 < 0$), proving that **both stationary points are saddle points** and no local minimum exists.

> Check Eigenvalues via the Determinant Shortcut ($\det(H) = \lambda_1 \lambda_2$)
> For any $2 \times 2$ matrix, the **determinant equals the product of the two eigenvalues** ($\det(H) = \lambda_1 \cdot \lambda_2$):
> - **At $(3, -2)$:** $\det(H) = (0)(-6) - (-4)(-4) = \mathbf{-16 < 0}$
> - **At $(-3, 2)$:** $\det(H) = (0)(6) - (4)(4) = \mathbf{-16 < 0}$
> Because $\lambda_1 \cdot \lambda_2 = -16 < 0$ at both points, **one eigenvalue must be positive ($\lambda_1 > 0$) and one must be negative ($\lambda_2 < 0$)**. This proves both points are **saddle points**—and because $f(x, y)$ has no other stationary points, this function has **no local or global minimum anywhere** (it falls off to $-\infty$ along the ridges shown in the 3D plot).



---
## Taylor Series
A **Taylor series** approximates an unknown or complicated function near a known point using a **polynomial** built from the function's value and its derivatives at that single point.

> Even though Taylor Series is a general calculus concept rather than strictly a sub-branch of vector calculus, it is the **mathematical bridge** that connects everything we just learned (gradients and second derivatives) to how iterative optimisers actually step toward a minimum ($f(\underline{x} + \Delta\underline{x}) \approx f(\underline{x}) + \nabla f(\underline{x})^T \Delta\underline{x} + \frac{1}{2}\Delta\underline{x}^T H \Delta\underline{x}$).

---
### 1. The Tunnel Scenario (Setting Up the Problem) 
Imagine a car entering a $100\text{ m}$ tunnel at time $t = 0$ and position $x(0) = 0$, travelling at $40\text{ m/s}$ just before entry. Once inside the tunnel, we lose sight of the car—its speed might change—and we want to **estimate its position after $1\text{ second}$** ($\Delta t = 1$). 
* **Vertical axis ($y$):** Position $x(t)$ in metres (tunnel entry at $0$, exit at $100$). 
* **Horizontal axis ($x$):** Time $t$ in seconds (entry at $t = 0$). 
* **The Tunnel:** Represented as a blocked-out region spanning position $0$ to $100$ over an unknown time interval.

![[tunnel_example.png|343]]

---
### 2. First-Order Taylor Expansion (Linear Approximation) 
If we only know the car's position and velocity at entry ($t = 0$), our best guess is to assume **constant velocity** ($40\text{ m/s}$), projecting a straight tangent line into the tunnel: 
$$x(\Delta t) \approx b\,\Delta t + c$$
* **Offset ($c = x(0) = 0$):** Where the car starts at $\Delta t = 0$. 
* **Slope ($b = x'(0) = 40$):** Ideally we would use the true velocity inside the tunnel, $x'(\Delta t)$, but since we don't know it, we extrapolate using the derivative at the entry point, $x'(0)$. 

Substituting $c = x(0)$ and $b = x'(0)$ gives the **First-Order Taylor Expansion**: 
$$x(\Delta t) \approx x(0) + x'(0)\Delta t$$
* **Prediction at $\Delta t = 1\text{ s}$:** $x(1) \approx 0 + 40(1) = 40\text{ m}$. 
* **Key insight:** Outside the tunnel, the true curve could be wavy and wild—we don't care. We are only building a local straight-line model from a single known point $(0, x(0))$ and its slope $x'(0)$ to make predictions inside the unknown region.
---
### 3. Second-Order Taylor Expansion (Adding Acceleration) 
What if the car is **accelerating** as it enters the tunnel (say, at $2\text{ m/s}^2$)? A straight line will underestimate its distance. Acceleration is the derivative of velocity, meaning it is the **second derivative** of position: $x''(0)$. With **3 pieces of information** at $t = 0$—position $x(0)$, velocity $x'(0)$, and acceleration $x''(0)$—we can fit a **quadratic curve** instead of a straight line: $$x(\Delta t) \approx a(\Delta t)^2 + b\,\Delta t + c$$ To find the coefficients $a$, $b$, and $c$, we force our quadratic approximation's value and derivatives at $\Delta t = 0$ to match the car's true values at entry: 
1. **Match Position ($\Delta t = 0$):** $$x(0) = c \implies c = x(0)$$
2. **Match Velocity (1st derivative at $\Delta t = 0$):** $$\frac{\mathrm{d}}{\mathrm{d}(\Delta t)}\big[a(\Delta t)^2 + b\,\Delta t + c\big] = 2a\,\Delta t + b \;\xrightarrow{\Delta t = 0}\; b = x'(0)$$
3. **Match Acceleration (2nd derivative at $\Delta t = 0$):** $$\frac{\mathrm{d}^2}{\mathrm{d}(\Delta t)^2}\big[a(\Delta t)^2 + b\,\Delta t + c\big] = 2a \implies 2a = x''(0) \implies a = \frac{x''(0)}{2}$$
Plugging $a$, $b$, and $c$ back in gives the **Second-Order Taylor Expansion**: 
$$x(\Delta t) \approx x(0) + x'(0)\Delta t + \frac{1}{2}x''(0)(\Delta t)^2$$
> **Reversing the order of the terms** from constant $\rightarrow$ linear $\rightarrow$ quadratic ($x(0) + x'(0)\Delta t + \frac{1}{2}x''(0)(\Delta t)^2$) so you can read it chronologically: _where you started_ $\rightarrow$ _plus velocity effect_ $\rightarrow$ _plus acceleration effect_.
$$x(\Delta t) \approx \underbrace{\frac{x''(0)}{2}}_{a}(\Delta t)^2 + \underbrace{x'(0)}_{b}\Delta t + \underbrace{x(0)}_{c}$$
> **English Interpretation:** 
> Your estimated position after $\Delta t$ seconds equals:  $$\text{(starting position)} \;+\; \text{(initial velocity} \times \Delta t\text{)} \;+\; \tfrac{1}{2}\text{(initial acceleration} \times \Delta t^2\text{)}$$ (With $x''(0) = 2\text{ m/s}^2$ and $\Delta t = 1\text{ s}$, the car reaches $0 + 40(1) + \frac{1}{2}(2)(1)^2 = 41\text{ m}$.)
---
### 4. Summary & General Formula 
Higher-order derivatives continue adding higher-degree polynomial terms (3rd order = cubic, 4th order = quartic, etc.), with a $\frac{1}{k!}$ factor coming from repeated differentiation of $(\Delta t)^k$: 

| Approximation Order     | Polynomial Degree | Formula (around $t = 0$)                                                   | Information Used                   |
| :---------------------- | :---------------- | :------------------------------------------------------------------------- | :--------------------------------- |
| **1st-Order Taylor**    | Linear            | $x(\Delta t) \approx x(0) + x'(0)\Delta t$                                 | Position + Velocity                |
| **2nd-Order Taylor**    | Quadratic         | $x(\Delta t) \approx x(0) + x'(0)\Delta t + \frac{1}{2}x''(0)(\Delta t)^2$ | Position + Velocity + Acceleration |
| **$n$-th Order Taylor** | Degree $n$        | $x(\Delta t) \approx \sum_{k=0}^{n} \frac{x^{(k)}(0)}{k!}(\Delta t)^k$     | All derivatives up to order $n$    |

> **Why This Matters for Optimisation:** > 
> A Taylor series answers the core question of local search: *"How does my objective function $f$ change if I take a small step $\Delta \underline{x}$?"*
> - **Gradient Descent** uses a **1st-order** Taylor approximation (pretending the surface is locally flat/tilted like a plane). 
> - **Newton's Method** uses a **2nd-order** Taylor approximation (fitting a local quadratic bowl using curvature/second derivatives).





---
# Lab
1. [[#Week 6 Extension on Vector/Multivariate Calc]]
2. [[#Week 6 AutoDiff]]
	- [[#Automatic Diff in 10 mins with Julia (Babylonian)]]
		- [[#Notes and Clarification]]
3. [[#Week 7 Content]]


## Week 6 Extension Vector Calc
1. [[#Pre-Study Implicit Differentiation, 3B1B]]
2. [[#Optional Extension Multivariate Finite Differences]]
	- [[#Jacobian Refresher]]
	- [[#Vector-Valued Multivariate Function]]
	- [[#Code Implementation]]
	- [[#Why is a Jacobian useful? (Intuition)]]
	- [[#Neural Networks & Optimization (Gradient Descent)]]
	- [[#Linear Approximation & Control]]
	- [[#Julia Question Applying "Reverse Engineering" Linear Approximation ($J(x) ,w approx b$)]]
		- [[#Diagnosing the Jacobian Matrix]]
	- [[#What is a Jacobian Matrix?]]


### Pre-Study: Implicit Differentiation, 3B1B
With **single-variable input/output functions** like $y = f(x)$, the independent variable ($x$) produces $y$. With derivatives, we are looking at how changes to $x$ impact $y$. 

With $S(x, y) = x^2 + y^2$, both $x$ and $y$ are inputs to $x$ and the output is fixed, e.g. $x^2 + y^2 = 25$.

If we try and look at how changes in $x% impacts $y$ then we run into a problem: 
- Pick an input: $x = 3$. 
- Solve for $y$: $3^2 + y^2 = 25 \implies y^2 = 16 \implies y = \mathbf{+4}$ **or** $y = \mathbf{-4}$.

A single $x$-value produces **two** different $y$-values. It fails the vertical line test and is not a well-defined single function of $x$. 

Instead, $x$ and $y$ are "interdependent values",  $x^2 + y^2 = 25$ is a **constraint** (a relationship) that keeps points $(x, y)$ glued onto a circle of radius $5$. Neither variable is "in charge" as the sole input.
- if you are standing on the circle—say at $(3, 4)$—and you nudge $x$ slightly by $dx$, $y$ is forced to nudge by a specific $dy$ so that $x^2 + y^2$ stays locked at $25$.
---
Implicit differentiation is a direct application of the **multivariable partial derivatives**: 
1. Treat the left side as a 2-input scalar function: $S(x, y) = x^2 + y^2$.
2. For any tiny nudges $(dx, dy)$, the total change in $S$ is:
$$dS = \frac{\partial S}{\partial x}dx + \frac{\partial S}{\partial y}dy = 2x\,dx + 2y\,dy$$
3. Because the circle requires $S(x, y)$ to stay constant at $25$, its total change must be zero ($dS = 0$):
$$2x\,dx + 2y\,dy = 0 \implies \frac{dy}{dx} = -\frac{x}{y}$$
Even though $y$ isn't globally a function of $x$, treating $S(x, y)$ as a 2-input function whose output is frozen at $25$ immediately reveals the exact slope $-\frac{x}{y}$ at any point on the circle

---
### Optional Extension: Multivariate Finite Differences

#### Jacobian Refresher
The purpose of this extension is to understand how multivariate derivatives work. In doing so, we will make a Jacobian (i.e. multivariate derivative) in code.
- _A multivariate function is one that has multiple inputs_
- _A vector-valued function has multiple outputs_

Recall, that scalar derivatives took the form: 
$$\frac{\mathrm{d} f}{\mathrm{d} x}(x) \approx \frac{f(x + \Delta x) - f(x)}{\Delta x}.$$
To consider multivariate, vector-valued functions, have the input $x$ as a vector and the output $f(x)$ is also a vector.  We can denote $f_i(x)$ as the $i^{th}$ entry of the ouput and $x_j$ as the $j^{th}$ entry of the input. 

This gives us a Jacobian Multidimensional derivative: 
$$\frac{\mathrm{d f}}{\mathrm{d}x} = \begin{bmatrix}
\frac{\mathrm{d f_1}}{\mathrm{d}x_1} & \frac{\mathrm{d f_1}}{\mathrm{d}x_2}, \dots, 
\frac{\mathrm{d f_1}}{\mathrm{d}x_m}
\\
\frac{\mathrm{d f_2}}{\mathrm{d}x_1} & \frac{\mathrm{d f_2}}{\mathrm{d}x_2} , \dots, 
\frac{\mathrm{d f_2}}{\mathrm{d}x_m}
\\
\vdots & \vdots \\
\frac{\mathrm{d f_n}}{\mathrm{d}x_1} & \frac{\mathrm{d f_n}}{\mathrm{d}x_2} , \dots, 
\frac{\mathrm{d f_n}}{\mathrm{d}x_m}
\end{bmatrix}.$$

It is important to understand that this is value-vector function. The input vector $x = (x_1, x_2, \dots, x_m)$ is the **exact same set of input variables** for every single row. What changes from row to row is **which output component function** ($f_1, f_2, \dots, f_n$) is using those inputs as a vector-valued function $f(x)$.
- **$m$ columns** = $m$ input variables ($x_1, x_2, \dots, x_m$)
- **$n$ rows** = $n$ output components ($f_1, f_2, \dots, f_n$)
----
Think of a vector-valued function $f(x)$ not as one mysterious black box, but as **$n$ separate scalar functions bundled into a list**, all sharing the exact same vector of inputs $x = \begin{bmatrix} x_1, x_2, \dots, x_m \end{bmatrix}^T$
- Each of these matrix entries is like a scalar derivative. It's the effect on the $i^{th}$ output if you apply a small perturbation to the $j^{th}$ input.
$$f(x) = \begin{bmatrix} f_1(x_1, x_2, \dots, x_m) \\ f_2(x_1, x_2, \dots, x_m) \\ \vdots \\ f_n(x_1, x_2, \dots, x_m) \end{bmatrix}$$
---
Because each output $f_i$ can be affected by _any_ of the inputs $x_j$, the Jacobian is just a bookkeeping table answering **"How sensitive is output row $i$ to input column $j$?"**:
$$\frac{\mathrm{d}f}{\mathrm{d}x} = \begin{bmatrix} \dfrac{\partial f_1}{\partial x_1} & \dfrac{\partial f_1}{\partial x_2} & \cdots & \dfrac{\partial f_1}{\partial x_m} \\ \dfrac{\partial f_2}{\partial x_1} & \dfrac{\partial f_2}{\partial x_2} & \cdots & \dfrac{\partial f_2}{\partial x_m} \\ \vdots & \vdots & \ddots & \vdots \\ \dfrac{\partial f_n}{\partial x_1} & \dfrac{\partial f_n}{\partial x_2} & \cdots & \dfrac{\partial f_n}{\partial x_m} \end{bmatrix} \begin{matrix} \leftarrow \text{How } f_1 \text{ changes as each input } x_j \text{ changes} \\ \leftarrow \text{How } f_2 \text{ changes as each input } x_j \text{ changes} \\ \\ \leftarrow \text{How } f_n \text{ changes as each input } x_j \text{ changes} \end{matrix}$$
- **Move across a row:** You stay on the **same output function** $f_i$ and test nudging each input $x_1, x_2, \dots, x_m$ one by one.
- **Move down a column:** You hold the **same input nudge** $\Delta x_j$ fixed and look at how that single input nudge ripples across all $n$ outputs ($f_1, f_2, \dots, f_n$) simultaneously.
---
#### Vector-Valued Multivariate Function
A vector-valued multivariate function is really simple. It is literally just a function with mutliplier layers. This can be demonstated in Julia using a 1D `Vector` within a function: 
```
mf(x) = [x[1]^2 + sin(x[2]), x[3]*x[2], x[2]^3 + 1]
```
- `mf(x)` is literally a function that takes a 3-element vector `x` in and returns a 3-element vector out
- The input `x` is a vector with **3 elements**: `x[1]`, `x[2]`, and `x[3]`
- Because the formulas depend on more than one input variable, the function is _multivariate_.
- Instead of returning a single number (a scalar), `mf(x)` returns a **3-element Julia `Vector`** containing three separate scalar formulas ($f_1, f_2, f_3$):
	- **Element 1 ($f_1$):** `x[1]^2 + sin(x[2])` $\longrightarrow x_1^2 + \sin(x_2)$
	- **Element 2 ($f_2$):** `x[3]*x[2]` $\longrightarrow x_3 x_2$
	- **Element 3 ($f_3$):** `x[2]^3 + 1` $\longrightarrow x_2^3 + 1$

> **(Thinking ahead)** Since `mf` has **3 outputs** ($f_1, f_2, f_3$) and **3 inputs** (`x[1]`, `x[2]`, `x[3]`), its Jacobian will be a $3 \times 3$ matrix: $$J(x) = \begin{bmatrix} 2x_1 & \cos(x_2) & 0 \\ 0 & x_3 & x_2 \\ 0 & 3x_2^2 & 0 \end{bmatrix}$$

---
#### Code Implementation
The following function is **function factory** (higher-order function). Instantiation starts by passing a step size `Δx`, and it builds and returns a custom differentiation operator `D` that can turn any vector-valued function `f` into its Jacobian function `fd_Jacobian(x)`. 
```
function multivariate_fd_operator(Δx::Number)
	function perturbation(i,n)
		pert = zeros(n)
		pert[i] = Δx
		return pert
	end

	function fd_of_column(f::Function, x, j)
		m = length(x)
		y = (f(x + perturbation(j,m)) - f(x))./Δx 
		return y
	end
	
	function D(f::Function)
		fd_Jacobian(x) = hcat((fd_of_column(f,x, j) for j in 1:length(x))...) 

	return D
end
```
---
##### 1. `perturbation(i, n)` — Builds the single-axis nudge vector
- Creates a vector of `n` zeros and puts `Δx` at index `i`
- To find a partial derivative $\frac{\partial f}{\partial x_j}$, we can only nudge **one** input variable at a time while holding all other inputs completely still.
-  If `n = 3`, `i = 2`, and `Δx = 0.001`, this returns `[0.0, 0.001, 0.0]`
	- Uses Δx as a global function variable. 
---
##### 2. `fd_of_column(f::Function, x, j)` — Computes column `j` of the Jacobian
-  `x + perturbation(j, m)` creates the nudged input vector where only `x[j]` moved by `Δx`
- Note, this is row wise, the `j` is controlled by a loop in function `D`
- `f(x + perturbation(j, m)) - f(x)` subtracts the original output vector from the nudged output vector, giving a vector of changes $[\Delta f_1, \Delta f_2, \dots, \Delta f_n]$.
- `./ Δx` uses Julia's dot-broadcasting to divide **every element** in that vector by `Δx`.
- **`f(x)` outputs all $n$ functions** ($f_1, f_2, f_3$) at once. Since different functions live on **different rows** (Row 1 = $f_1$, Row 2 = $f_2$, Row 3 = $f_3$), the vector `y` has one entry for each row—meaning it spans top-to-bottom down a single column.
- **Result:** A single column vector representing column `j` of the Jacobian:
$$\begin{bmatrix} \frac{\partial f_1}{\partial x_j} \\ \frac{\partial f_2}{\partial x_j} \\ \vdots \\ \frac{\partial f_n}{\partial x_j} \end{bmatrix}$$
---
##### 3. `D(f::Function)` — Glues all columns into the full Jacobian matrix
- Takes your target function `f` (such as `mf`) and defines and returns a brand-new function `fd_Jacobian(x)` that evaluates the full Jacobian matrix at any point `x`.
- `(fd_of_column(f, x, j) for j in 1:length(x))` is a generator that loops `j` from `1` to `m`, producing one column vector for each input variable.
- `...` (splatting) unpacks that sequence of column vectors so they are passed as individual arguments into
- `hcat(col_1, col_2, ..., col_m)` (horizontal catenation) stacks those column vectors side-by-side from left to right into an $n \times m$ matrix.
---
#### Why is a Jacobian useful? (Intuition)
In single-variable calculus, a derivative lets you approximate a curve with a straight tangent line near a point $x$:
$$f(x + \Delta x) \approx f(x) + \frac{\mathrm{d}f}{\mathrm{d}x}(x)\,\Delta x$$
In multiple dimensions, you replace the single number $\Delta x$ with a small input nudge vector $v$, and you replace the single slope $\frac{\mathrm{d}f}{\mathrm{d}x}$ with the Jacobian matrix $J = \frac{\mathrm{d}f}{\mathrm{d}x}$:
$$f(x + v) \approx f(x) + J v$$
Imagine $x$ represents the joint angles of a robot arm or a massive matrix of neural network weights, and $f(x)$ is the $(X, Y, Z)$ position of the robot's hand. `mf(x)` is full of messy sines, cosines, and cubes, so solving $f(x + v) - f(x) = b$ directly with algebra is painful or impossible.

Because we know $f(x + v) - f(x) \approx J v$, we can swap the hard nonlinear problem for a simple system of linear equations:
$$J v = b \quad , \quad \frac{\mathrm{d} f}{\mathrm{d} x}v = b$$
- We know $J$ as the Jacobian at the current position
- We can select some $b$ vector as a small, desired change in the outputs, e.g. `[-0.1, -0.1, -0.1]`
- You **solve** for $v$ using linear algebra (in Julia, `w = J \ b`), which tells you the exact recipe of small nudges to apply to $x_1, x_2, x_3$ to steer the outputs where you want them.
#### Neural Networks & Optimization (Gradient Descent)
Consider a specific case where the function has **many inputs** (millions of neural network weights $x$) and **only 1 output** (the training error/loss $f(x)$):
- As there is only 1 ouput, the Jacobian has only 1 row (making it a row vector representing the gradient $\nabla f^T$)
- Multiplying that row vector by your weight nudge $v$ gives the predicted change in error: $\Delta \text{Loss} \approx J v$.
- If you set your nudge $v$ to point in the **opposite direction** of $J$ (i.e., $v = -\eta J^T$ for some small learning rate $\eta > 0$), then $J v = -\eta \Vert{}J\Vert{}^2$, which is guaranteed to be **negative**.
- A negative change in loss means the error went down—which is literally how gradient descent trains neural networks.

To clarify, $x$ is the neural network weights, $v$ is the updated (learning) nudge applied to them. 

> The notebook sets $v \propto -\frac{\mathrm{d}f}{\mathrm{d}x}$ (in standard ML notation, $v = -\eta \nabla f(x)$), it is calculating **how much to adjust each weight**—and then the network actually updates its weights via $x \leftarrow x + v$.

---
#### Linear Approximation & Control
The Jacobian matrix $J(x)$ acts as a local linear model of a nonlinear function $f(x)$, giving us two major shortcuts when working with small input changes (nudges) $v$.
##### 1. Forward Prediction (Approximating Output Changes)
**Exact change:** Computing `mf(x + v) - mf(x)` gives the exact change in the output vector ($\Delta f$) after nudging the inputs $x$ by $v$:
$$\text{mf}(x + v) - \text{mf}(x) = \begin{bmatrix} f_1(x + v) - f_1(x) \\ f_2(x + v) - f_2(x) \\ f_3(x + v) - f_3(x) \end{bmatrix} = \begin{bmatrix} \Delta f_1 \\ \Delta f_2 \\ \Delta f_3 \end{bmatrix}$$
From here, we can noted that (for a small nudge $v$) multiplying the Jacobian at $x$ by $v$ closely approximates that exact change without needing to re-evaluate the full nonlinear function `mf` at the new point, i.e. computationally cheaper as we don't run the function again:
$$\text{mf}(x + v) - \text{mf}(x) \approx J(x)\,v$$
##### 2. Reverse Engineering (Choosing Input Nudges)
Because $J(x)\,v \approx \Delta f$ is a simple linear matrix equation, we can work backward to find the exact input nudge $v$ required to produce a desired small change $b$ in the outputs by solving $J(x)\,v = b$ (in Julia: `v = J(x) \ b`).

> Think of $b$ not as the output value itself, but as the **change you want to make to the current output** ($b = \Delta f$). A good example is moving a robot arm from say $(10, 5)$  $0.1$cm right and $0.2$cm down, this has a desired change vector $b = \begin{bmatrix} +0.1 \\ -0.2 \end{bmatrix}$
> 
> Because $f(x + v) - f(x) \approx J(x)\,v$, you plug your desired change $b$ into the left side and solve $J(x)\,v = b$ for $v$. That tells you the exact motor nudges $v = [\Delta \theta_1, \Delta \theta_2]$ needed to move the gripper by $[+0.1, -0.2]$

**Neural network application:** When $x$ represents model weights and $f(x)$ is a single scalar loss function, $J(x)$ reduces to a single row vector (the gradient). Nudging the weights in the opposite direction ($v \propto -J(x)^T$) guarantees a negative change in loss ($\Delta f < 0$), reducing training error.

> Note, Neural Networks are special example of this where you don't pick a taget $b$. It is not directly analogous to the above example which we call "**exact target steering**" ($Jv = b$), which is specifically used when we have have multiple outputs and want a specific change vector.
> 
> In a neural network, $f(x)$ is the **loss function** (a single number measuring error), and $x$ is a vector of millions of weights. 
> 
> Because of this the Jacobian $J(x)$ is just **1 row wide and millions of columns long**. There is just one function and each learned weight in the NN is column which can be differentiated against. 
> 
> $J(x)\,v = b$ cann't be uniquely solved anymore. There is just 1 equation with millions of unknowns leading to infinitely many solutions of weight combinations. Because you only have **1 equation constraining millions of knobs**, there is no single "right" answer for $v$. Note, the shape of the Jacobian matrix ($n$ rows by $m$ columns) tells you the exact balance between **constraints** (equations you must satisfy) and **degrees of freedom** (knobs you can turn):
> - **Rows ($n$) = Constraints:** Each output function $f_i$ gives you one target equation that your nudge vector $v$ has to satisfy.
> - **Columns ($m$) = Degrees of freedom:** Each input variable $x_j$ is an independent knob you are allowed to turn.
> 
> When the matrix is wide ($m > n$), you have **more knobs than equations**, leaving leftover degrees of freedom—so infinitely many different input combinations achieve the exact same outcome. Is the matrix shape is:
> - **Square** ($n = m$), there are equal knobs and equations, one unique route.
> - **Wide** ($m > n$), More knobs than equations, Infinitely many routes. 
> - **Tall** ($n > m$), Fewer knobs than equations, Usually no exact route, not enough control, usually settle for closest possible.  $$\underbrace{J(x)}_{(1 \times m)} \;\underbrace{v}_{(m \times 1)} = \underbrace{b}_{(1 \times 1)}$$Also with NN we don't tend to desire a certain level of reduction in the loss, we just want **$\Delta \text{Loss} < 0$** (smoothly and reliably). Instead of solving for $b$, we compute a predicted change in loss from the dot product $\Delta \text{Loss} \approx J(x)\,v$.
> 
> To guarantee this dot product is negative, we set our weight update vector $v$ to point in the **exact opposite direction** of the Jacobian, scaled by a small positive learning rate $\eta$ (e.g., `0.001`): $$v = -\eta \, J(x)^T$$(Note: We transpose $J(x)$ from a $1 \times m$ row into an $m \times 1$ column so its shape matches the weight vector $x$. $J(x)$ is a flat **row** ($1 \times m$), while the weights $x$ and weight updates $v$ are upright **columns** ($m \times 1$).)
> 
> **Why the loss is guaranteed to drop:** Substituting $v = -\eta \, J(x)^T$ back into our linear approximation gives: $$\Delta \text{Loss} \approx J(x)\big(-\eta \, J(x)^T\big) = -\eta \, \Vert{}J(x)\Vert{}^2$$ Because $\eta$ is a scalar and $\eta > 0$ and the squared magnitude $\Vert{}J(x)\Vert{}^2$ is always positive (unless the gradient is already zero), $\Delta \text{Loss}$ is **guaranteed to be negative**—meaning the loss goes down on every small step.
---
#### Julia Question Applying "Reverse Engineering" Linear Approximation ($J(x)\,w \approx b$)

> Use linear algebra to find a vector `w` such that each component of `mf(x + w)` is smaller than `mf(x)` by an approximately equal amount. 

e.g. `mf(x + w) - mf(x) ≈ [-0.1,-0.1,-0.1]`

That is to say, we want the output of every component of `mf(x)` to drop by an **approximately equal, small amount**.

Because the Jacobian is a _local_ linear approximation (a flat tangent plane approximating a curved surface), it is only accurate if the step $w$ is very small. If we tried a large drop like `[-0.1, -0.1, -0.1]`, the required nudge $w$ might be too large and the nonlinear curvature of `mf` will throw off the prediction.

So we pick a much smaller, uniform drop `[-0.0001, -0.0001, -0.0001]`, written in Julia as `-0.0001 * [1; 1; 1]`

Then we set up the the Linear Approximation Equation starting from the multivariate linear approximation formula:
$$\text{mf}(x + w) - \text{mf}(x) \approx J(\text{mf})(x)\,w$$
Set the right-hand side equal to our desired target change vector $b = -0.0001 \begin{bmatrix} 1 \\ 1 \\ 1 \end{bmatrix}$:
$$J(\text{mf})(x)\,w = -0.0001 \begin{bmatrix} 1 \\ 1 \\ 1 \end{bmatrix}$$
At `x = [4, 3, 2]`, `J(mf)(x)` is a square $3 \times 3$ matrix of numbers:
$$J(\text{mf})([4, 3, 2]) \approx \begin{bmatrix} 8.0 & \cos(3) & 0 \\ 0 & 2.0 & 3.0 \\ 0 & 27.0 & 0 \end{bmatrix}$$
Because this $3 \times 3$ matrix is invertible (nonsingular), there is **one unique nudge vector $w$** that solves the system. 
##### Diagnosing the Jacobian Matrix 
> **Important note**, in the lab the example was chosen such that this was the case. However, in practice, we should stop at this point to investigate the output matrix and apply linear algebra diagnostic tool. This will tell us how to dignose the nonlinear system. 
> 
> **Invertibility / Determinant ($\det(J) \neq 0$) — "Can I steer every output independently?"**
> -  **Nonsingular ($\det(J) \neq 0$):** 
> 	  Full control. Every target change $b$ has one unique nudge $w$, and a small nudge $w$ maps cleanly to a small output change without collapsing dimensions.
> - **Singular ($\det(J) = 0$):** 
> 	  Dead zone(s), singularity. Important in robotics as $\det(J) = 0$ means there are certain directions the "hand" physically cannot move no matter how you nudge the motors, and trying to run `J\b` will crash or produce infinite motor speeds.
> 
> - **Condition Number ($\kappa(J)$) — "How stable is my nudge?"**
> 	  Even if $\det(J) \neq 0$, a matrix can be _nearly_ singular (ill-conditioned). Investigating the condition number tells you if asking for a tiny output change $b$ will force your solver `J \ b` to demand a massive, wildly unstable input jump $w$ (which immediately breaks the local linear approximation).
> 
> - **Null Space (Kernel) — "Are there hidden changes that do nothing?"**
> 	Finding vectors $v$ where $J(x)\,v = 0$ shows you combinations of input nudges that completely cancel each other out at the output—useful in robotics for moving an elbow around an obstacle without moving the hand, or in neural networks for spotting redundant weights.
> 
> - **Eigenvalues & Singular Values — "Which directions stretch or shrink the most?"**
> 	  The singular values of $J(x)$ tell you the **maximum and minimum amplification** of the system—showing which input directions have huge leverage over the outputs and which ones barely move the needle.

In Julia, the backslash operator `\` solves matrix equations of the form $A\,w = b$ (computing $A^{-1}b = w$):

```
w = -0.0001 * (J(mf)(x) \ [1; 1; 1])
```
$$J \cdot w = b \quad \Longrightarrow \quad w = \frac{b}{J} \quad \text{(written in Julia as }\texttt{J \textbackslash{} b}\text{)}$$
- `J(mf)(x) \ [1; 1; 1]` finds the input nudge needed to increase every output by `+1.0`.
- `[1; 1; 1]` by itself is just the **unit direction vector**
- `-0.0001` is the **scale factor** that flips it negative and shrinks it down to a tiny nudge

Finally, we can take the results to confirm that the step change amount held in $w$ satifies the question: 

```
mf(x + w) - mf(x)
```

Running this outputs approximately `[-0.0001, -0.0001, -0.0001]`, confirming that solving the linear Jacobian system successfully steered all three nonlinear outputs down by the exact same small amount

> To summaries, wanted a $w$ such that `J(mf)(x+w) ≈ -0.001[1,1,1]` meaning that all components of `mf(x)` decreased equally. We are changing $x$ by some value $w$. 

Note, the final solution was presented as `-0.0001 * (J(mf)(x) \ [1;1;1])` but it could have been presented with the `-0.0001` working directly on `[1;1;1]`. Both are possible due to linearity as solving a linear system is linear, $J^{-1}(c \cdot b) = c \cdot (J^{-1} b)$ for any scalar $c$.
- The presented solution was better and cleaner because it would allow us to compute the unit direction `u = J(mf)(x) \ [1; 1; 1]` once and test different step sizes (`-0.1 * u`, `-0.0001 * u`) without re-solving the matrix system.

---





---
#### What is a Jacobian Matrix? 
Strictly speaking, the **Jacobian matrix $J(x)$ is the best linear transformation** that approximates how small input nudges around $x$ map to output changes ($\Delta f \approx J(x)\,w$).
- When you have **1 output** (like a mountain's height $z = f(x, y)$), that linear approximation is literally a **flat tangent plane** resting on a curved surface.
- When you have **multiple outputs** (like `mf(x)` mapping 3 inputs to 3 outputs), a single 3D tangent plane isn't quite big enough to draw—instead, $J(x)$ acts like a **local stretchy grid** (linear map). If you zoom way into the point $x$, any curved, warping distortion caused by `mf` looks like simple uniform stretching, rotating, or shearing.

When you plug a specific input point $x$ into the Jacobian function `J(mf)(x)`, you get out a **concrete matrix of plain numbers** representing all the local rates of change (slopes) of your function at that exact location $x$.

Example where $x$ (`J(mf)([4, 3, 2])`:
$$J(\text{mf})([4, 3, 2]) = \begin{bmatrix} 2(4) & \cos(3) & 0 \\ 0 & 2 & 3 \\ 0 & 3(3)^2 & 0 \end{bmatrix} \approx \begin{bmatrix} 8.0 & -0.99 & 0.0 \\ 0.0 & 2.0 & 3.0 \\ 0.0 & 27.0 & 0.0 \end{bmatrix}$$
Each number in that output matrix is a **local multiplier** at the point $[4, 3, 2]$: 
- **Row 1, Column 1 (`8.0`):** Right here, nudging $x_1$ changes output $f_1$ at a rate of **$8\times$** the nudge.
- **Row 3, Column 2 (`27.0`):** Right here, nudging $x_2$ changes output $f_3$ at a rate of **$27\times$** the nudge.
- **Any `0.0` entry:** Nudging that column's input has **zero** immediate effect on that row's output.
- 
By itself, `J(mf)(x)` doesn't tell you how much the outputs changed yet—it gives you the **frozen sensitivity snapshot** at $x$ so you can then multiply it by a nudge vector $v$ (`J(mf)(x) * v`) to predict the output change $\Delta f$, or solve `J(mf)(x) \ b` to find the nudge you need.

**`v` itself** is already how much $x$ changes ($\Delta x$). **`J(mf)(x) * v`** tells you **how much the outputs `mf(x)` change** ($\Delta f$) as a result of nudging $x$ by `v`
- **Input change ($\Delta x$):** This is **$v$** (you pick it, or solve for it). It is how much each input knob $x_1, x_2, x_3$ moves.
- **Output change ($\Delta f$):** This is **`J(mf)(x) * v`** (approximately equal to `mf(x + v) - mf(x)`). It tells you how much each output $f_1, f_2, f_3$ changes when you apply that input nudge $v$.

Think of `J(mf)(x)` as an exchange-rate machine: you feed an **input nudge `v`** ($\Delta x$) into the right side, and it spits out the **predicted output change** ($\Delta f$) on the left.

To clarify, this means without actually having to re-run the model with the proposed changes. This could be extremely costly depending on the situations. $J(\text{mf})(x)$ gives us a matix of numbers to store in memory which never touch the the original nonlinear formulas (`sin`, cubes, multiplications, etc.)

To test 100 different small nudges $v$ around $x$, you don't have to re-run `mf(x + v)` 100 times—you just do fast, simple matrix-vector multiplications (`J * v`) to instantly estimate how all the outputs would react if you _did_ make those changes.

---
## Week 6 AutoDiff
- [x] [A Quick Introduction to AD for Scientists](https://mitmath.github.io/18S096SciML/lecture7/ad)
- [ ]  [What is Automatic Differentiation](https://www.youtube.com/watch?v=wG_nF1awSSY)
- [ ] [Intro to Computational Thinking; Section 1.3 Automatic Differentiation](https://computationalthinking.mit.edu/Fall22/images_abstractions/transformations_and_autodiff/)
- [x] [Automatic Diff in 10 Mins with Julia](https://www.youtube.com/watch?v=vAp6nUMrKYg)
	- [x] [Companion Notebook](https://github.com/mitmath/18337/blob/master/lecture1/AutoDiff.ipynb)
---
1. [[#Automatic Diff in 10 mins with Julia (Babylonian)]]
	- [[#Notes and Clarification]]


### Automatic Diff in 10 mins with Julia (Babylonian)
> [Video](https://www.youtube.com/watch?v=vAp6nUMrKYg) + [Companion Notebook](https://github.com/mitmath/18337/blob/master/lecture1/AutoDiff.ipynb)

1. [[#Video and Implementation Notes]]
2. [[#Notes and Clarification]]
	- [[#Passing to `D`]]
	- [[#Handling Plain Constants]]
	- [[#Works for Any Functions]]
	- [[#Finite List of Elementary Operations]]
	- [[#Golden Rule, First-Term, Second Term]]
	- [[#Automatic Differentiation (AD)]]
	- [[#Reverse-Mode AD (known as _Backpropagation_ in AI)]]
	- [[#Differentiation Types Refresher]]
##### Video and Implementation Notes
Repeat $t \leftarrow (t + x/t)/2$ until $t$ converges to $\sqrt{x}$. Each iteration has one add and two divides.

```
function Babylonian(x; N = 10) 
	t = (1+x)/2 
	for i = 2:N; t=(t + x/t)/2 end 
	t 
end
```

We can manipulate this function in-place to turn into a derivative computing machine. Do start we compile a structure to work with something called a Dual number. I haven't put together a compressive definition of what this is but it is coded as a tuple of two numbers. Conceptually for us it will hold a function-derivative pair.

```
struct D <: Number # D is a function-derivative pair
	f::Tuple{Float64,Float64} end
```

The step is two provide an efficient way for the machine to understand how to do calculus, specifically, the Sum and Quotient rule. 
- **Sum Rule:** $(x + y)' = x' + y'$
- **Quotient Rule:** $\left(\frac{x}{y}\right)' = \frac{yx' - xy'}{y^2}$

```
### Sum Rule: 
(x+y)' = x' + y'

### Quotient Rule:
(x/y)' = (yx'-xy') / y^2
```

However, we are not going to directly instantiate independent functions to do this. Instead, we are going to "overload" the existing "functions" of addition ($+$) and division ($/$).

Below we are important the pre-existing Julia functions and we are manipulating them to work with our D-struct but also integrate derivative rules. 
- ($+$) encodes the product rule. `.+` meaning element-wise addition. This is important because we are going to be adding two `D` tuples resulting in 
$$\big(x_{\text{val}}, \; x_{\text{deriv}}\big) \;\mathbf{.+} \; \big(y_{\text{val}}, \; y_{\text{deriv}}\big) \;=\; \big(x_{\text{val}} + y_{\text{val}}, \;\; x_{\text{deriv}} + y_{\text{deriv}}\big)$$
- ($/$) encodes the quotient rule. This is much more complicated because the first element of the tuple just uses standard division across the two elements, where as, the derivative element holds the Q rule.
- `convert` defines _how_ to turn a plain number into a `D`. For example, `convert(D, 2)` produces `D((2.0, 0.0))`. 
- `promote_rule` defines _which type wins_ when two different number types meet in an operation. It tells Julia: _"Whenever a `D` and any other `Number` meet in an expression (like `1 + D((49, 1))`), promote both of them to type `D`."_ It doesn't perform the conversion, just declares the common target type (`D`). 

```
import Base: +, /, convert, promote_rule
+(x::D, y::D) = D(x.f .+ y.f)
/(x::D, y::D) = D((x.f[1]/y.f[1], (y.f[1]*x.f[2] - x.f[1]*y.f[2])/y.f[1]^2))
convert(::Type{D}, x::Real) = D((x,zero(x)))
promote_rule(::Type{D}, ::Type{<:Number}) = D
```
- **Sum rule (`+`):** $(a, a') + (b, b') = \big(a + b, \; a' + b'\big)$
- **Quotient rule (`/`):** $(a, a') / (b, b') = \left(\frac{a}{b}, \; \frac{b \cdot a' - a \cdot b'}{b^2}\right)$

If we were to run this with the Babylonian function this is what would happen: 

```
x=49; Babylonian(D(x,1)), (√x,.5/√x)

(D((7.0, 0.07142857142857142)), (7.0, 0.07142857142857142))
```

The lefthand side of the tuple would execute the function, 7 as the square root of 49 would be outputted. The righthand side produces the **derivative (rate of change) of that function** evaluated at $x = 49$ — $\frac{\mathrm{d}}{\mathrm{d}x}\sqrt{x}\big\vert{}_{x=49} = \frac{1}{2\sqrt{49}} = \frac{1}{14}$. It tells us if we add 1 unit to $x=49$ what the expected change in the square root would be. 
- The derivative of that square root function with respect to $x$, evaluated at $x = 49$:
$$\Delta y \approx f'(x) \cdot \Delta x$$
If you increment $x$ by $\Delta x = +1$ (going from $49$ to $50$), the **tangent-line (linear) prediction** is that $\sqrt{x}$ will increase by approximately the second term:
$$\Delta y \approx \frac{1}{14} \cdot (+1) \approx +0.0714286 \implies \sqrt{50} \approx 7.0714286$$
Here we have produces a way (Forward-mode Automatic Differentiation, `D`) to compute a derivative. We did write any independent derivative formulas, pick a $\Delta x$ (finite difference, `(f(x + Δx) - f(x)) / Δx`), or even change the function (`Babylonian`) that we were working with. 

By redefining `+` and `/` on a dual number `D((x, 1))`, the program computes **both** the answer ($f(x)$) and its exact machine-precision slope ($f'(x)$) in a single pass.

---
#### Notes and Clarification:
##### Passing to `D`
The example we used was `D(49,1)`. The desire is for the tuple to hold `(function output/derivative)` but to start $49$ is just the input and 1 denotes a single unit of change, it is not the derivative yet, just the instantiation of the dual number.  

---
##### Handling Plain Constants:
Any plain constant ($1$, $2$, etc) automatically turns into `(2, 0)` because the derivative of any constant with respect to $x$ ($\frac{\mathrm{d}(2)}{\mathrm{d}x}$) is always **`0`**. This change is facilitated through the overloads to `convert` and `promote_rule`. This is particularly important for `Babylonian` where `t = (1 + x) / 2`. When `x` is a dual number `D((49, 1))`, Julia encounters `1 + D((49, 1))` and then divides that result by `2`. However, exists no way of Julia knowing how to do this without our extra instructions. `convert` takes `convert(D, 2)` produces `D((2.0, 0.0))` allowing the overloading functions to continue working pairwise. 

---
##### Works for Any Functions
What we did here isn't unique to the Babylonian function, this was just a subtract function to demonstrate, we can extend it to any function, thats part of the beauty of Automatic Diff, we don't need to unpack the function itself. However, to work for other function, the calculus rules need to linked in also, although `D` itself is a universal function that can be freely carried over

If you pass `D((49, 1))` into `julia_func(x) = x^3 + sin(x)` you would need to integrate:

```
import Base: -, *, ^, sin, cos, exp, log
*(x::D, y::D) = D((x.f[1]*y.f[1], x.f[1]*y.f[2] + y.f[1]*x.f[2])) # Product rule
sin(x::D) = D((sin(x.f[1]), cos(x.f[1]) * x.f[2]))  # Chain rule
exp(x::D) = D((exp(x.f[1]), exp(x.f[1]) * x.f[2]))  # Chain rule
```
---
##### Finite List of Elementary Operations
In the Babylonian example we used the sum and quotient rule to produce the result. This specifically do the structure of the Babylonian code. Not all function are differentiated, each are computed based on their own code. 

However, it needs to be understood that no matter how complicated a function is in code, it is just made up of a the same finite list of elementary operations (`+`, `-`, `*`, `/`, `^`, `sin`, `cos`, `exp`, `log`, `sqrt`, etc.). Therefore, we do not build out ad-hoc implementations of deriviates, we just define calculus rules onc for that fixed set of ~30–50 basic building blocks. This is actually what libraries like `ForwardDiff.jl` do for us. 

---
##### Golden Rule, First-Term, Second Term
Every single elementary operation $g$ defined on a dual number $(u, u')$ follows the exact same two-part template:
$$\text{Dual version of } g(u) \;=\; \Big(\underbrace{g(u)}_{\text{normal math}}, \;\; \underbrace{g'(u) \cdot u'}_{\text{calculus (chain rule)}}\Big)$$
---
##### Automatic Differentiation (AD)
A family of techniques that computes the exact derivative of a computer program automatically, without you deriving formulas by hand and without using tiny step-size approximations.

Breaks the program into elementary operations ($+$, $-$, $*$, $/$, $\sin$, $\exp$) and systematically applies the **Chain Rule** at every step as the code runs.

The word **automatic** refers to the fact that **you only write the code for the function $f(x)$ itself—never the code for its derivative $f'(x)$**.

Once you have taught the language's basic building blocks ($+$, `/`, `sin`, etc.) how to carry derivatives alongside values (via dual numbers, as you just built), the computer _automatically_ weaves the Chain Rule through whatever algorithm you throw at it

The type we just build is Forward-Mode AD. It pushes derivatives _forward_ alongside the values from inputs to outputs. Best when you have **few inputs and many outputs** (e.g., differentiating 1 input variable across a big simulation).

---
##### Reverse-Mode AD (known as _Backpropagation_ in AI)
Runs the program forward to record all intermediate operations on a "tape" (computational graph), then walks _backward_ from the output to the inputs to compute all gradients in one pass. Best when you have **millions of inputs and 1 output** (e.g., training a neural network with millions of weights against a single loss function). (not really for this course)

---
##### Differentiation Types Refresher
**By hand / `Symbolics.jl`:** You have to write out a clean algebraic formula and rearrange symbols—which breaks down or becomes horribly slow when your function is a giant computer program with `for` loops or `if` statements.

**Finite differences (`(f(x + Δx) - f(x)) / Δx`):** You have to run the program twice and guess a tiny $\Delta x$, which introduces step-size approximation error and floating-point rounding noise.

**Forward-mode Automatic Differentiation (`D`):** You don't write any derivative formulas for $\sqrt{x}$, you don't pick any $\Delta x$, and you don't change the `Babylonian` code at all. By redefining `+` and `/` on a dual number `D((x, 1))`, the program computes **both** the answer ($f(x)$) and its exact machine-precision slope ($f'(x)$) in a single pass.

---
## Week 7 Content
After these, the notebooks set are for for the rest of the course (weeks 7, 8, 9, 10):
- Lecture companion with some small questions practicing vector calculus and Lagrangians (`Lagrangians_vectorcalc.jl`)
- Doing vector calculus on a real life dataset. It does gradient descent practically (`Dataset_resgression.jl)`
- Finally, another Comp Thinking section on Optimisation:
	- [2.9 Optimisation](https://computationalthinking.mit.edu/Fall24/data_science/optimization/)

---
# Cheatsheet



# 3B1B
"Let's take a look at the formal definition of the derivative. As a reminder, when you have some function $f(x)$, to think about the derivative at a particular input, maybe $x=2$ , you start by imagining nudging that input by some tiny $dx$ , and looking at the resulting change to the output, $df$"

"The ratio df/dx, which can nicely be thought of as the rise-over-run slope between the starting point on the graph and the nudged point, is almost what the derivative is. The actual derivative is whatever this ratio approaches as dx approaches 0."
$$\frac{df}{dx}(x) = \lim_{h \to 0} \frac{f(x + h) - f(x)}{h}$$
"righthand side is the formal definition of a derivative"

"nothing about this righthand side references the paradoxical idea of an "infinitely small" change. The point of limits is to avoid that."

"This value $h$ is the exact same thing as the "$dx$"

"the reason people introduce a new variable name into this formal definition, rather than just using $dx$ , is to be clear that these changes to the input are ordinary numbers that have nothing to do with infinitesimals."

Infinitesimals are quantities formally defined in the hyperreal number system to solve calculus type problems. Defining the operations and properties of these infinitely small, but non-zero quantities, essentially treating them like entities, can be used to define the dual number system and evaluate the derivatives of functions programmatically.

Start by taking a close look at the exponent term $2^{t+dt}$ in the numerator. A core property of exponentials is that you can break this up as $2^t * 2^{dt}$. That really is the most important property of exponents; if you add two values in the exponent, you can break up the output as a product of some kind. This is what lets you relate additive ideas, like tiny steps in time, to multiplicative ideas, like rates and ratios.

##### "What's so special about Euler's number $e$?"
3Blue1Brown’s video _"What's so special about Euler's number $e$?"_ (from the _Essence of Calculus_ series) reframes $e$ not as a random constant from compound interest, but as **the natural base that makes calculus clean**.

##### 1. The Core Property of Exponential Functions
Consider functions of the form $f(t) = b^t$ (such as $2^t$, $3^t$, or $10^t$), which model processes where the **rate of change is proportional to the current amount** (e.g., population growth, radioactive decay, or continuously compounding interest).

Using the limit definition of a derivative, $\frac{\mathrm{d}}{\mathrm{d}t}(b^t)$ simplifies to:
$$\frac{\mathrm{d}}{\mathrm{d}t}(b^t) = b^t \cdot \left(\lim_{\mathrm{d}t \to 0} \frac{b^{\mathrm{d}t} - 1}{\mathrm{d}t}\right)$$
That bracketed limit is just a constant multiplier that depends solely on the base $b$:
- For $b = 2$, the derivative is roughly $0.6931 \cdot 2^t$.
- For $b = 8$, the derivative is roughly $2.0794 \cdot 8^t$.
---
##### 2. Defining $e$ Through Calculus (Not Compound Interest)
$e$ ($\approx 2.71828$) is defined as the unique base where that proportionality constant equals $1$.

Because the constant is $1$, $f(t) = e^t$ is the **only non-zero function that is its own derivative**:
$$\frac{\mathrm{d}}{\mathrm{d}t}(e^t) = e^t$$
Geometrically, at any point $(t, e^t)$ on the graph, the **height of the curve**, the **slope of the tangent line**, and the **area under the curve** from $-\infty$ to $t$ are all identical ($e^t$).

---
##### 3. Why Every Other Exponential Uses $e$
When you see expressions like $e^{ct}$ (for instance, $e^{0.05t}$ in continuous interest or $e^{-kt}$ in cooling), the exponent multiplier $c$ comes directly from the **Chain Rule**:

$$\frac{\mathrm{d}}{\mathrm{d}t}\left(e^{ct}\right) = c \cdot e^{ct}$$
Even when a function is written with a different base—like $2^t$—calculus rewrites it in base $e$ using the natural logarithm ($2^t = e^{\ln(2)t}$) so the Chain Rule immediately reveals where that mysterious $0.6931$ came from: it is $\ln(2)$.

---
### 4. Connection to Compound Interest (Why the Textbook Formula Works)
- Standard textbooks often define $e$ via $\lim_{n \to \infty} \left(1 + \frac{1}{n}\right)^n$.
- Grant Sanderson shows this is just a side effect of the calculus property: continuous compounding at a $100\%$ growth rate means your money grows at a rate equal to its current value ($\frac{\mathrm{d}M}{\mathrm{d}t} = 1 \cdot M$), whose solution is $M(t) = e^t$—meaning after $t = 1$ year, your money has multiplied by $e^1 = e$.
---