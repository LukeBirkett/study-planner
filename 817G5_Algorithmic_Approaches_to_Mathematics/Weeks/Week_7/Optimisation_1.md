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
- [ ] [Implicit differentiation, what's going on here?](https://www.3blue1brown.com/?topic=calculus&lesson=implicit-differentiation)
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
First:
- Do extensions from Week 6 labs (vector/multivariate calc)
-  Also do Comp Thinking section Auto Diff from last week
	- [A Quick Introduction to AD for Scientists](https://mitmath.github.io/18S096SciML/lecture7/ad)
	- [What is Automatic Differentiation](https://www.youtube.com/watch?v=wG_nF1awSSY)
	- [Intro to Computational Thinking; Section 1.3 Automatic Differentiation](https://computationalthinking.mit.edu/Fall22/images_abstractions/transformations_and_autodiff/)

After these, the notebooks set are for for the rest of the course (weeks 7, 8, 9, 10):
- Lecture companion with some small questions practicing vector calculus and Lagrangians (`Lagrangians_vectorcalc.jl`)
- Doing vector calculus on a real life dataset. It does gradient descent practically (`Dataset_resgression.jl)`
- Finally, another Comp Thinking section on Optimisation:
	- [2.9 Optimisation](https://computationalthinking.mit.edu/Fall24/data_science/optimization/)
---
# Cheatsheet
### 1.1 Quadratic Form
