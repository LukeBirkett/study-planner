**| [Canvas](https://canvas.sussex.ac.uk/courses/38867/pages/week-8-summary-2?module_item_id=1669835) | [Recording](https://sussex.cloud.panopto.eu/Panopto/Pages/Viewer.aspx?id=ef9485cf-51c6-40ac-8517-b50600d753ee) |**

Gradient descent and more vector calculus

Gradient descent: a famous technique for unconstrained optimisation that underlies neural network learning
	- Relies on calculating the gradients of complicated functions, which is usually achieved using automatic differentiation.
- A quick look at how forward mode automatic differentiation works.
- The other version (backward mode) is covered in next term's lectures on machine learning (it's called backpropagation).

Then we'll be asking how we can turn a equality-constrained optimisation problem into an unconstrained one. After all, real life optimisation problems outside of neural network training often have constraints.
	- leads us to the famous _Lagrange conditions_ for a constrained local minimum.
	- We'll skip the equivalent technique for turning _inequality-constrained_ optimisation problems into unconstrained ones (the Karush-Kuhn-Tucker conditions), as they have similar intuition.
# Goals
- Be able to implement a gradient descent routine by hand, and by using existing Python/Julia functions
- Understand the graphical intuition behind gradient descent
- Understand how forward-mode automatic differentiation works, and why it's different from symbolic (i.e. pen-and-paper) differentiation.
- Use the Lagrange conditions to turn an equality constrained optimisation problem into an unconstrained problem that can be solved by gradient descent.
---
# Files
- [[Vector calculus week 8.pdf]]

