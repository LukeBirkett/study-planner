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
- [ ] [Limits and the definition of derivatives](https://www.3blue1brown.com/?topic=calculus&lesson=limits)
- [x] [Taylor series](https://www.3blue1brown.com/?topic=calculus&lesson=taylor-series)

---
# Lecture
- first; intro to optimisation; "training"; define opt problems
- second; how to do it; gradient descent (next week)

Optimisation theory is about extremising quantities subject to constraints:
- Maximise profits over a portfolio of investments (money, risk constraints)
- Minimise delivery times subject to locations (amazon)
- Minimise classification error by changing network weights (unconstrained)

Every optimisation problem has something called an objective function or a loss function or a cost function. This is the thing we want to **minimise**. 
- Therefore the output is a scale (single number), i.e. minimise money spent
- $f(X) = c^T x$
- $c^T = [3.99, 1.49, 4.99]$

In maths we would right this like: 
$$\min_{\underline{x} \in \mathbb{R}^3} f(\underline{x})$$
This says we want to the minimum value of $f$ from the set $\mathbb{R}^3$. However, this gives us an output scalar, not the vector that produces the result. To differentiate on this task we state: 
$$\underline{x}^* = \arg\min_{\underline{x} \in \mathbb{R}^3} f(\underline{x})$$
The vector is the argument hence it gives that gives the minimum, e.g. $x^* = [2,1,3]$. 

Whats the input vector that produce the min for this problem?
$$f(\underline{x}) = \underline{c}^T \underline{x}$$
$$c^T = [3.99, 1.49, 4.99]$$ $$k^* = \min_{\underline{x} \in \mathbb{R}^3} f(\underline{x})?$$
Well it's $[-\infty, -\infty, -\infty]$. This because we didn't specify any constraints, it is an unbounded problem. There is no minimum, we can't always go lower and lower. 

Optimisations is fundamentally a constrained problem. If we have an unconstrained problem, we need to constrain it in some way to make it possible. 

There are two types of constraints:
- Inequality Constraints
- Equality Constrains

Adding an inequality constraint; min of 2000 calories per day
- $f(\underline{x}) = \underline{c}^T \underline{x}$$
- $c^T = [3.99, 1.49, 4.99]$$
- $\underline{x} = [\text{🍔}, \text{🥑}, \text{🧀}]$
- kcal $\ge 2000$ 
- $\text{🍔} = 450$ 
- $\text{🥑} = 300$ 
- $\text{🧀} = 700$ 
$$\tilde{g}_1(\underline{x}) = [450, 300, 700] \begin{bmatrix} x_1 \\ x_2 \\ x_3 \end{bmatrix} \ge 2000$$
> Note, $\tilde{g}_1$ is always used for inequality constraints. Also, $f$ for objective. 

$\tilde{g}_1$ is presenting a greater or equal to $2000$ constraint, where $x_n$ are the variables to be worked out. 

However, generally when you want to express an optimisation problem in a form that computers (Python/Julia) like, all the inequality constraints should be less than or equal to zero. 

Therefore, we rearrange the existing inequality constraint. The trick here is to do $2000$ minus the old constraint: 
$$g_1(\underline{x}) = 2000 - \tilde{g}_1(\underline{x})$$
$$\tilde{g}_1(\underline{x}) = 2000 - [450, 300, 700] \begin{bmatrix} x_1 \\ x_2 \\ x_3 \end{bmatrix}$$
This works because the old function had to be above $2000$ meaning taken away from $2000$ its has to be equal or below $0$. 

This represent is called the standard form. 

It is really easy to add more constraints, we just need to concatenate the constrains into a single matrix representation
$$\begin{aligned} \underline{g}(\underline{x}) &= \begin{bmatrix} g_1(\underline{x}) \\ g_2(\underline{x}) \end{bmatrix} \\ &= \begin{bmatrix} 2000 \\ 100 \end{bmatrix} - \begin{bmatrix} 450 & 300 & 700 \\ 9 & 0 & 4 \end{bmatrix} \begin{bmatrix} x_1 \\ x_2 \\ x_3 \end{bmatrix} \\ &\le 0 \end{aligned}$$
This is a matrix multiplication. We want this matrix valued function to less than zero point wise for every element. 

This formation is called an affine constraint, not a linear. This is due to the constraints behaving as a constant term biasing the computation. 

---
**General form of optimisation**:
Pretty much any optimisation can be framed in this way.  $$\min_{\underline{x} \in \mathbb{R}^n} f(\underline{x})$$subject to 
- $g(\underline{x}) \le 0$ (inequality constraints) 
- $h(\underline{x}) = 0$ (equality constraints)
- Where $g$ and $h$ are vector-valued functions
---
**General form of linear optimisation problem (Linear Program):**
Let's say $f$ is a linear function. So it's the dot product of a set of weights which we're going to call C.
- $c$ is the vector of fixed numbers, i.e. fruit costs. 
- $x$ are the optimisation variables that we want to find the answer to.
$$\min_{\underline{x} \in \mathbb{R}^n} f(\underline{x}) = \underline{c}^T \underline{x}$$
Subject to:
- $A\underline{x} \le \underline{b}$
- There is no equality constraint here here. But it can also be written in standard inequality form as $g(\underline{x}) = A\underline{x} - \underline{b} \le 0$.)
- Equality constraints don't need their own separate category because any single equality constraint can be rewritten as **two opposing inequality constraints**
- Since both can be absorbed directly into the $A\underline{x} \le \underline{b}$ matrix system, the inequality form is completely general. $$h(\underline{x}) = 0 \iff \begin{cases} h(\underline{x}) \le 0 \\ -h(\underline{x}) \le 0 \end{cases}$$
The goal here is to present any constraints in the standard form in matrix representation
$$\underline{c}^T = [3.99, 1.49, 4.99]$$
$$A\underline{x} = \begin{bmatrix} 
-450 & -300 & -700 \\ 
-9 & 0 & -4 \\ 
1 & 0 & 0 \\ 
-1 & 0 & 0 \\ 
-1 & 0 & 0 \\ 
0 & -1 & 0 \\ 
0 & 0 & -1 
\end{bmatrix} \begin{bmatrix} x_1 \\ x_2 \\ x_3 \end{bmatrix} \quad b = \begin{bmatrix} -2000 \\ -100 \\ 1 \\ -1 \\ 0 \\ 0 \\ 0 \end{bmatrix} \quad \begin{pmatrix} 
\text{- calories less than -2000} \\ 
\text{- protein } < -100 \\ 
\text{more than one burger} \\ 
\text{less than one burger} \\ 
\text{positivity constraint} \\ 
\text{positivity constraint} \\ 
\text{positivity constraint} 
\end{pmatrix}$$
The complexity of this matrix demonstrates that a key part of optimisation is massaging constraints into the correct form. 

---
**Infeasibility:**
$$\min_{\underline{x}} f(\underline{x})$$
subject to $$\begin{bmatrix} 1 & 2 \\ 3 & 5 \end{bmatrix} \underline{x} = \underline{0}$$
What can we say about the kernel of this matrix?
- The rank is 2 because the columns are linearly independent. The problem is invertible.
- Together they are going to form a basis of R^2
- The image we things we can to is spanned by these columns which is all of R^2
- he image of A is everything R2
- Rank nullity theorem says that the dimension of the image of A, which is the rank of A, is two plus the dimension of the kernel.
- The nullity of 0. 
- Therefore the Kernel is 0, i.e. 2+0=2.
- $Ker(A) = {\underline{0}}$
- There is no kernel except the trivial one that x equals zero.

This means the only solution to this optimisation problem is $\underline{x}$ = $[0,0]$. 

The "feasible set" is the set of options we are allowed from our constraints. This is case there is only 1 option, the 0 zero. 

It is possible to constrain a problem where the feasible set has nothing in it, i.e. x < 2 and x > 3. The problem is infeasible. 

The feasible options are in the kernel of $A$. 

---
### Quadratic (Least-Square) Program
$$\underline{x}^T Q \underline{x} = \begin{bmatrix} x_1 & x_2 \end{bmatrix} \begin{bmatrix} 1 & 3 \\ 2 & 5 \end{bmatrix} \begin{bmatrix} x_1 \\ x_2 \end{bmatrix}$$
This comes out as a scalar
$$\underbrace{\begin{bmatrix} x_1 & x_2 \end{bmatrix}}_{1 \times 2} \underbrace{\begin{bmatrix} 1 & 3 \\ 2 & 5 \end{bmatrix}}_{2 \times 2} \underbrace{\begin{bmatrix} x_1 \\ x_2 \end{bmatrix}}_{2 \times 1}$$
$$(1 \times 2) \cdot (2 \times 2) \cdot (2 \times 1) \longrightarrow 1 \times 1$$
A $1 \times 1$ matrix is just a single expression (a scalar), not a vector or a grid.

---
This type of expression is called the quadratic form
$$\underline{x}^T Q \underline{x} = \sum_{i=1, j=1}^{n} Q_{ij} x_i x_j$$
The formula $\sum_{i=1, j=1}^{n} Q_{ij} x_i x_j$ is just a compact way of saying: _"Pair up every $x_i$ with every $x_j$, multiply them by the matrix entry $Q_{ij}$ at row $i$, column $j$, and add them all together."_

---
This actually breaks down into a polynomial: 
$= \begin{bmatrix} x_1 & x_2 \end{bmatrix} \begin{bmatrix} x_1 + 3x_2 \\ 2x_1 + 5x_2 \end{bmatrix}$
$= x_1^2 + 5x_2^2 + 5x_1 x_2$

**Stage 1: Matrix $\times$ Column Vector ($Q\underline{x}$)**
Multiplying the $2 \times 2$ matrix of constants by the $2 \times 1$ vector of variables produces a new vector where every entry is a **degree-1 (linear)** expression:
$$\begin{bmatrix} 1 & 3 \\ 2 & 5 \end{bmatrix} \begin{bmatrix} x_1 \\ x_2 \end{bmatrix} = \begin{bmatrix} 1x_1 + 3x_2 \\ 2x_1 + 5x_2 \end{bmatrix}$$
**Stage 2: Row Vector $\times$ New Column Vector ($\underline{x}^T (Q\underline{x})$)** Next, you take the dot product of $\begin{bmatrix} x_1 & x_2 \end{bmatrix}$ with that result. This multiplies every degree-1 term by another $x$, bumping every term up to **degree 2**:
$$\begin{bmatrix} x_1 & x_2 \end{bmatrix} \begin{bmatrix} x_1 + 3x_2 \\ 2x_1 + 5x_2 \end{bmatrix} = x_1(x_1 + 3x_2) + x_2(2x_1 + 5x_2)$$
**Stage 3: Expand and Combine Like Terms** Distributing the variables gives you standard polynomial terms:
$$= x_1^2 + 3x_1x_2 + 2x_2x_1 + 5x_2^2$$
Since $x_1x_2$ and $x_2x_1$ are the same, you combine the off-diagonal terms ($3 + 2 = 5$):
$$= x_1^2 + 5x_1x_2 + 5x_2^2$$
Because every term $Q_{ij}$ is a product of two variables ($x_i x_j$), every single term in the resulting polynomial has a total degree of 2—which is why it is called a **quadratic** form.

> Before you choose specific numbers for $x_1$ and $x_2$, the expression $f(\underline{x}) = \underline{x}^T Q \underline{x}$ **is** literally a multivariable polynomial function

---
#### Quadratic Program
This is the general form. You're minimising a cost function which is a quadratic form ($\underline{x}^T Q \underline{x}$) plus a linear term  ($\underline{c}^T \underline{x}$) (optionally), subject to linear constraints.
- Quadratic objective.
- Linear Constraints
$$\min_{\underline{x}} f(\underline{x}) = \underline{x}^T Q \underline{x} + \underline{c}^T \underline{x}$$ subject to $$A\underline{x} \le \underline{b}$$
Only linear constraints preserve convexity which makes solving quick and easier. 

A example of a quadratic program is fitting a polynomial to data. We can easily represent a polynomial as a matmul/dot product where $w_n$ are the coefficients of the polynomial. $$f(\underline{x}, \underline{w}) = \begin{bmatrix} 1 & x & x^2 & x^3 \end{bmatrix} \begin{bmatrix} w_0 \\ w_1 \\ w_2 \\ w_3 \end{bmatrix}$$
Similarly, we can think of data as a matrix where each row is a data instance. In this matrix we have pre-polynomialed the inputs. We have also inputted values to the 3rd degree, though our example will be 2d so we don't need all this, its just good form. 
$$A = \begin{bmatrix} 1 & x_1 & x_1^2 & x_1^3 \\ 1 & x_2 & x_2^2 & x_2^3 \\ 1 & x_3 & x_3^2 & x_3^3 \\ \vdots & \vdots & \vdots & \vdots \end{bmatrix} \qquad \underline{y} = \begin{bmatrix} y_1 \\ y_2 \\ y_3 \\ \vdots \end{bmatrix}$$
Prediction for each line, and therefore data points:
$$\hat{\underline{y}} = A\underline{w}$$

Least squares regression is minimising the $L_2$ norm between the data and the row-wise predictions. Also known as minimising the residuals ($v$): 
$$ \min_{\underline{w} \in \mathbb{R}^3} \|\underline{y} - A\underline{w}\|_2^2$$
$$\|\underline{v}\|_2^2 = \underline{v}^T \underline{v} = v_1^2 + v_2^2 + \dots$$
>Reminder: the L2 norm is the square root of the sum of things squared.

If you expand out the $L_2$ norm you get:
$$\|\underline{y} - \hat{\underline{y}}\|_2^2 = (\underline{y} - \hat{\underline{y}})^T (\underline{y} - \hat{\underline{y}})$$
This is because the L2 norm squared is the same as doing the dot product with itself, e.g. the "thing" transpose itself. 

If we expand this out and input $A\underline{w}$ where appropriate we get: $$= \underline{y}^T \underline{y} - 2\underline{y}^T A\underline{w} + \underline{w}^T A^T A\underline{w}$$
This is a new expression for the objective function that we're trying to minimise, recalling that we started with the $L_2$ norm squared. 

This is now a quadratic problem. It's got a quadratic form ($\underline{w}^T A^T A\underline{w}$) and a linear term ($2\underline{y}^T A\underline{w}$) 

> Recall that $y$ and $A$ are forms of known data, $w$ are the "learned" coefficients that we change to optimise the objective. 

Fitting a polynomial to data is an unconstrained quadratic program:

Minimise $\underline{w}^T Q \underline{w} + \underline{c}\underline{w}$ 
	where $Q = A^T A, c = 2\underline{y}^T A$

> When you multiply $\underline{y}^T A$, you are multiplying **known numbers by known numbers** (features by targets). That collapses all of your raw training data down into a single fixed row vector of constants (e.g., $\begin{bmatrix} -14.2 & -38.5 & -112.0 & -340.1 \end{bmatrix}$). Recalling however that in $A$, each column corresponds to one basis feature ($\underline{1}, \underline{x}, \underline{x}^2, \underline{x}^3$).
> 
> It tells the optimizer how strongly each polynomial term ($1, x, x^2, x^3$) correlates with the observed data $\underline{y}$, pulling the weights $\underline{w}$ in the direction that best matches the measurements while the quadratic term $\underline{w}^T A^T A \underline{w}$ prevents the weights from overshooting.

In summary, we've expressed the outputs of our model on a graph and we want to fit a line. A line matches any $x$ value to a $y$ value. We are expressing the outputs of our model as a matrix multiplication ($\hat{y} = Aw$) using a clever, polynomial form of matrix. Then we are trying minimise the sum of the squared deviations between our line, our model, and the actual data.

Finally, by doing some nice linear algebra trickery, we're expressing that as something transpose times itself, which we can actually multiply out. This is what starts as the $L^2$ norm and turns into $\underline{w}^T Q \underline{w} + \underline{c}\underline{w}$ which quadratic problem which has a linear and quadratic term. 

This is a problem that can be solves using a quadratic program package in Python.

A key part of this work through is to highlight that with some manipulation and tricks a problem can be reformed into something that is expressed as linear or quadratic programs which then can be easily solved. Thats the key trick to being good at optimisation. 

--- 
### When can we skip to NN optimisation 
Linear and quadratic programs $\subset$ convex problems
Convex programs are superior to neural networks
 - Faster
 - Accuracy and optimality
 - Easy to code
---
### Zoology of Optimisation
This is the general form of all constrained optimisation programs: $$\min_{\underline{x} \in \mathbb{R}^n} f(\underline{x})$$ subject to $$g(\underline{x}) \le 0, \qquad h(\underline{x}) = 0$$
It has specific constraints on $f$, $g$ and $h$. The more structure you put the better algorithms you can use.

But more generally, the challenge of optimisation is finding a nice room for your objectives and constraints and all of that as an art. Some of it is relaxing your problem, saying, oh, let's solve a slightly different problem.

---
### How do optimisers actually solve? 
We've talked about expressing an optimisation problem. We've said that kV can solve it for you, but what's going on under the hood? This is a multiple week learning process but to start: 

First thing we're going to do is think about **unconstrained optimisation** because that's easier, e.g. forget about $g$ and $h$. 

> Quick look forward: To do constrained optimisation, we're going to do the sneaky trick where we turn the constrained problem into a different unconstrained problem. And then if we know how to do. Unconstrained everything's good. And that's called Lagrangian.

$f(x) = x^2$
derivative at the min? $f'(x) = 0$, meaning the rate of change per unit of $x$ is $0$. 

is zero-derivative a necessary condition? yes

is zero-derivative a sufficient condition? no, there could be a flat bit of a wave, that is not the min, e.g. the top of a sine wave. 

---
### Necessary to have a zero derivative at min
Remember we can draw a tangent at any function which is the slope it kisses at the point we're interested in.

By the definition of a derivative, if we take a step $\Delta x$ in a direction, the change to our function is going to be the derivative times the step, which is what I've got here.
$$f(x + \Delta x) \approx f(x) + f'(x)\Delta x$$
If the slope is positive $f'(x) > 0$ then we take a step $\Delta x$ in the negative direction $<0$. And visa verse for $f'(x) < 0$. Until we reach a flat slope. 

However, it is not sufficient to stop at a flat because this could be a maximum. How do we know were not at a maximum
- $f'(x)$ is the slope at $x$ 
- The geometric interpretation of the the second derivative ($f''(x)$) is the rate of change, of the rate of change, of the function, which is curvature.
- Second derivative is the rate of change of the slope.
- Therefore, even at a flat where the first derivative is $0$ we will have some information on the curve itself. 
-  If the curvature is negative you're at a global you're at a local maximum.
- If the curvature is positive it's a bowl. You're at a local minimum.

This is called the second derivative test. It's not sufficient to have zero derivative at an extremum.

You could also have stationary points which are neither minimum or maximum, they are just kinks in the middle. They are local minimum, not global. 

---
### Vector Calculus
The calculus we've done so far where there's an $x$ value and a $y$ value functions from one input to one output. We are now going to move onto vector calculus. Linear algebra plus calculus all mixed up so that functions where there are more than one inputs and potentially more than one output (starting with one output).

---
#### Multiple Optimisation Variables
$f(x) = x_1^2 + 3x_2^2 \qquad x = \begin{bmatrix} x_1 \\ x_2 \end{bmatrix}$

Plotting this required a 3d plane, this is because we have two variables ($x_1$ and $x_2$) to be plotted against the output $f(x)$. Another way to view this is through a contour plot, this decomposed the output of $f(x)$ into colours. 

![[3d_2_vars.png|3d playn with two vars against the output f(x)|255]]    ![[contour_plot.png|contour plot|220]]

Here, we also want to find the minimum and the intuition appears to be the same, its the flat at the bottom of the plane. 

Most importantly, we now need to express flatness in calculus terms with the additional complication. Two variables, not one. Calculus with multiple independent variables. 

---
#### Multivariable Functions Classifications

**Scalar function (single output)**: $f(x_1, x_2) = 3x_1^2 + 5x_1 x_2$
- This has multiple inputs but a single output.

**Vector-valued function**: $f(x_1, x_2) = \begin{bmatrix} 3x_1^2 + 5x_1 x_2 \\ x_2^2 + 3x_1 \sin(x_2) \end{bmatrix}$
- This has multiple inputs but also multiple outputs (in vector form).
#### Contour Plots
Using contour plots to visualise a scale output function with multiple inputs. 

A common contour scale is literal maps and their contour lines: $z = f(x_1, x_2)$
- $z$: altitude
- $x_1$: longitude
- $x_2$: longitude

Derivatives are now steepness in a particular direction. The direction being the way that the contour is climbing. 

So how are we going to incorporate direction in our notion of derivatives?

---
#### Cross Sections
$f(x_1, x_2) = 3x_1^2 + 5x_1 x_2$

We are going to use cross sections: 
![[cross_section_1.png| cross |300]]

Here we fix on of the independent variables at a certain point, e.g. $x_2 = n$

Therefore, along this cross section, it just the function of $x_1$. $x_2$ is fixed, therefore, only one variable can change along this cross function

This allows us to model the behaviour of $f(x_1,n)$ whilst keeping $x_2$ fixed and varying only $x_1$, e.g. $f(x_1, -5)$. 

![[cross_section_2_fixed.png|cross section where we keep x_2 fixed and vary x_1 to change theouptut f(x_1n)]]

The way we intuitive interpret this is by following the adventure of the contour lines along this fixed dimension. In our example, for highly negative values of $x_1$ the contours start high (light), quickly drop before settling in a low range where there is a large gap between the next contour and slightly and slowing rise at the end towards high values of $x_1$.

Note, because this is just a function of one variable we can easily take the derivative. Do do this we take the function $f(x_1, x_2) = 3x_1^2 + 5x_1 x_2$ and in place of a variable put a fixed number, e.g. $x_2=-5$ to make the formula $f(x_1, -5) = 3x_1^2 - 25x_1$.

Taking the derivative of this gives us:
- $g(x) = f(x,-5)$
- $g'(x) = 6x^2 - 25$ 

This is called a **partial derivative**. We've kept something fixed and said it doesn't have a slope. Then we are seeing how the function changes when we are only changing $x_1$ and keeping $x_2$ fixed. 

---
#### Partial Derivatives
We can do this more generally in maths by asking, whats the steepness if I only move in the $x_1$ direction? $$\frac{\partial f}{\partial x_1}(x_1, x_2) = 6x_1 + 5x_2$$
> Note, this is the sign ($\partial$) for partial derivative. 

Here, we are just doing normal calculus derivative of $f$ but treating $x_2$ as a number, not a variable.

If standing alone, the constant becomes 0
- e.g. $\frac{\partial}{\partial x_1}(3x_1^2 + 4x_2^2) = 6x_1 + 0$

If attached is stays whilst the independent variable is differentiated
- e.g. $\frac{\partial}{\partial x_1}(5x_2 \cdot x_1) = 5x_2 \cdot (1) = 5x_2$

We are only using 2 independent variables here but if there are more, we treat all variables, apart from the desired, as constants. 

This is called "this is called the partial derivative with respect to $x_1$".

---
#### Directional Derivatives
What is we are not interested in completely horizontal or vertical direction?

Say we want $v = [3, 1]$ 

Fortunately this is relatively simple because fixing $x_1$ and $x_2$ and taking their partial derivatives forms a basis. Therefore, the route to achieving $v = [3, 1]$ is through a dot product. 

This just says, we are going 3 steps in the $x_1$ direction and 1 step in the $x_2$ direction to form a  new vector:
$$3\frac{\partial f}{\partial x_1} + 1\frac{\partial f}{\partial x_2}$$
So in a sense, when we're calculating this, we're saying work three steps in the X1 direction and then one step in the x2 direction. Add all the increments you got from each step. And that's your directional derivative.

This is the directional derivative: 
$$= \begin{bmatrix} 3 & 1 \end{bmatrix} \begin{bmatrix} \dfrac{\partial f}{\partial x_1} \\[1em] \dfrac{\partial f}{\partial x_2} \end{bmatrix}$$
   ![[partial_Deriviate_basis.png|partial derivative basis|275]]

The other name of directional derivatives is the **gradient**. 

When you see a nabla ($\nabla$) in maths that means the gradient of this function $f(x, y)$ which means the **vector of partial derivatives**.
$$\nabla f(x, y) = \begin{bmatrix} \dfrac{\partial f}{\partial x_1}(x, y) \\[1em] \dfrac{\partial f}{\partial x_2}(x, y) \end{bmatrix}$$
The gradient function is: $\nabla f : \mathbb{R}^2 \to \mathbb{R}^2$

---
#### Partial Derivatives and Finding the Flat Bottom
Back to contour plots 

what does it mean for it to be flat at the bottom? Flat is going to mean that every directional derivative is zero.

If you go in the $x_1$ direction, it's flat. If you go in the $x_2$ direction, it's flat.

So a necessary condition on the minimum for a function of many variables is that every single partial derivative is zero, in the same way that for one variable only one zero, the derivative is zero. $$\langle \nabla f, v \rangle = \begin{bmatrix} v_1 & v_2 \end{bmatrix} \begin{bmatrix} \dfrac{\partial f}{\partial x_1} \\[1em] \dfrac{\partial f}{\partial x_2} \end{bmatrix} = 0 \quad \forall v$$
> $\langle \nabla f, v \rangle$ this specifically means the gradient dot prodded with $v$. 

For it to be flat, it has to be flat in every direction. With multiple variables, that's only going to be true if the gradient vector itself is a vector of zeros.


---
#### Vector Valued Functions
> The core idea here is to break a vector-valued function into stacked scalar functions, taking the gradient of each scalar function, and stacking those gradients into a matrix (commonly called the **Jacobian matrix**).

The output is a vector. 2 inputs and 2 outputs. However, we can think of it as two separate functions $f_1$ and $f_2$. 
$$f(x) = \begin{bmatrix} f_1(x) \\ f_2(x) \end{bmatrix}$$
Then because $f_i(x)$ are scalar functions they have gradients. Which allows us to traverse as a vector of partial derivatives.
$$\nabla f(x) = \begin{bmatrix} \nabla f_1(x) \\ \nabla f_2(x) \\ \vdots \end{bmatrix}$$
Resultantly, its gradient is going to have two inputs and two outputs. Because the partial derivative in each of the two input directions. 

To slow dow, we are working with a matrix
$$f(x_1, x_2) = \begin{bmatrix} 3x_1^2 + 5x_1 x_2 \\ x_2^2 + 3x_1 \sin(x_2) \end{bmatrix}$$
And here are the two partial derivatives where each row holds a vector of partial derivatives. The first element is the partial derivative with respect to $x_1$. The second is in the $x_2$ direction.
$$\nabla f(x) = \begin{bmatrix} 6x_1 + 5x_2 & 5x_1 \\ 3\cos(x_2) & 2x_2 + 3x_1 \cos(x_2) \end{bmatrix}$$

So if we have a vector valued function, the gradient is a matrix.

More generally, for $n$ inputs and $m$ outputs, the Jacobian matrix has dimensions **(number of outputs) $\times$ (number of inputs)**—so rows correspond to output functions ($f_1, f_2$) and columns correspond to input directions ($x_1, x_2$).
$$m_{columns}$$
$$\nabla f(x) = \begin{bmatrix} \dfrac{\partial f_1}{\partial x_1} & \dfrac{\partial f_1}{\partial x_2}, \dots, \dfrac{\partial f_1}{\partial x_m} \\[1.2em] \dfrac{\partial f_2}{\partial x_1} & \dfrac{\partial f_2}{\partial x_2}, \dots, \dfrac{\partial f_2}{\partial x_m} \\[0.8em] \vdots & \vdots \\[0.8em] \dfrac{\partial f_n}{\partial x_1} & \dfrac{\partial f_n}{\partial x_2}, \dots, \dfrac{\partial f_n}{\partial x_m} \end{bmatrix} \quad \textbf{$n$ rows}$$
As you go along the columns you're changing the variable with respect to you're doing the partial derivative of.

As you're going along rows, you're going along the different outputs of the function.
- There are multiple outputs of the function because it's vector values.

---
### Taylor Series: Calculus for Extrapolation

tunnel, car
velocity: 40m/s (just before entry)
x=0
x=100

estimate position after 1 second?

assumption of constant speed = 40m, but speed can change in tunnel

We can draw this scenario on a graph. 
- y-axis is position (m) whereby tunnel entry is 0. 
- a-axis is time (s) and entry is also denoted by 0
- The velocity line is mapped as a constant straight line
- Its slope is 40 (specifically as we enter the tunnel)
- The tunnels position is blocked out as a rectangle.
	- covers at least 0 to 100 position
	- 0 to unknown time

![[tunnel_example.png|343]]

What we're really doing is we're doing a linear approximation of our position in the tunnel: $$x(\Delta t) \approx b\Delta t + c$$- $(\Delta t)$ is the change in time from zero
- The straight line we made is because we made an assumption of constant velocity. 
- If its a straight line then it has an equation:
	- $b$ is the slope ($40$)
	- $c$ is the offset ($0$)

What we actually did here was workout the rate of change (derivative) at 0
- Ideally we would want to know the derivative at $\Delta t$ inside of the tunnel: $b = x'(\Delta t)$
- But we don't know that so we estimated the starting point derivative: $x'(0)$ (position=0)


This is a first order Taylor expansion:$$x(\Delta t) \approx x(0) + x'(0)\Delta t$$We have a function that's unknown inside this region, and we've approximated it as a linear function. We've figured out the coefficients of the linear function which are 0 and 40 from known the function and its derivative at point ($0$).

We made an linear approximation from a single piece of known information. 

Now technically speaking, the line of the graph outside of the tunnel could be anything, it doesn't have to adhere to the $0$ and $40$ from inside of the tunnel, it could be wavy and go in a different direction. We only care about about creating something that can be used an an approximation of the tunnel so we can make predictions. 

> A first order Taylor series is extrapolating the values of the function as a linear function based on its derivatives and its value.
> 
>- You can do a second-order Taylor series which is a quadratics
>- A third-order Taylor series is a cubic
>
>Generally, a Taylor series is approximating functions as polynomials

---
#### What about acceleration?
Would this change the prediction? Yes, if you are accelerating into the tunnel faster, you are going to go through the tunnel faster.

Recall that acceleration is the derivative of velocity and therefore is the double derivative of $x$ at zero, i.e. the second derivative. 

Now we've got 3 bits of information:
- $X$ of $0$ (position)
- Derivative of $x$ of $0$
- Double derivative of $x$ at $0$

Lets try and estimate the position after one second with this new information. 

With the acceleration factored in, we're going to have a quadratic function for the position of the tunnel: 
$$x(\Delta t) \approx a(\Delta t)^2 + b\Delta t + c$$
- $c$ is still 0, when $\Delta t$ is zero
- $b$ is still 40, when $\Delta t$ is zero

Another way of thinking about it is that we know the derivative of the true function at $0$ is $40$, we want to make the derivative of our approximation match that.

If we differentiate our function 1 once we get: 
$$2a \Delta t+ b$$
And when you put $\Delta t = 0$ (start of the tunnel), you are left with just $b$. This is why we can match $b$ to $40$

Now what we want to do is  match accelerations. If acceleration is two, this means we want our function (quadratic )to be such that when we differentiate twice we get two. If we do this we get:
$$2a$$
This means that $a$ is going to be half the acceleration
- **Position ($x$):** Where you are ($c = x(0)$).
- **First derivative ($x'$):** Rate of change of position = **velocity** ($b = x'(0)$).
- **Second derivative ($x''$):** Rate of change of velocity = **acceleration**.
$$x'' = 2a \implies \text{acceleration} = 2a$$
Solving for $a$ by dividing both sides by $2$ gives:
$$a = \frac{\text{acceleration}}{2}$$
Giving us: 
$$x(\Delta t) \approx x(0) + x'(0)\Delta t + \frac{1}{2}x''(0)(\Delta t)^2$$
half acc times delta t squared + velocity * delta t + position * 0

---
**English Interpretation:**
- What we've done is we've said our approximate expression for the position at time delta t is the position at time zero, x of zero
- plus the derivative at zero times the amount of time elapsed, e.g, 40m/s times the time elapsed.
- plus half the acceleration times time elapsed squared. 
---
**1st order Taylor expansion** 
Linear approximation of position in tunnel (velocity) 
$$x(\Delta t) \approx b\Delta t + c$$
--- 
**2nd order Taylor expansion** Quadratic approximation of position in tunnel (+ accel) 
$$x(\Delta t) \approx a(\Delta t)^2 + b\Delta t + c$$
--- 
Taylor expansions are relevant when we're doing gradient descent, and they're just something good to know about their way.

What have we done? We've extrapolated a function because we don't know what the function is inside the tunnel and we've extrapolated it using information on its derivatives, its first and second and third derivatives, etc.

**General formula.** A Taylor series is a way of asking how are the function changed if I change the independent variable $t$?

















---
# Lab
1. [[#Week 6 Extension on Vector/Multivariate Calc]]
2. [[#Week 6 AutoDiff]]
	- [[#Automatic Diff in 10 mins with Julia (Babylonian)]]
		- [[#Notes and Clarification]]
3. [[#Week 7 Content]]
## Week 6 Extension on Vector/Multivariate Calc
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
2. 
---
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
### 1.1 Quadratic Form