---
# Links
- [3B1B - How to compress text to 1 bit per character | Compression is Intelligence Part 3](https://www.3blue1brown.com/?v=gradient-descent)
- [Khan - Why is the gradient the direction steepest ascent?](https://www.khanacademy.org/math/multivariable-calculus/multivariable-derivatives/gradient-and-directional-derivatives/v/why-the-gradient-is-the-direction-of-steepest-ascent)
- [Khan - Lagrange multiplier](https://www.khanacademy.org/math/multivariable-calculus/applications-of-multivariable-derivatives/constrained-optimization/a/lagrange-multipliers-single-constraint)
- [Khan - A worked example of using the Lagrange multiplier to solve a practical optimisation problem](https://www.khanacademy.org/math/multivariable-calculus/applications-of-multivariable-derivatives/lagrange-multipliers-and-constrained-optimization/v/lagrange-multiplier-example-part-1)
- [Summary of Autodiff](https://jingnanshi.com/blog/autodiff.html)

---
# Lecture
Start the lecture with a bit of a reflection and revisit on the previous week (or 2). These had a lot of information that can be difficult to digest. The purpose of this lecture is to digest the learn information a little further before moving onto the next topic(s). 

We are going to look over automatic differentiation. This is a nice and easy way of understanding differentiation. But more critically, it is the way that neural networks and machine learning algorithms take derivatives. 

---
**Todays Goals:**
- How do we actually find (unconstrained) local minima (Gradient Descent)
- Automatic differentiation (Optional Topic)
- How do we solve equality-constrained optimisation problems? (Turn them into unconstrained)
---
#### Contents:
1. [[#How to Solve Maths Problems?]]
2. [[#What is the Easiest Optimisation Problem?]]
3. [[#Potential Algo Building Gradient Descent]]
	- [[#Gradient Descent in Higher Dimensions]]
		- [[#1. Decomposing by Partial Derivatives]]
		- [[#2. Geometric Intuition on a Contour Plot]]
		- [[#3. The Gradient Descent Algorithm]]
		- [[#4. Choosing the Step Size ($ alpha$)]]
	- [[#Directly Jumping Up the Contour]]
		- [[#Example Where $x_2$ is a direct walk]]
	- [[#Functions are Constant on Level Sets]]
	- [[#Finding a Level Set Direction]]
	- [[#Gradient is the Steepest Direction]]
		- [[#Mathematical Justification for Gradient Descent]]
		- [[#Worked Example Local Linear Approximation at a Point]]
		- [[#General Proof via Sum of Squares]]
4. [[#Solving Equality-Constrained Optimisation Problems]]
	- [[#1. Unconstrained Recap]]
	- [[#2. Problem Setup & Geometric Intuition]]
	- [[#3. The Lagrange Multiplier Condition]]
		- [[#Why Do We Need the Scalar $ lambda$?]]
	- [[#4. Worked Example (Direct Substitution)]]
	- [[#5. The Lagrangian Function (Turning It Into an Unconstrained Problem)]]
		- [[#Taking the Gradient of $ mathcal{L}$]]
		- [[#Why Setting $ nabla mathcal{L}( mathbf{x}, lambda) = mathbf{0}$ Works]]







---
## How to Solve Maths Problems?
Given the problem $x^* = arg min_x f(x)$ the traditional school approach would be to derive some sort of formula to give us the answer. However, in 99% of real life this is not an option. There are some parameters of constraints that mean we cannot do this. The approach we need to take is to guess, use a formula to improve the guess and repeat. This is how optimisation algorithms work, gradient descent being the most common algorithm. 

**Improvement step:** find $\Delta x$ such that $f(x+\Delta x) < f(x)$

An example of a problem like this is "line of best fit". The objective $f$ is to decrease distance (L2 norm) between line and data. 

---
## What is the Easiest Optimisation Problem?
Take a function, ($f(x) = x^2$). In order to find the minima, we could just pick a random point ($x$) and then from this point increment by some value ($\Delta x$) in either direction and review the change to loss function. Test and repeat, remembering to pick a small value of ($\Delta x$) as to not overshoot the minima. 

Lets say we have another function ($f(x) = x_1^2 + 3x_2^2$), not we have two variables $x = \begin{bmatrix} x_1 \\ x_2 \end{bmatrix}$. If we want to do the same thing again we need to consider all the combination of steps across the two variables combined. 
$$\begin{array}{lcc} \Delta x = \dots & \textcolor{#00a888}{[\,+\,,\,-\,]} & \textcolor{#00a888}{[\,+\,,\,+\,]} \\ & \textcolor{#00a888}{[\,-\,,\,+\,]} & \textcolor{#00a888}{[\,-\,,\,-\,]} \end{array}$$
The number of nominations is given by the formula ($2^n$) where $n$ is the number of variables.  Guessing is fine when we when we have a low number of variables but the number of combinations soon moves to computational unsustainable values very quickly. Additionally, of this large number of combinations, only a few are actually good. Curse of dimensionality.

Therefore, we need to find a targeted way to find direction for improvement steps. 

---
## Potential Algo: Building Gradient Descent
The goal is still to find the improvement step $(\Delta x$) such that $(f+\Delta x) < f(x)$

**Claim:** if you go in the direction opposite to the derivative ($-f'(x)$) the loss function will (usually) go down. 
$$\Delta x \propto -f'(x)$$
>  $\propto$ means proportional to. It proportional because we usually scale the derivative by a "learning rate", e.g. 0.001, to avoid large jumps: $-0.001 f'(x)$
---
### Gradient Descent in Higher Dimensions
In higher dimensions, our update step becomes a vector matching the number of variables:
$$\Delta \mathbf{x} = \begin{bmatrix} \Delta x_1, & \Delta x_2, & \dots, & \Delta x_n \end{bmatrix}^T$$

> - At any point $x$, the gradient $\nabla f(x)$ is the direction of **steepest ascent**
> - At any point $x$, the negative gradient $-\nabla f(x)$ is the direction of **steepest descent**

---
#### 1. Decomposing by Partial Derivatives
Consider a 2D example:
$$f(x_1, x_2) = 3x_1^2 + 5x_1 x_2 \qquad \left(\Delta \mathbf{x} = \begin{bmatrix} \Delta x_1, & \Delta x_2 \end{bmatrix}^T\right)$$
To find which way is downhill without testing all $2^n$ sign combinations, we freeze one variable at a time (e.g., $x_2 = n$), reducing the surface to a 1D slice whose slope is given by its partial derivative:
$$\frac{\partial f}{\partial x_1} = 6x_1 + 5n$$
Applying the exact same 1D rule to each coordinate independently, we step in the **opposite direction** of each partial derivative:
* For example, if evaluating the gradient at our current point gives negative slopes along both axes:
  $$\nabla f(\mathbf{x}) = \begin{bmatrix} \dfrac{\partial f}{\partial x_1}(\mathbf{x}), & \dfrac{\partial f}{\partial x_2}(\mathbf{x}) \end{bmatrix}^T = \begin{bmatrix} - \,, & - \end{bmatrix}^T$$
* Both parameters are sloping downward as we increase them, so we choose positive steps $\Delta \mathbf{x} = [\, + \,,\, + \,]^T$ to move downhill.
---
#### 2. Geometric Intuition on a Contour Plot
On a contour plot, the impact of $x_1$ versus $x_2$ depends on your starting position and the angle of the contour lines:
* If moving along $x_2$ crosses contour lines rapidly while $x_1$ runs nearly parallel to them, $\left|\frac{\partial f}{\partial x_2}\right|$ will be much larger than $\left|\frac{\partial f}{\partial x_1}\right|$.
* Because the gradient vector $\nabla f(\mathbf{x})$ points perpendicular to the contour lines in the direction of **steepest ascent**, stepping in $-\nabla f(\mathbf{x})$ automatically jumps **perpendicularly across the contours toward lower loss**—the single steepest downhill direction at that point.
* **Why this scales:** Instead of $2^n$ random guesses, we only compute **$n$ partial derivatives** (one per dimension), scaling linearly with the number of parameters.
---
#### 3. The Gradient Descent Algorithm
Rather than guessing exact step sizes for each coordinate individually, we scale the entire negative gradient vector by a single small constant $\alpha$ (the **learning rate**):
$$\Delta \mathbf{x} = -\alpha \nabla f(\mathbf{x})$$
**Pseudocode:**
1. Choose a learning rate $\alpha$ (e.g., $0.001$).
2. Choose an initial guess $\mathbf{x}$ (e.g., random neural network weights).
3. Repeat for `i = 1 : num_steps`:
$$\mathbf{x} \leftarrow \mathbf{x} - \alpha \nabla f(\mathbf{x})$$
---
#### 4. Choosing the Step Size ($\alpha$)
* **Too large:** Learns quickly at first, but risks overshooting the valley bottom and bouncing back and forth (or diverging).
* **Too small:** Guarantees steady progress, but drastically increases computation time and cost.
* *(In practice, learning rate schedules or adaptive optimisers start with larger steps to cover ground fast and shrink $\alpha$ as they approach the minimum.)*
---
### Directly Jumping Up the Contour
When the coordinates are orthogonal ($x_1, x_2$), combining the two partial derivatives as components of a single vector points directly up the steepest ascent (perpendicular to the contour lines).
- The **coordinate directions** ($\hat{e}_1 = [1, 0]^T$ and $\hat{e}_2 = [0, 1]^T$) are orthogonal.
- The **partial derivatives** ($\frac{\partial f}{\partial x_1}$ and $\frac{\partial f}{\partial x_2}$) are just **scalar numbers** (lengths) telling you how far to scale each orthogonal axis vector.
Because $x_1$ and $x_2$ are perpendicular, any small step $\Delta \mathbf{x} = \begin{bmatrix} \Delta x_1 \\ \Delta x_2 \end{bmatrix}$ changes the function's height according to the dot product: $$\Delta f \approx \nabla f \cdot \Delta \mathbf{x} = \Vert{}\nabla f\Vert{} \, \Vert{}\Delta \mathbf{x}\Vert{} \cos\theta$$ where $\theta$ is the angle between your step vector $\Delta \mathbf{x}$ and the gradient vector $\nabla f = \begin{bmatrix} \frac{\partial f}{\partial x_1} \\ \frac{\partial f}{\partial x_2} \end{bmatrix}$:

#### Example: Where $x_2$ is a direct walk
As an intuitive example, imagine a situation where the steepest contour is just directly up the x_2 axis. For the x_1 partial derivative, fixing x_1 means that there is no improve from jumping x_1, we are essentially in an inflection point for the dimension so $$\frac{\partial f}{\partial x_1} = 0$$ The partial derivative of x_2 gives up the optimal walk up the x_2 axis$$\frac{\partial f}{\partial x_2} = 5$$ Resultantly we combine into the Gradient Vector: $$\nabla f = \begin{bmatrix} 0 \\ 5 \end{bmatrix}$$This vector is giving us the angle to walk straight up the contour. 

You keep tilting until the marginal gain from adding more $x_2$ equals the marginal loss from giving up $x_1$—which happens at the exact ratio $\frac{\Delta x_2}{\Delta x_1} = \frac{\partial f / \partial x_2}{\partial f / \partial x_1}$, i.e., **the exact angle of the gradient vector $\nabla f$**.

When you take a step $\Delta \mathbf{x} = \alpha \nabla f$ (or $-\alpha \nabla f$ for descent), every component gets scaled by the same scalar $\alpha$, so the **ratio** between your movements along each axis matches the ratio of the partial derivatives:
$$\frac{\Delta x_2}{\Delta x_1} = \frac{\alpha \frac{\partial f}{\partial x_2}}{\alpha \frac{\partial f}{\partial x_1}} = \frac{\partial f / \partial x_2}{\partial f / \partial x_1}$$
> **Why the vector form $\nabla f = \begin{bmatrix} 0 \\ 5 \end{bmatrix}$ is better than the fraction:** In your example $\nabla f = \begin{bmatrix} 0 \\ 5 \end{bmatrix}$, $\frac{\partial f}{\partial x_1} = 0$, so writing the fraction $\frac{5}{0}$ would divide by zero! Keeping it as a vector $\begin{bmatrix} \Delta x_1 \\ \Delta x_2 \end{bmatrix} \propto \begin{bmatrix} 0 \\ 5 \end{bmatrix}$ cleanly handles horizontal and vertical angles ($\Delta x_1 = 0 \implies 90^\circ$) without any division-by-zero edge cases.
---
### Functions are Constant on Level Sets
On a contour plot, each line is called a level set. It is a constant function anywhere on the line. All inputs have the same output.
$$S = \{x : f(x) = c\} \quad \text{where } c \in \mathbb{R}$$
Now, suppose we're going in a direction tangent to the level set. It will kiss the level set. What is the directional derivative? Well its flat (for very small jump) as this is the definition of a level set. Locally, it has a zero derivative. Directional derivatives are approximate because they assume there is no curvature. 

If $v$ is small: $f(x+v) \approx f(x)$ (going along level set)

Direction derivative formula:
$$f(x + v) \approx f(x) + \langle \nabla f(x), v \rangle$$
> "Your new height after taking a small step $v$ equals your current height, plus the slope along direction $v$ multiplied by how far you stepped."

**$\langle \nabla f(x), v \rangle$:** The dot product of the gradient and your step vector—giving the approximate change in height by adding up each axis's slope ($\frac{\partial f}{\partial x_i}$) multiplied by how far you moved along that axis ($v_i$).

**Consequence**: 
$$ \langle \nabla f(x), v \rangle = 0 $$
- No slope in $v$ direction. 
- Refresher, a dot product of $0$ means the angle is $90$-degrees (perpendicular).
- This means that the gradient is perpendicular to the vector $v$
---
### Finding a Level Set Direction
The conditional for a level set is that the direction we are going in always has zero dot product with the gradients
$$ f(x) = x_1^2 + 3x_2^2 \qquad x = \begin{bmatrix} x_1 \\ x_2 \end{bmatrix} $$**Gradient:** $\nabla f(x) = [2x_1,\, 6x_2]$ 
**Level set condition**: $[2x_1,\, 6x_2] \begin{bmatrix} v_1 \\ v_2 \end{bmatrix} = 0$

- Lets take for example the input e.g. $x = [0.5, 0.5]$ 
- This results in $1v_1 + 3v_2 = 0$
- This means the vector is in the direction: $v \propto [-3, 1]$
- Note, the scale could be anything here, it could be $[-6, 2]$, the direction is still the same.

The point is we're going in the direction of a level set. If we're going in the direction of a level set, the directional derivative has to be zero because we're not going uphill or downhill.

Since the directional derivative is the dot product of the gradient with the direction, that dot product has to be zero.

---
### Gradient is the Steepest Direction
> "Now I want to I want to convince you that the gradient is the direction of the steepest slope"

The steepest ascent/decent is the direction that gets to the higher/lower set in the shortest distance. To do this, it needs to be orthogonal to the level set. 

**Level set condition:** $\langle \nabla f(x), v \rangle = 0$

And the gradient has zero dot product with the level set by definition. 

The steepest direction has to be 90 degrees to the level set. 

The steepest is the gradient. 

---
#### Mathematical Justification for Gradient Descent
To prove why stepping in $-\nabla f(\mathbf{x})$ decreases the objective function most rapidly, combine the improvement condition with the 1st-order directional derivative approximation:

1. **Condition for improvement:** We want $f(\mathbf{x} + \Delta\mathbf{x}) < f(\mathbf{x})$.
2. **1st-order approximation:** $f(\mathbf{x} + \Delta\mathbf{x}) \approx f(\mathbf{x}) + \langle \nabla f(\mathbf{x}), \Delta\mathbf{x} \rangle$, which requires $\langle \nabla f(\mathbf{x}), \Delta\mathbf{x} \rangle < 0$.
3. **Choosing $\Delta\mathbf{x}$:** By the dot product identity $\langle \nabla f(\mathbf{x}), \Delta\mathbf{x} \rangle = \|\nabla f(\mathbf{x})\|\|\Delta\mathbf{x}\|\cos\theta$, the change is most negative when $\theta = 180^\circ$ ($\cos\theta = -1$)—meaning $\Delta\mathbf{x}$ points directly opposite to the gradient:
   $$\Delta\mathbf{x} = -\alpha \nabla f(\mathbf{x}) \quad (\alpha > 0)$$
4. **Result:** Substituting $\Delta\mathbf{x} = -\alpha \nabla f(\mathbf{x})$ back in gives:
   $$f(\mathbf{x} - \alpha \nabla f(\mathbf{x})) \approx f(\mathbf{x}) - \alpha \|\nabla f(\mathbf{x})\|^2 < f(\mathbf{x})$$
   Since $\|\nabla f(\mathbf{x})\|^2 > 0$ at any non-stationary point, a sufficiently small step along $-\nabla f(\mathbf{x})$ always reduces $f(\mathbf{x})$ at the steepest local rate.

> **Core Takeaway:** 
> * **Relative sensitivity:** The components of $\nabla f(\mathbf{x})$ show how strongly each variable affects the output at the current point.
> * **Optimal allocation:** Stepping along $-\nabla f(\mathbf{x})$ weights each coordinate's movement in exact proportion to its steepness, delivering the **largest possible drop** in $f(\mathbf{x})$ for a given step size.
---
#### Worked Example: Local Linear Approximation at a Point
Consider $f(\mathbf{x}) = x_1^2 + 3x_2^2$ evaluated at the current position $\mathbf{x} = \begin{bmatrix} 0.5 \\ 0.5 \end{bmatrix}$:

1. **Compute Current Height and Gradient:**
   * **Current value:** $f(0.5, 0.5) = 0.5^2 + 3(0.5^2) = 1.0$
   * **Gradient vector:** $\nabla f(0.5, 0.5) = \begin{bmatrix} 2(0.5), & 6(0.5) \end{bmatrix} = \begin{bmatrix} 1, & 3 \end{bmatrix}$

2. **Substitute into the Directional Derivative Formula:**$$f(\mathbf{x} + \Delta\mathbf{x}) \approx 1 + \begin{bmatrix} 1, & 3 \end{bmatrix} \begin{bmatrix} \Delta x_1 \\ \Delta x_2 \end{bmatrix} = 1 + \Delta x_1 + 3\Delta x_2$$
3. **What This Simplified Formula Demonstrates:**
   * **Turns a curved surface into a simple linear test:** For any small step $\Delta\mathbf{x}$, the function decreases ($f(\mathbf{x} + \Delta\mathbf{x}) < 1$) whenever $\Delta x_1 + 3\Delta x_2 < 0$.
   * **Shows relative parameter sensitivity:** The weights $[1, 3]$ reveal that $x_2$ affects the output **$3\times$ more strongly** than $x_1$ at this location (every unit change in $\Delta x_2$ shifts the height by $3$, versus $1$ for $\Delta x_1$).
   * **Proves why weighting by $-\nabla f(\mathbf{x})$ is optimal:** For a fixed step length, allocating movement in exact proportion to the negative gradient ($\Delta\mathbf{x} = -\alpha \begin{bmatrix} 1 \\ 3 \end{bmatrix}$) maximises the drop in $\Delta x_1 + 3\Delta x_2$, giving the steepest local descent[cite: 7, 8].
---
#### General Proof via Sum of Squares
To see why $\Delta \mathbf{x} = -\alpha \nabla f(\mathbf{x})$ (with $\alpha > 0$) lowers *any* smooth multivariable function:

1. **Dot product of the gradient with itself is a sum of squares:** $$\langle \nabla f(\mathbf{x}), \nabla f(\mathbf{x}) \rangle = \sum_{i=1}^{n} \left(\frac{\partial f}{\partial x_i}(\mathbf{x})\right)^2 \ge 0$$*(Strictly $> 0$ whenever $\nabla f(\mathbf{x}) \neq \mathbf{0}$.)*

2. **Choosing $\Delta \mathbf{x} = -\alpha \nabla f(\mathbf{x})$ forces a negative change:** $$\langle \nabla f(\mathbf{x}), \Delta \mathbf{x} \rangle = -\alpha \langle \nabla f(\mathbf{x}), \nabla f(\mathbf{x}) \rangle = -\alpha \sum_{i=1}^{n} \left(\frac{\partial f}{\partial x_i}(\mathbf{x})\right)^2 \le 0$$
3. **Resulting step update:** $$f(\mathbf{x} + \Delta \mathbf{x}) \approx f(\mathbf{x}) - \alpha \|\nabla f(\mathbf{x})\|^2 < f(\mathbf{x})$$
Because you are subtracting a strictly positive sum of squares (scaled by a small learning rate $\alpha$), the function value is guaranteed to decrease at any non-stationary point.

> When justifying gradient descent, it helps to separate **going downhill** from **going downhill as fast as possible**. First, the **sum-of-squares property** ($\langle \nabla f(\mathbf{x}), -\alpha \nabla f(\mathbf{x}) \rangle = -\alpha \Vert{}\nabla f(\mathbf{x})\Vert{}^2 < 0$) algebraically proves that stepping in $-\nabla f(\mathbf{x})$ is a valid **descent direction**—because a sum of squared partial derivatives is strictly positive at any non-stationary point, negating it forces the first-order change in $f(\mathbf{x})$ to be negative, ensuring the objective function decreases for a sufficiently small step $\alpha > 0$. Second, the **Cauchy–Schwarz inequality** ($\langle \nabla f(\mathbf{x}), \Delta \mathbf{x} \rangle = \Vert{}\nabla f(\mathbf{x})\Vert{}\Vert{}\Delta \mathbf{x}\Vert{}\cos\theta \ge -\Vert{}\nabla f(\mathbf{x})\Vert{}\Vert{}\Delta \mathbf{x}\Vert{}$) proves that $-\nabla f(\mathbf{x})$ is the **steepest descent direction**—for a fixed step length $\Vert{}\Delta \mathbf{x}\Vert{}$, the dot product achieves its most negative possible value when $\cos\theta = -1$ ($\theta = 180^\circ$), meaning no other direction yields a larger local drop in $f(\mathbf{x})$.

---
## Solving Equality-Constrained Optimisation Problems

> **Core Strategy:** Constrained optimisation is difficult directly, so we use the **Lagrangian** to turn an equality-constrained problem back into an **unconstrained** one.

---
### 1. Unconstrained Recap 
For a multidimensional objective $f(\mathbf{x})$: 
* **Problem:** $\mathbf{x}^* = \arg\min_{\mathbf{x}} f(\mathbf{x})$ 
* **First-Order Condition (Stationary Point):** $\nabla f(\mathbf{x}^*) = \mathbf{0}$ 
* **Second-Order Test (Hessian $\nabla^2 f(\mathbf{x}^*)$):** 
* **Local Minimum:** All eigenvalues $\lambda > 0$ (positive definite) 
* **Local Maximum:** All eigenvalues $\lambda < 0$ (negative definite)
---
### 2. Problem Setup & Geometric Intuition 
**Standard Equality-Constrained Form:** 
$$\mathbf{x}^* = \arg\min_{\mathbf{x}} f(\mathbf{x}) \quad \text{subject to} \quad h(\mathbf{x}) = 0$$
**Running Example:**
-  Objective: $f(\mathbf{x}) = x_1^2 + 3x_2^2 \implies \nabla f(\mathbf{x}) = \begin{bmatrix} 2x_1 \\ 6x_2 \end{bmatrix}$ 
- Linear constraint: $h(\mathbf{x}) = x_1 + 2x_2 - 1 = 0 \iff x_2 = \frac{1 - x_1}{2}$ 
- (The unconstrained minimum $(0, 0)$ is no longer valid because $h(0, 0) = -1 \neq 0$.) 
##### The Footpath Analogy 
Think of $h(\mathbf{x}) = 0$ as a fenced **footpath** across a **hill** $f(\mathbf{x})$ — you cannot step off the path: 
* **$\nabla f(\mathbf{x})$** points directly uphill, **perpendicular to the contour lines** of $f(\mathbf{x})$. 
* **$\nabla h(\mathbf{x})$** points **perpendicular to the footpath** (since $h(\mathbf{x}) = 0$ is a single level set of $h$). 
* At a constrained local minimum, taking a tiny step forward or backward along the path neither raises nor lowers $f(\mathbf{x})$—meaning the path is **tangent (parallel) to a contour line of $f(\mathbf{x})$**. 
* Because both $\nabla f(\mathbf{x})$ and $\nabla h(\mathbf{x})$ are perpendicular to that exact same tangent line, **the two gradients must be parallel**.
---
### 3. The Lagrange Multiplier Condition 
Two vectors are parallel if one is a scalar multiple of the other (e.g., $[6, 2]^T = 2[3, 1]^T$): 
$$\nabla f(\mathbf{x}) = \lambda \nabla h(\mathbf{x}) \quad \text{for some } \lambda \in \mathbb{R}$$
#### Why Do We Need the Scalar $\lambda$? 
The scalar $\lambda$ (the **Lagrange multiplier**) acts as a scaling/sign-conversion factor accounting for two facts: 
1. **Different steepnesses (lengths):** A gradient's length ($\|\nabla f\|$ or $\|\nabla h\|$) measures how steeply that function changes per unit step. Even with identical contour shapes, vertical scaling is completely independent: 
	* *Example:* For $f(x_1, x_2) = x_1^2 + x_2^2$ at $(2, 2)$, $\nabla f = \begin{bmatrix} 4 \\ 4 \end{bmatrix}$ ($\|\nabla f\| \approx 5.66$). Rescaling to $100(x_1^2 + x_2^2)$ leaves the minimum at $(2, 2)$ but makes $\nabla f$ $100\times$ longer. 
	* For $h(x_1, x_2) = x_1 + x_2 - 4 = 0$, $\nabla h = \begin{bmatrix} 1 \\ 1 \end{bmatrix}$ ($\|\nabla h\| \approx 1.41$). *
	* $\lambda$ stretches $\nabla h$ so its length matches $\nabla f$. 
2. **Opposite directions (sign of $\lambda$):** If $f$ increases to one side of the path while $h$ increases to the other, $\nabla f$ and $\nabla h$ point $180^\circ$ apart, giving a **negative** $\lambda$.

![[Screenshot 2026-12-16 at 20.49.27.png|geometric different length perpendicular gradients|402]]

---
### 4. Worked Example (Direct Substitution)
Using $f(\mathbf{x}) = x_1^2 + 3x_2^2$ and $h(\mathbf{x}) = x_1 + 2x_2 - 1 = 0$:

1. **Set up the Lagrange condition:**  $$\nabla f(\mathbf{x}^*) = \lambda \nabla h(\mathbf{x}^*) \implies \begin{bmatrix} 2x_1^* \\ 6x_2^* \end{bmatrix} = \lambda \begin{bmatrix} 1 \\ 2 \end{bmatrix}$$
2. **Substitute the constraint ($2x_2^* = 1 - x_1^*$):** $\begin{bmatrix} 2x_1^* \\ 3(1 - x_1^*) \end{bmatrix} = \begin{bmatrix} \lambda \\ 2\lambda \end{bmatrix}$
   
3. **Rewrite as a linear matrix system:** $\begin{bmatrix} 2 & -1 \\ 3 & 2 \end{bmatrix} \begin{bmatrix} x_1^* \\ \lambda \end{bmatrix} = \begin{bmatrix} 0 \\ 3 \end{bmatrix}$
4. **Solve:** $x_1^* = \frac{3}{7}, \quad x_2^* = \frac{2}{7}, \quad \lambda = \frac{4}{7}$
---
### 5. The Lagrangian Function (Turning It Into an Unconstrained Problem)
Instead of manually tracking $\nabla f(\mathbf{x}) = \lambda \nabla h(\mathbf{x})$ and $h(\mathbf{x}) = 0$ separately, we package both into a single "cheat" function called the **Lagrangian**:
$$\mathcal{L}(\mathbf{x}, \lambda) = f(\mathbf{x}) + \lambda h(\mathbf{x})$$
* **Inputs:** If $\mathbf{x} \in \mathbb{R}^n$, then $\mathcal{L}$ takes **$n + 1$ scalar inputs** ($n$ from $\mathbf{x}$, plus $1$ for $\lambda$). For example, if $\mathbf{x} \in \mathbb{R}^3$, $\mathcal{L}$ has $4$ scalar inputs and $4$ partial derivatives.
* *(Note: When the constraint $h(\mathbf{x}) = 0$ is satisfied, $\mathcal{L}(\mathbf{x}, \lambda) = f(\mathbf{x})$.)*
##### Taking the Gradient of $\mathcal{L}$
Stacking the partial derivatives with respect to $\mathbf{x}$ (top) and $\lambda$ (bottom):
$$\nabla \mathcal{L}(\mathbf{x}, \lambda) = \begin{bmatrix} \dfrac{\partial \mathcal{L}}{\partial \mathbf{x}} \\[0.8em] \dfrac{\partial \mathcal{L}}{\partial \lambda} \end{bmatrix} = \begin{bmatrix} \nabla f(\mathbf{x}) + \lambda \nabla h(\mathbf{x}) \\ h(\mathbf{x}) \end{bmatrix}$$
##### Why Setting $\nabla \mathcal{L}(\mathbf{x}, \lambda) = \mathbf{0}$ Works
In unconstrained optimisation, we find stationary points by setting the gradient equal to zero. Setting $\nabla \mathcal{L}(\mathbf{x}, \lambda) = \mathbf{0}$ enforces **two conditions simultaneously**:

| Row of $\nabla \mathcal{L} = \mathbf{0}$                    | Equation                                                           | What It Enforces                                                                                             |
| :---------------------------------------------------------- | :----------------------------------------------------------------- | :----------------------------------------------------------------------------------------------------------- |
| **Top row ($\partial / \partial \mathbf{x} = \mathbf{0}$)** | $\nabla f(\mathbf{x}) + \lambda \nabla h(\mathbf{x}) = \mathbf{0}$ | $\nabla f(\mathbf{x}) = -\lambda \nabla h(\mathbf{x})$: the gradients are **parallel** (tangency condition). |
| **Bottom row ($\partial / \partial \lambda = 0$)**          | $h(\mathbf{x}) = 0$                                                | The solution actually **lies on the constraint** (feasibility).                                              |
> **Key Takeaway:** Setting $\nabla \mathcal{L}(\mathbf{x}, \lambda) = \mathbf{0}$ is mathematically identical to matching perpendicular gradients on the constraint boundary (the sign on $\lambda$ just flips between $+\lambda$ and $-\lambda$, which doesn't matter since $\lambda \in \mathbb{R}$ can be positive or negative). Thus, solving the **unconstrained** stationary-point condition $\nabla \mathcal{L}(\mathbf{x}, \lambda) = \mathbf{0}$ gives the necessary optimality conditions for the original **constrained** problem.

---
# Lab
- 


---
# 3B1B
