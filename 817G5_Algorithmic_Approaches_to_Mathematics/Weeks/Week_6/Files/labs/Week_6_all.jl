### A Pluto.jl notebook ###
# v1.0.3

using Markdown
using InteractiveUtils

# This Pluto notebook uses @bind for interactivity. When running this notebook outside of Pluto, the following 'mock version' of @bind gives bound variables a default value (instead of an error).
macro bind(def, element)
    #! format: off
    return quote
        local iv = try Base.loaded_modules[Base.PkgId(Base.UUID("6e696c72-6542-2067-7265-42206c756150"), "AbstractPlutoDingetjes")].Bonds.initial_value catch; b -> missing; end
        local el = $(esc(element))
        global $(esc(def)) = Core.applicable(Base.get, el) ? Base.get(el) : iv(el)
        el
    end
    #! format: on
end

# ╔═╡ 4191d221-4934-42df-8261-a5482d415d5c
using PlutoTeachingTools, PlutoUI, Plots, LinearAlgebra, ForwardDiff, Symbolics

# ╔═╡ bae3dcd4-0191-4697-a03f-a4f292da8e5b
import Latexify

# ╔═╡ a82568f1-b244-4f09-b1f4-68927698aa5b
PlutoUI.TableOfContents()

# ╔═╡ 645bfd1d-a4eb-4fb5-beb2-5ebd9a98ae8d
md"""
$$\newcommand{\d}{\mathrm{d}}$$ 
""" #shorthand for the d in dfdx. 

# ╔═╡ f51bac94-8529-11ee-3d4a-73d41cfd24cb
md"""
# Differentiation and differential quantities
"""

# ╔═╡ bb1f8978-8cd0-41ac-a55e-5ceab6ad9a0d
question_box(md"""
**Derive the quotient rule**

*In lectures we talked about the product and chain rules for the derivative of the product/composition of functions. What about the quotient of functions, i.e. one divided by another?*

- Consider three scalar (i.e. $\mathbb{R} \to \mathbb{R}$) functions, $f,g,h$.

- Suppose that $h(x) = \frac{f(x)}{g(x)}$

- What is the derivative $\frac{\d h}{\d x}(x)$, as a function of $\frac{\d g}{\d x}(x)$ and $\frac{\d f}{\d x}(x)$?

See hint below if you like
""")

# ╔═╡ 2f8bfee3-7772-4246-9bf5-33c3185d7561
hint(md"""

1. Make your own function $j(x) = \frac{1}{g(x)}$. 
2. Find $\frac{\d j}{\d x}(x)$ in terms of $\frac{\d g}{\d x}(x)$ using the chain rule
3. Use the product rule to find $f(x) = g(x)j(x)$

""")

# ╔═╡ 82dbee20-87e9-4ce2-b3ef-016fcf0da80e
answer_box(md"""
I could write it out...but honestly, [this](https://www.khanacademy.org/math/ap-calculus-ab/ab-differentiation-2-new/ab-diff-2-optional/v/quotient-rule-from-product-rule) is better.
""") 

# ╔═╡ fcb66be6-82ad-47de-850c-baad2e0b5cdc
md"""
# Automatic and symbolic differentiation

- Skim [this link](https://juliadiff.org/) for a rundown of Julia approaches to differentiation
- I've loaded two packages at the top of the notebook. ForwardDiff, and Symbolics. They are for automatic and symbolic differentiation, respectively.

- This section is just showing you how they work. No questions, hooray!

"""

# ╔═╡ aabf300e-285c-4e0b-8cfb-0916a4a25747
md"""## Symbolics.jl :equation manipulation

- It's a package to do your algebra for you!
- See [here](https://docs.sciml.ai/Symbolics/stable/getting_started/). I won't show all the capabilities, just how to do a simple derivative
- A **unique** (not in Python) and **extremely useful** capability is the ability to turn a normal julia function into a symbolic function.
"""

# ╔═╡ 0f2f37e3-5a68-4349-8998-4c2d43e1dbac
@variables u, t, ww[1:5] #Symbolics.jl variables

# ww[1:5]: Uses array syntax inside the macro to generate a 5-element vector of distinct symbolic variables (ww[1], ww[2], ww[3], ww[4], ww[5]) all in one line.

# ╔═╡ 7b823ea9-45ea-42d1-a6cf-1a9f8a445fd4
ww[1] # a vector of symbolics

# ╔═╡ 5857cdf6-3cd4-44f6-bc04-7d8763a93571
z = sin(t) + (t^2)/log(t) # right click to copy the LaTeX code!

# ╔═╡ 02025b2f-bf54-4769-b370-2a8a483c7dcb
Dₜ = Differential(t) # the differential operator with respect to t!

# ╔═╡ 01c9eecb-dd50-4d74-a2e2-1800cb7055bb
Dₜ(z)

# ╔═╡ 6b14638b-4cca-4b78-98fd-9c7e68786beb
expand_derivatives(Dₜ(z)) #carries out the differentiation

# ╔═╡ e9254a01-063c-44ab-809a-519689979e2e
md"""
- you can simplify expressions as well: i've done this below. 
- complicated expressions like the derivative above can take a few seconds to simplify
"""

# ╔═╡ 9606603a-9692-4c35-b235-ce03a7c8a5d0
B = simplify.([t + t^2 + t + t^2  2t + 4t; -log(t) + log(t)     sin(t)])

# ╔═╡ c6ff05fc-cc66-4f46-b6ff-f573f9521ae6
md"""
### Turning a julia function into a symbolic function!

- useful if you want to symbolically manipulate them, e.g. calculating symbolic derivatives
"""

# ╔═╡ 8e211775-8d95-40e8-9158-4106b8dd0ff9
function julia_func(x)
	return x^3 + sin(x)
end

# ╔═╡ f7e96975-ebe0-4b38-b85e-95bd267ed60b
julia_func(t)

# ╔═╡ bf84b23f-e27c-416c-b250-3731675000ad
md"""
## ForwardDiff.jl: Forward-mode Automatic differentiation
(because there is reverse mode as well)

- Much quicker than symbolic differentiation, and works on large programs
- But no pretty symbolic representation
- Don't need to know how it works for basic usage
"""

# ╔═╡ f8bd7af4-e01a-4daf-8192-89856b6bd112
begin
	d_julia_func_dx(x) = ForwardDiff.derivative(julia_func, x)
	d_julia_func_dx(0) #derivative calculated! Easy!
end

# ╔═╡ 765b5bd0-178c-4212-9227-e40dd2ea99c2
md"""
# The finite difference operator

- This will help you conceptualise operators and graph derivatives through practically building them!

---
### Recap: The differential operator
- This maps functions to functions (see lecture) 
- the derivative of the function $f$ with respect to $x$.
$D_x(f) = \frac{\d f}{\d x}$ ( a function)

$D_x(f)(x)$ is that function, evalated at $x$: $\frac{\d f}{\d x}(x)$. So it's a number

Recall that 

$$\frac{\d f}{\d x}(x) = \lim_{\Delta x \to 0} \frac{f(x + \Delta x) - f(x)}{\Delta x}$$

---

- This limit is difficult to calculate in code....how would you pick a small enough $\Delta x$?

- The **finite difference operator** is an **approximation** of the true differential operator. Simply put, you choose a small but nonzero $\Delta x$.

- Let's build it!

"""

# ╔═╡ 34f232b4-35ee-4e27-86f5-fe396b588302
md"""

### Step 1: Building the differential operator

*Through a function that returns a function that returns a function*

- This will be an example of **functional programming**. There are no new concepts I want you to learn, and the code should make sense. It's just a style. Seeing different coding styles makes you a better coder. Functional styles of programming often lead to flexible, easy-to-modify, and concise code. 

The finite difference method uses the following approximation to approximate the derivative function:

$$\frac{\d f}{\d x}(x) \approx \frac{f(x + \Delta x) - f(x)}{\Delta x},$$

where $\Delta x$ is a 'small' number that the programmer should choose.

So we can write a *finite-difference* approximation of the differential operator:

$\tilde{D}_{\Delta x}(f) = f'_{\Delta x},$

where 

$$f'_{\Delta x}(x) = \frac{f(x + \Delta x) - f(x)}{\Delta x}$$

I've made a function that does this below: `return_fd_operator`. If you'd like to try for yourself, do the question below before looking at it!

"""

# ╔═╡ 9c1ac6bb-6786-4e72-be6c-8b5c6d18ba1e
question_box(md"""

**Optional**: 
(*alternatively look at (and understand) coded answer below*)

Code an approximate differential operator $$D_{\Delta x}: f \to \frac{\d f}{\d x}$$.

- It should accept functions.
- It should output a new function $\tilde{D}_{\Delta x}(f)$, for the programmer's choice of $\Delta x$, as defined above.

- If you do this, compare to the answer below once you're finished. I need the answer as I use it in the rest of the notebook.
""")

# ╔═╡ 89288dbc-b240-4fb3-bb98-1097fcc9276c
md"My answer (hidden, click eye to see, need it for further notebook stuff):"

# ╔═╡ de2ffdc5-7cb9-48c5-90ac-c5e6c06f5c2b
function return_fd_operator(Δx::Number) # this is the answer to the above question
	function D̃(f::Function)
		function dfdx(x)
			y = (f(x + Δx) - f(x))/(Δx)
			return y
		end
		return dfdx
	end
	return D̃
end

# ╔═╡ 319f2c35-1bed-42fe-8e97-25f0407cd7a3
md"""
### `return_fd_operator` function notes

1. Outer layer (return_fd_operator): Locks in the step size Δx.   
2. Middle layer (D̃): Locks in the function f you want to differentiate.   
3. Inner layer (dfdx): Takes a number x and actually runs the math. 

Wrapping the functions like this is purely systlistic and allows the functions to cascase, passing into one another. D̃() could have been extended to simply take the stepsize as an argument. 

The operator function D̃ permanently remembers that Δx = 0.01 - this is called a closure.

The operator also specifies that it needs to be passed a function. Again, this works similar to the outer layer, we are creating the infastructure of the total function to remember things. We now have a function which knows the step size and a given function. Alterntively, we could have passed these both to the inner player are args but this causes a function to bloat. 

Note, the "function" here doesn't need to be a true to form algeberic function, although it can be, it just means something that encodes x -> y. It may be the case that whatever that is black box and therefore the symbolic approach cannot touch it. 

The inner function dfdx() is what does the actual derivative calculations. 

---

"""

# ╔═╡ 892e2c20-5677-4e49-8a59-344f78752e85
@bind stepsize_magnitude Slider(10.0.^(-10:0), show_value=true, default = 0.01)

# ╔═╡ 3c42c321-8ea2-4c37-9fe1-46a46daeecbc
md"""

$(@bind stepsize_sign CheckBox(default=false)) Steps are positive
(they can also be negative)!

"""

# ╔═╡ b5414a2b-8699-437e-bc60-bd24bb7eee5c
if stepsize_sign
	stepsize = stepsize_magnitude
else
	stepsize = -stepsize_magnitude
end

# ╔═╡ fef0caed-50c9-40a5-92d9-69b9dbcc4ace
D̃ = return_fd_operator(stepsize) #input is our choice of Δx. 

# ╔═╡ 17aec22f-a4fc-40fc-a727-48d6e33656f9
md"""
- D takes in a function, and outputs its derivative function. We can evaluate this new derivative, as shown below:
"""

# ╔═╡ 9f0655de-7932-4907-ac0d-a30f6c2a47bc
D̃(x -> x^2)(3) 

# ╔═╡ db3a4a54-f24a-44f6-917e-d34e8bd59b9e
md"""
Taking the derivative with respect to $x$, and then evaluating that derivative at the point $x = 3$. 

"""

# ╔═╡ e3326197-3b05-46c3-99dd-f5e94d030215
# alt way to compose the functions
begin
	g = D̃(x -> x^2)
	g(3)
end

# ╔═╡ 73822d14-fc23-4eb9-a0e0-5abb7d89d106
# full chaining route
return_fd_operator(stepsize)(x -> x^2)(3)

# ╔═╡ bf981de3-d4d5-45ab-ac68-6602432cad43
md"""
### Step 2: pick a function, any function

- I've picked $$f(t) = \sin(t^3)$$ below. Feel free to change and experiment once you've gone through the workbook!
"""

# ╔═╡ 8e4f4d54-d6a1-4ffe-b120-ae7ca8ed8b7e
function f(t)
	return sin(t^3)
end

# ╔═╡ 20f471dd-efea-4be4-aee2-9bfcda972304
question_box(md"""
Fill in the formula for the `true_derivative_of_f` below by differentiation $\sin(t^3)$ by hand
""")

# ╔═╡ 1d6fca66-dedb-442d-b5a7-7ce66248b01a
answer_box(md"""
```julia
function true_derivative_of_f(t) 
	(3t^2)*(cos(t^3))
end
```
		   """)

# ╔═╡ cf84a880-fe11-4473-965c-4a6dc138fbe8
# function true_derivative_of_f(x)
# 	return 0
# end

function true_derivative_of_f(t) 
	(3t^2)*(cos(t^3))
end

# ╔═╡ 1699e41a-8bb0-47ee-bd7b-af620b28a74c
md"""
Now we'll calculate the symbolic derivative, using Symbolics.jl. It should be the same!
"""

# ╔═╡ 4b2fd84c-5b21-4bc8-8e72-660b53fab3c5
begin #symbolics to calculate derivative
	symbolic_deriv_of_f = expand_derivatives(Dₜ(f(t))) 
	paste_symbolic_deriv_of_f = latexify_md(symbolic_deriv_of_f)
end;

# ╔═╡ e49f7147-e96a-4c97-b029-51eeb43ecf2c
md"""
### Step 3: test it out!
"""

# ╔═╡ 391e303b-53ba-4656-ac0a-7b8d959d16f1
question_box(md"""
Compare your pen-and-paper calulated derivative to the finite difference and symbolic approximations below
""")

# ╔═╡ 89fb2b9d-cdfe-4292-96ac-923986f93142
D̃(f) ## this returns a function that is the approximate derivative. Try it:

# ╔═╡ bfb61371-183f-4305-be86-32a4c7068dbb
md"""

The value of $t$ to evaluate at is: $(@bind xx Slider(0:0.1:10, show_value=true, default=3))
"""

# ╔═╡ ca62f2a3-ee72-4d92-8c9f-27adcb5f613d
t

# ╔═╡ 9528a8f1-97b6-4583-af73-79345c3df3eb
md"""
The symbolic derivative, as calculated by Symbolics.jl, was 

 $(paste_symbolic_deriv_of_f)


 $t$ is  $(latexify_md(xx))

The derivatives, evaluated at $t$, are

Analytic (Pen-and-paper) derivative:
$(true_derivative_of_f(xx) |> latexify_md)


Symbolic derivative:
$(latexify_md(substitute(symbolic_deriv_of_f, t => xx)))


Finite difference derivative = $(latexify_md(D̃(f)(xx)))
"""

# ╔═╡ 10fbeea9-a00e-440a-8d12-2f75e9f2453f
md"""
Great! 

We can also plot the two graphs, and check they correspond:
"""

# ╔═╡ bdb1aca3-f641-48b4-9ef7-8508c9e58dfc
function plot_f_and_deriv(f, Δx)
	D = return_fd_operator(Δx)
	dfdx = D(f)
	xlims = (-20,20)
	# p = plot(f, -5,5, linewidth=4, title = "Function and finite difference derivative", label = "true function")
	p = plot() 
	plot!(p,dfdx, xlims..., linewidth=4, label = "finite difference derivative")
	plot!(p, true_derivative_of_f, xlims..., linewidth=2, linestyle=:dot, label="actual derivative")
end

# ╔═╡ dac80088-0121-4308-9216-791e4972add8
plot_f_and_deriv(f, stepsize) # CHANGE THE STEPSIZE SLIDER ABOVE AND SEE WHAT HAPPENS!

# ╔═╡ bdad7df7-c115-46c7-8158-db0b48b43d40
md"""
Concetually, the analytical, symbloic differentiation is gives the exact mathematical truth, whereas finite differences is always an approximation. This is why it is labelled "Actual". 

Because it manipulates algebraic symbols using exact calculus rules (product, chain, quotient rules), there is zero approximation error from step sizes. However, it can only be used when function can be written as a closed-form algebraic expression. It can also be extremely slow on massive formulas. 

Finite differences is always an approximation. Because it replaces the true limit ($\Delta x \to 0$) with a finite nudge ($\Delta x$), it will always differ slightly from the "actual derivative". 

Automatic Differentiation is "machine-precision exact". Even though it doesn't give you a pretty formula, it applies exact calculus rules to numbers step-by-step. It has no $\Delta x$ step-size error and works on huge, complex programs where Symbolics.jl would choke.

> Automatic Differentiation (AD) uses the exact same calculus rules as symbolic differentiation (product rule, quotient rule, chain rule), but instead of rearranging algebraic symbols into a formula, it applies those rules directly to actual numbers step-by-step as your program runs.
> - No formula bloat: It never builds a massive symbolic equation, so it runs fast even on huge programs and neural networks.
> - No $\Delta x$ approximation error: Because it uses exact calculus rules on the dual numbers at every elementary operation (+, *, /, sin), it gets the exact machine-precision answer—unlike finite differences.

"""

# ╔═╡ 23f2742f-f216-44d9-9695-4788a6acdeee
question_box(md""" 
- How well do the true and finite difference derivatives correspond? What happens if you decrease the stepsize slider a few boxes above?
""")

# ╔═╡ 94197945-8c09-49df-a317-26c248d85586
answer_box(md"""
The frequency of the cos wave gets faster and faster, and thus the derivative starts to change sign (positive to negative to positive) over really small intervals that are smaller than $\Delta x$. This makes the finite difference derivative go really wrong. If we decrease the stepsize by a few orders of magnitude, the problem corrects (at least over this range of x-values)
""")

# ╔═╡ 350825da-f559-474a-8a47-b6c3eca33f5d
md"""
### Approximation error

- We can see that our finite difference derivative was pretty accurate, but not perfect. 

- Mathematically, the smaller that $\Delta x$ is, the better the approximation will be. after all, the true derivative is the limit as $\Delta x \to 0$.

- Let's see if it's the same in code. I've coded an `error` function below that sums the squared error over a user-defined set of sample points. Make sure you understand the code.
"""

# ╔═╡ bf82fee4-5ced-4771-864b-5c4690676397
function error(f::Function, true_derivative::Function, Δx::Number, samplePoints::AbstractVector)

	D̃ = return_fd_operator(Δx)
	error_at_point(x) = (true_derivative_of_f(x) - D̃(f)(x))^2
	return sum(error_at_point, samplePoints)
end

# ╔═╡ 018cb2d8-a2ea-45f8-8036-202764632627
error(f, true_derivative_of_f, 0.001, 1:10)

# ╔═╡ 107e1ced-376b-4bc9-9743-62b25536f3a5
md"""
- Let's make some points that are spaced logarithmically, i.e. `1e-9, 1e-8, 1e-7`, etc.

- As always, life is easier if we make a small function that does what we want to do first:
"""

# ╔═╡ 66fe1ebe-c31f-4bc6-8c37-bb12783c2ca9
Δx_range(i) = (10^(i-1))*1e-11

# ╔═╡ 957c4276-795b-4df0-b09c-7df1aa7df5c1
Δxs = Δx_range.(1:9)

# ╔═╡ 8e1815e5-7317-48c8-885a-6eeb467c8000
md"""
- Now I want to graph error as $Δx$ varies across this range of value.
- I use a common trick below: I want to graph error as $Δx$ (the third input) is varied. So I make a new function that fixes the other inputs:
"""

# ╔═╡ 76989058-2b04-449d-b946-985e5bc2171c
chosen_error(Δx) = error(f, true_derivative_of_f, Δx, 1:10)

# ╔═╡ 6427ec36-e8af-4315-a431-b929f988cb6c
chosen_error.(Δxs)

# ╔═╡ 10f3eed2-bcd9-49fa-bd2b-27f216d8ef0b
plot(Δxs, chosen_error.(Δxs), xaxis = :log10, yaxis=:log10, linewidth=4, title = "error", label = "numerical error", xlabel = "Δx")

# ╔═╡ 8ad3689d-b337-4a38-ae5e-892a52d4fde7
md"""
> Mathematically, the secant line only equals the tangent line in the limit $\Delta x \to 0$. For larger step sizes, ignoring the curvature of $f(x)$ creates an approximation error proportional to $\Delta x$. As you decrease $\Delta x$, this error drops steadily downward along a straight line on a log-log plot.
> 
> Conversely, at lower step sizes, and therefore small numbers, floating-point round-off error influences results. Computers store standard 64-bit numbers (Float64) with only about 15 to 17 significant decimal digits of precision. When $\Delta x$ gets smaller than roughly $10^{-8}$ $f(x + \Delta x)$ and $f(x)$ become nearly identical—sharing their first 8+ digits. Subtracting two nearly equal numbers wipes out those leading matching digits, leaving mostly random trailing rounding noise in the numerator.
> 
> In pure textbook math, smaller $\Delta x$ is always better. On a real computer with finite floating-point precision, there is a "sweet spot" (typically around $\Delta x \approx 10^{-8}$ for forward differences) where truncation error and round-off error balance out. (Automatic Diff does not suffer from this!)
"""

# ╔═╡ 3e7953f9-1504-49d4-8489-566729894bb5


# ╔═╡ 936fd5cf-e687-45af-81de-e1111185f3ff
md"""
## Visualising tangent lines

- Enrico Caprioglio (former TA) made some very nice code for visualising differentiation. It's an extra file you can download from the week 6 notebook webpage

- It's completely optional, and contains no questions. Is it helpful? Yes for some, no for others I'd say!
"""

# ╔═╡ 58b6f92e-718c-41d6-8f46-bceed8965db1
md"""
# Optional Extension: multivariate finite differences

- *A multivariate function is one that has multiple inputs*
- *A vector-valued function has multiple outputs*

Watch the remaining 3blue1brown videos dealing with multivariable calculus before you attempt this section.

This section will help you understand how multivariate derivatives work. We are going to make our own (approximate) Jacobian (i.e. multivariate derivative) in code.


Remember that for scalar derivatives, we had :

$$\frac{\d f}{\d x}(x) \approx \frac{f(x + \Delta x) - f(x)}{\Delta x}.$$


Now we want are considering multivariate, vector-valued functions. So $x$ is a vector, and $f(x)$ is also a vector. We'll denote $f_i(x)$ as the $i^{th}$ entry of the output, and $x_j$ as the $j^{th}$ entry of the input.

The *Jacobian* (i.e. multidimensional derivative), is a bit intimidating...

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
Let's break it down:

- Each of these matrix entries is like a scalar derivative. It's the effect on the $i^{th}$ output if you apply a small perturbation to the $j^{th}$ input.
- In other words, lets take
$$e_j = [0,0,\dots, \Delta x, 0]$$, where the $\Delta x$ is at the $j^{th}$ entry. So, $x + e_j$ is a small perturbation to the $j^{th}$ input. Then

$$\frac{\mathrm{d f_i}}{\mathrm{d}x_j} = \lim_{\Delta x \to 0} \frac{f_i(x + e_j) - f_i(x)}{\Delta x}$$

Just like the scalar derivative!

Below, I've coded the multidimensional analogue of `return_fd_operator`. It outputs an approximate, finite-difference jacobian operator, with the user's choice of $\Delta x$.

**Challenge**: Don't look at what I did! Code up a finite difference Jacobian yourself. Compare it to mine. This might be useful in helping you figure out coding tricks.

"""

# ╔═╡ 0ce74f64-de3c-4047-b119-f737678b9c04
mf(x) = [x[1]^2 + sin(x[2]), x[3]*x[2], x[2]^3 + 1] # an example vector-valued multivariate function

# ╔═╡ af577ba7-c576-4ef5-96e0-763fd11ecfb7
md"""
Understanding the code below:

- It might help to copy paste the internal functions into their own code cells, and then explore what they do
"""

# ╔═╡ a5ce1aa1-6515-4393-aba2-3a61fe19a18f
function multivariate_fd_operator(Δx::Number)
	function perturbation(i,n)
		# Creates a vector of n zeros and puts Δx at index i
		pert = zeros(n)
		pert[i] = Δx
		return pert
	end

	function fd_of_column(f::Function, x, j)
		# Computes the finite-difference derivative of all outputs of f with respect to the single input x[j]
		# Result: A single column vector representing column j of the Jacobian:
		m = length(x)
		y = (f(x + perturbation(j,m)) - f(x))./Δx # this gives a vector of length f(x)
		return y
	end
	
	function D(f::Function)
		# Glues all columns into the full Jacobian matrix
		fd_Jacobian(x) = hcat((fd_of_column(f,x, j) for j in 1:length(x))...) 
		#hcat horizontally concatenates
		#... is the 'splatting' operator. In Python, this is *
		#overall hcat(iter...) concatenates the vectors returned by iter into a matrix, where each vector becomes a column of the matrix.
	end

	return D
	# Note, this is the return of the instantiation, hence anything passed to the init (e.g. init(passed)) routes to the inner function D. 
end

# ╔═╡ 49bb5218-ef2d-40e6-8fb5-a4513a81b46f
md"""
- Now we can make our differential operator! Let's call it J, to differentiate it from D that we used in the scalar case:
"""

# ╔═╡ cc59d1da-279a-4b92-bfb8-f8c871f705b5
J = multivariate_fd_operator(0.00001) # J is an approximate 'jacobian'

# ╔═╡ 7e88ebf1-4bf7-48f0-8ce1-d51ec780e574
x = [4,3,2] #or whatever

# ╔═╡ 948ba781-705d-4c3f-9a5f-6dd8ef43fac3
J(mf)(x)

# ╔═╡ 255f21ae-ae31-4e60-b7f9-3cb537c04d22
md"""
### Why is a Jacobian useful?

In the scalar case, we had :

$$\frac{\d f}{\d x}(x) \approx \frac{f(x + \Delta x) - f(x)}{\Delta x}.$$

Therefore, if $\Delta x$ is 'small', then

$$f(x + \Delta x) \approx f(x) + \Delta x \frac{\d f}{\d x}(x)$$ 

Obviously, if $\frac{\d f}{\d x}$ is positive, then $f(x + \Delta x)$ will be bigger than $f(x)$ if $\Delta x > 0$, and smaller if $\Delta x < 0$. Knowing the derivative is a (fairly useless) way of extrapolating the effect of $\Delta x$ on $f$.

This extrapolation becomes very useful in the multivariate case! I'll tell you why below, but it's quite abstract. I have explicit code demonstrating this below as well.

The same extrapolation gives:

$$f(x + v) \approx f(x) + \frac{\d f}{\d x}v$$.

- (if the magnitude of $v$, i.e. $\| v \|_2$, is small). 
- Here, $\frac{\d f}{\d x}$ is a matrix (the jacobian matrix defined above), and $v$ is a vector.

Suppose I wanted to find a (small $v$) such that $f(x + v) - f(x) \approx b$, where $b$ is some pre-specified, known, vector.

Then I can just solve the matrix equation: $$\frac{\d f}{\d x}v = b$$, to find an appropriate $v$!

Why would I do this? 



Suppose $x$ is a vector of weights of a massive neural network. $f$ is its loss function, i.e. a measure of its training error. $f$ has one output, so $\frac{\d f}{\d x}$ is a matrix with only one row (i.e. a vector). 

Then I can take $v \propto - \frac{\d f}{\d x}$, and $f(x+v) - f(x)$ should be smaller than $f(x)$, can you see why?

- In other words, I've changed the weights in a way that decreases the loss function! This is exactly how neural networks train. The only part I missed is how they efficiently calculate the jacobian $\frac{\d f}{\d x}$ (it's not finite differences!)

"""

# ╔═╡ 350affed-6a59-4481-94df-3a77f69053d8
v= 0.01*[2,3,4] # we choose an arbitrary, small v

# ╔═╡ e1e2b43b-a501-402f-be18-88a41de2bf6b
mf(x + v) - mf(x)

# ╔═╡ 241d7941-d8d1-4f41-b2e4-59ba8869c41a
md"""
- Look below: the jacobian is pretty good at telling us the difference $mf(x+v)-mf(x)$ above!
"""

# ╔═╡ 35588c2e-892f-4bb3-85a6-b13dca5e051f
J(mf)(x)*v

# ╔═╡ ccf239cf-a5e7-4d39-af6f-c6b4eca0d9d8
mf(x) + J(mf)(x)*v # same output! ish.

# ╔═╡ 337a0d8d-a563-40dd-95b0-69e8d89efbae
question_box(md"""
- Use linear algebra to find a vector `w` such that each component of `mf(x + w)` is smaller than `mf(x)` by an approximately equal amount. e.g.

`mf(x + w) - mf(x) ≈ [-0.1,-0.1,-0.1]`
""")

# ╔═╡ 02fee9d7-702f-4707-8c2c-6911813d179b


# ╔═╡ 76c81f9a-aa13-416f-92a6-3b79a024291e
J(mf)(x)*v

# ╔═╡ 61e959ee-9056-4077-bd4b-8489e5b9d87c
answer_box(md"""
1. In code: `mf(x + w) ≈ mf(x) + J(mf)(w)` if `norm(w,2)` (norm requires LinearAlgebra package) is small

(or in maths: $$f(x + w) \approx f(x) + \Big(\frac{\d f}{\d x}(x)\Big)w$$ if $\| w\|_2$ is small

So we want a $w$ such that `J(mf)(w) ≈ -0.001[1,1,1]`, i.e. all components of `mf(x)` are decreased about equally, and by a small amount) (I chose $0.001$ as an arbitrary coefficient to make it a 'small' amount)

Now `J(mf)(x)` is a matrix, so actually we are solving a matrix equation:

`J(mf)(x)(w) = -0.001[1,1,1]`

J(mf)(x) is nonsingular, so this will have an exact solution. We just need to find it:
""")

# ╔═╡ a61f4955-88e6-427e-8d60-8ee40e372f7b
w = -0.0001*(J(mf)(x) \ [1;1;1])

# ╔═╡ 96f06ce9-f24c-420d-9961-ef2993db56e0
mf(x+w) - mf(x)

# ╔═╡ cb9811e7-73d1-4d75-bc2a-0d3a93ef1346
md"""
## Extension challenge: derivatives by magic!

Numerical differentiation based on finite differences is good for understanding differentiation.

**It's terrible in real life**. It takes ages, and has the numerical error issues discussed earlier. 

Finite differences approximates the derivative. An alternative is to *differentiate the approximation* (*which approximation? the computer code approximating the true numerical function you want, e.g. $f(x)=\sin(x)$*)

- Watch the video below. It talks about the Babylonian algorithm: a cool recursive algorithm for computing square roots. 


"""

# ╔═╡ ef0e0745-ab01-4fed-b052-a36ebc234b8a
function Babylonian(x; N = 10) 
    t = (1+x)/2
    for i = 2:N; t=(t + x/t)/2  end    
    t
end

# ╔═╡ c9f6f0ef-6e51-4b86-a611-b903ed59ebf9
Babylonian(36)

# ╔═╡ 88aa86c8-684b-43c2-9287-268422fe494a
md"""

- Note that the algorithm only uses `+` and `/` (plus and divide). 


- See if you can implement Forward Mode Automatic Differentiation on these operations, to yield a way of efficiently and accurately differentiation the square root function.

- The following resource will greatly help you: [link](https://github.com/mitmath/18337/blob/master/lecture1/AutoDiff.ipynb)
	"""

# ╔═╡ 027c74ab-9369-4560-a688-e8cd0c1fab25
html"""
<iframe width="560" height="315" src="https://www.youtube.com/embed/vAp6nUMrKYg?si=gjefZR8GZUFyt1Dy" title="YouTube video player" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" allowfullscreen></iframe>
"""

# ╔═╡ c027859d-39e2-4d98-b9df-32957dc46c17
answer_box(md"""
The answer is in the link and the video
""")

# ╔═╡ 00000000-0000-0000-0000-000000000001
PLUTO_PROJECT_TOML_CONTENTS = """
[deps]
ForwardDiff = "f6369f11-7733-5829-9624-2563aa707210"
Latexify = "23fbe1c1-3f47-55db-b15f-69d7ec21a316"
LinearAlgebra = "37e2e46d-f89d-539d-b4ee-838fcccc9c8e"
Plots = "91a5bcdd-55d7-5caf-9e0b-520d859cae80"
PlutoTeachingTools = "661c6b06-c737-4d37-b85c-46df65de6f69"
PlutoUI = "7f904dfe-b85e-4ff6-b463-dae2292396a8"
Symbolics = "0c5d862f-8b57-4792-8d23-62f2024744c7"

[compat]
ForwardDiff = "~1.2.2"
Latexify = "~0.16.10"
Plots = "~1.41.1"
PlutoTeachingTools = "~0.4.6"
PlutoUI = "~0.7.73"
Symbolics = "~7.0.0"
"""

# ╔═╡ 00000000-0000-0000-0000-000000000002
PLUTO_MANIFEST_TOML_CONTENTS = """
# This file is machine-generated - editing it directly is not advised

julia_version = "1.13.2"
manifest_format = "2.1"
project_hash = "415aa311da83826dc94fa2965332d286d6e2f511"

[[deps.ADTypes]]
git-tree-sha1 = "27cecae79e5cc9935255f90c53bb831cc3c870d7"
registries = "General"
uuid = "47edcb42-4c32-4615-8424-f2b9edc5f35b"
version = "1.18.0"

    [deps.ADTypes.extensions]
    ADTypesChainRulesCoreExt = "ChainRulesCore"
    ADTypesConstructionBaseExt = "ConstructionBase"
    ADTypesEnzymeCoreExt = "EnzymeCore"

    [deps.ADTypes.weakdeps]
    ChainRulesCore = "d360d2e6-b24c-11e9-a2a3-2a2ae2dbcce4"
    ConstructionBase = "187b0558-2788-49d3-abe0-74a17ed4e7c9"
    EnzymeCore = "f151be2c-9106-41f4-ab19-57ee4f262869"

[[deps.AbstractPlutoDingetjes]]
deps = ["Pkg"]
git-tree-sha1 = "6e1d2a35f2f90a4bc7c2ed98079b2ba09c35b83a"
registries = "General"
uuid = "6e696c72-6542-2067-7265-42206c756150"
version = "1.3.2"

[[deps.AbstractTrees]]
git-tree-sha1 = "2d9c9a55f9c93e8887ad391fbae72f8ef55e1177"
registries = "General"
uuid = "1520ce14-60c1-5f80-bbc7-55ef81b5835c"
version = "0.4.5"

[[deps.Accessors]]
deps = ["CompositionsBase", "ConstructionBase", "Dates", "InverseFunctions", "MacroTools"]
git-tree-sha1 = "3b86719127f50670efe356bc11073d84b4ed7a5d"
registries = "General"
uuid = "7d9f7c33-5ae7-4f3b-8dc6-eff91059b697"
version = "0.1.42"

    [deps.Accessors.extensions]
    AxisKeysExt = "AxisKeys"
    IntervalSetsExt = "IntervalSets"
    LinearAlgebraExt = "LinearAlgebra"
    StaticArraysExt = "StaticArrays"
    StructArraysExt = "StructArrays"
    TestExt = "Test"
    UnitfulExt = "Unitful"

    [deps.Accessors.weakdeps]
    AxisKeys = "94b1ba4f-4ee9-5380-92f1-94cde586c3c5"
    IntervalSets = "8197267c-284f-5f27-9208-e0e47529a953"
    LinearAlgebra = "37e2e46d-f89d-539d-b4ee-838fcccc9c8e"
    StaticArrays = "90137ffa-7385-5640-81b9-e52037218182"
    StructArrays = "09ab397b-f2b6-538f-b94a-2f83cf4a842a"
    Test = "8dfed614-e22c-5e08-85e1-65c5234f0b40"
    Unitful = "1986cc42-f94f-5a68-af5c-568840ba703d"

[[deps.Adapt]]
deps = ["LinearAlgebra", "Requires"]
git-tree-sha1 = "7e35fca2bdfba44d797c53dfe63a51fabf39bfc0"
registries = "General"
uuid = "79e6a3ab-5dfb-504d-930d-738a2a938a0e"
version = "4.4.0"
weakdeps = ["SparseArrays", "StaticArrays"]

    [deps.Adapt.extensions]
    AdaptSparseArraysExt = "SparseArrays"
    AdaptStaticArraysExt = "StaticArrays"

[[deps.AliasTables]]
deps = ["PtrArrays", "Random"]
git-tree-sha1 = "9876e1e164b144ca45e9e3198d0b689cadfed9ff"
registries = "General"
uuid = "66dad0bd-aa9a-41b7-9441-69ab47430ed8"
version = "1.1.3"

[[deps.ArgTools]]
uuid = "0dad84c5-d112-42e6-8d28-ef12dabb789f"
version = "1.1.2"

[[deps.ArrayInterface]]
deps = ["Adapt", "LinearAlgebra"]
git-tree-sha1 = "d81ae5489e13bc03567d4fbbb06c546a5e53c857"
registries = "General"
uuid = "4fba245c-0d91-5ea0-9b3e-6abc04ee57a9"
version = "7.22.0"

    [deps.ArrayInterface.extensions]
    ArrayInterfaceBandedMatricesExt = "BandedMatrices"
    ArrayInterfaceBlockBandedMatricesExt = "BlockBandedMatrices"
    ArrayInterfaceCUDAExt = "CUDA"
    ArrayInterfaceCUDSSExt = ["CUDSS", "CUDA"]
    ArrayInterfaceChainRulesCoreExt = "ChainRulesCore"
    ArrayInterfaceChainRulesExt = "ChainRules"
    ArrayInterfaceGPUArraysCoreExt = "GPUArraysCore"
    ArrayInterfaceMetalExt = "Metal"
    ArrayInterfaceReverseDiffExt = "ReverseDiff"
    ArrayInterfaceSparseArraysExt = "SparseArrays"
    ArrayInterfaceStaticArraysCoreExt = "StaticArraysCore"
    ArrayInterfaceTrackerExt = "Tracker"

    [deps.ArrayInterface.weakdeps]
    BandedMatrices = "aae01518-5342-5314-be14-df237901396f"
    BlockBandedMatrices = "ffab5731-97b5-5995-9138-79e8c1846df0"
    CUDA = "052768ef-5323-5732-b1bb-66c8b64840ba"
    CUDSS = "45b445bb-4962-46a0-9369-b4df9d0f772e"
    ChainRules = "082447d4-558c-5d27-93f4-14fc19e9eca2"
    ChainRulesCore = "d360d2e6-b24c-11e9-a2a3-2a2ae2dbcce4"
    GPUArraysCore = "46192b85-c4d5-4398-a991-12ede77f4527"
    Metal = "dde4c033-4e86-420c-a63e-0dd931031962"
    ReverseDiff = "37e2e3b7-166d-5795-8a7a-e32c996b4267"
    SparseArrays = "2f01184e-e22b-5df5-ae63-d93ebab69eaf"
    StaticArraysCore = "1e83bf80-4336-4d27-bf5d-d5a4f845583c"
    Tracker = "9f7883ad-71c0-57eb-9f7f-b5c9e6d3789c"

[[deps.Artifacts]]
uuid = "56f22d72-fd6d-98f1-02f0-08ddc0907c33"
version = "1.11.0"

[[deps.Base64]]
uuid = "2a0f44e3-6c83-55bd-87e4-b1978d98bd5f"
version = "1.11.0"

[[deps.Bijections]]
git-tree-sha1 = "a2d308fcd4c2fb90e943cf9cd2fbfa9c32b69733"
registries = "General"
uuid = "e2ed5e7c-b2de-5872-ae92-c73ca462fb04"
version = "0.2.2"

[[deps.BitFlags]]
git-tree-sha1 = "0691e34b3bb8be9307330f88d1a3c3f25466c24d"
registries = "General"
uuid = "d1d4a3ce-64b1-5f1a-9ba4-7e7e69966f35"
version = "0.1.9"

[[deps.Bzip2_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "1b96ea4a01afe0ea4090c5c8039690672dd13f2e"
registries = "General"
uuid = "6e34b625-4abd-537c-b88f-471c36dfa7a0"
version = "1.0.9+0"

[[deps.Cairo_jll]]
deps = ["Artifacts", "Bzip2_jll", "CompilerSupportLibraries_jll", "Fontconfig_jll", "FreeType2_jll", "Glib_jll", "JLLWrappers", "LZO_jll", "Libdl", "Pixman_jll", "Xorg_libXext_jll", "Xorg_libXrender_jll", "Zlib_jll", "libpng_jll"]
git-tree-sha1 = "fde3bf89aead2e723284a8ff9cdf5b551ed700e8"
registries = "General"
uuid = "83423d85-b0ee-5818-9007-b63ccbeb887a"
version = "1.18.5+0"

[[deps.CodecZlib]]
deps = ["TranscodingStreams", "Zlib_jll"]
git-tree-sha1 = "962834c22b66e32aa10f7611c08c8ca4e20749a9"
registries = "General"
uuid = "944b1d66-785c-5afd-91f1-9de20f533193"
version = "0.7.8"

[[deps.ColorSchemes]]
deps = ["ColorTypes", "ColorVectorSpace", "Colors", "FixedPointNumbers", "PrecompileTools", "Random"]
git-tree-sha1 = "b0fd3f56fa442f81e0a47815c92245acfaaa4e34"
registries = "General"
uuid = "35d6a980-a343-548e-a6ea-1d62b119f2f4"
version = "3.31.0"

[[deps.ColorTypes]]
deps = ["FixedPointNumbers", "Random"]
git-tree-sha1 = "67e11ee83a43eb71ddc950302c53bf33f0690dfe"
registries = "General"
uuid = "3da002f7-5984-5a60-b8a6-cbb66c0b333f"
version = "0.12.1"
weakdeps = ["StyledStrings"]

    [deps.ColorTypes.extensions]
    StyledStringsExt = "StyledStrings"

[[deps.ColorVectorSpace]]
deps = ["ColorTypes", "FixedPointNumbers", "LinearAlgebra", "Requires", "Statistics", "TensorCore"]
git-tree-sha1 = "8b3b6f87ce8f65a2b4f857528fd8d70086cd72b1"
registries = "General"
uuid = "c3611d14-8923-5661-9e6a-0046d554d3a4"
version = "0.11.0"
weakdeps = ["SpecialFunctions"]

    [deps.ColorVectorSpace.extensions]
    SpecialFunctionsExt = "SpecialFunctions"

[[deps.Colors]]
deps = ["ColorTypes", "FixedPointNumbers", "Reexport"]
git-tree-sha1 = "37ea44092930b1811e666c3bc38065d7d87fcc74"
registries = "General"
uuid = "5ae59095-9a9b-59fe-a467-6f913c188581"
version = "0.13.1"

[[deps.Combinatorics]]
git-tree-sha1 = "08c8b6831dc00bfea825826be0bc8336fc369860"
registries = "General"
uuid = "861a8166-3701-5b0c-9a16-15d98fcdc6aa"
version = "1.0.2"

[[deps.CommonSubexpressions]]
deps = ["MacroTools"]
git-tree-sha1 = "cda2cfaebb4be89c9084adaca7dd7333369715c5"
registries = "General"
uuid = "bbf7d656-a473-5ed7-a52c-81e309532950"
version = "0.3.1"

[[deps.CommonWorldInvalidations]]
git-tree-sha1 = "ae52d1c52048455e85a387fbee9be553ec2b68d0"
registries = "General"
uuid = "f70d9fcc-98c5-4d4a-abd7-e4cdeebd8ca8"
version = "1.0.0"

[[deps.CompilerSupportLibraries_jll]]
deps = ["Artifacts", "Libdl"]
uuid = "e66e0078-7015-5450-92f7-15fbd957f2ae"
version = "1.5.5+2"

[[deps.CompositeTypes]]
git-tree-sha1 = "bce26c3dab336582805503bed209faab1c279768"
registries = "General"
uuid = "b152e2b5-7a66-4b01-a709-34e65c35f657"
version = "0.1.4"

[[deps.CompositionsBase]]
git-tree-sha1 = "802bb88cd69dfd1509f6670416bd4434015693ad"
registries = "General"
uuid = "a33af91c-f02d-484b-be07-31d278c5ca2b"
version = "0.1.2"
weakdeps = ["InverseFunctions"]

    [deps.CompositionsBase.extensions]
    CompositionsBaseInverseFunctionsExt = "InverseFunctions"

[[deps.ConcurrentUtilities]]
deps = ["Serialization", "Sockets"]
git-tree-sha1 = "d9d26935a0bcffc87d2613ce14c527c99fc543fd"
registries = "General"
uuid = "f0e56b4a-5159-44fe-b623-3e5288b988bb"
version = "2.5.0"

[[deps.ConstructionBase]]
git-tree-sha1 = "b4b092499347b18a015186eae3042f72267106cb"
registries = "General"
uuid = "187b0558-2788-49d3-abe0-74a17ed4e7c9"
version = "1.6.0"
weakdeps = ["IntervalSets", "LinearAlgebra", "StaticArrays"]

    [deps.ConstructionBase.extensions]
    ConstructionBaseIntervalSetsExt = "IntervalSets"
    ConstructionBaseLinearAlgebraExt = "LinearAlgebra"
    ConstructionBaseStaticArraysExt = "StaticArrays"

[[deps.Contour]]
git-tree-sha1 = "439e35b0b36e2e5881738abc8857bd92ad6ff9a8"
registries = "General"
uuid = "d38c429a-6771-53c6-b99e-75d170b6e991"
version = "0.6.3"

[[deps.DataAPI]]
git-tree-sha1 = "abe83f3a2f1b857aac70ef8b269080af17764bbe"
registries = "General"
uuid = "9a962f9c-6df0-11e9-0e5d-c546b8b5ee8a"
version = "1.16.0"

[[deps.DataStructures]]
deps = ["OrderedCollections"]
git-tree-sha1 = "e357641bb3e0638d353c4b29ea0e40ea644066a6"
registries = "General"
uuid = "864edb3b-99cc-5e75-8d2d-829cb0a9cfe8"
version = "0.19.3"

[[deps.Dates]]
deps = ["Printf"]
uuid = "ade2ca70-3891-5945-98fb-dc099432e06a"
version = "1.11.0"

[[deps.Dbus_jll]]
deps = ["Artifacts", "Expat_jll", "JLLWrappers", "Libdl"]
git-tree-sha1 = "473e9afc9cf30814eb67ffa5f2db7df82c3ad9fd"
registries = "General"
uuid = "ee1fde0b-3d02-5ea6-8484-8dfef6360eab"
version = "1.16.2+0"

[[deps.DelimitedFiles]]
deps = ["Mmap"]
git-tree-sha1 = "9e2f36d3c96a820c678f2f1f1782582fcf685bae"
registries = "General"
uuid = "8bb1440f-4735-579b-a4ab-409b98df4dab"
version = "1.9.1"

[[deps.DiffResults]]
deps = ["StaticArraysCore"]
git-tree-sha1 = "782dd5f4561f5d267313f23853baaaa4c52ea621"
registries = "General"
uuid = "163ba53b-c6d8-5494-b064-1a9d43ac40c5"
version = "1.1.0"

[[deps.DiffRules]]
deps = ["IrrationalConstants", "LogExpFunctions", "NaNMath", "Random", "SpecialFunctions"]
git-tree-sha1 = "23163d55f885173722d1e4cf0f6110cdbaf7e272"
registries = "General"
uuid = "b552c78f-8df3-52c6-915a-8e097449b14b"
version = "1.15.1"

[[deps.DocStringExtensions]]
git-tree-sha1 = "7442a5dfe1ebb773c29cc2962a8980f47221d76c"
registries = "General"
uuid = "ffbed154-4ef7-542d-bbb7-c09d3a79fcae"
version = "0.9.5"

[[deps.DomainSets]]
deps = ["CompositeTypes", "IntervalSets", "LinearAlgebra", "StaticArrays"]
git-tree-sha1 = "c249d86e97a7e8398ce2068dce4c078a1c3464de"
registries = "General"
uuid = "5b8099bc-c8ec-5219-889f-1d9e522a28bf"
version = "0.7.16"

    [deps.DomainSets.extensions]
    DomainSetsMakieExt = "Makie"
    DomainSetsRandomExt = "Random"

    [deps.DomainSets.weakdeps]
    Makie = "ee78f7c6-11fb-53f2-987a-cfe4a2b5a57a"
    Random = "9a3f8284-a2c9-5f02-9a11-845980a1fd5c"

[[deps.Downloads]]
deps = ["ArgTools", "FileWatching", "LibCURL", "NetworkOptions"]
uuid = "f43a241f-c20a-4ad4-852c-f6b1247861c6"
version = "1.7.0"

[[deps.DynamicPolynomials]]
deps = ["Future", "LinearAlgebra", "MultivariatePolynomials", "MutableArithmetics", "Reexport", "Test"]
git-tree-sha1 = "3f50fa86c968fc1a9e006c07b6bc40ccbb1b704d"
registries = "General"
uuid = "7c1d4256-1411-5781-91ec-d7bc3513ac07"
version = "0.6.4"

[[deps.EnumX]]
git-tree-sha1 = "bddad79635af6aec424f53ed8aad5d7555dc6f00"
registries = "General"
uuid = "4e289a0a-7415-4d19-859d-a7e5c4648b56"
version = "1.0.5"

[[deps.EpollShim_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "8a4be429317c42cfae6a7fc03c31bad1970c310d"
registries = "General"
uuid = "2702e6a9-849d-5ed8-8c21-79e8b8f9ee43"
version = "0.0.20230411+1"

[[deps.ExceptionUnwrapping]]
deps = ["Test"]
git-tree-sha1 = "d36f682e590a83d63d1c7dbd287573764682d12a"
registries = "General"
uuid = "460bff9d-24e4-43bc-9d9f-a8973cb893f4"
version = "0.1.11"

[[deps.Expat_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "27af30de8b5445644e8ffe3bcb0d72049c089cf1"
registries = "General"
uuid = "2e619515-83b5-522b-bb60-26c02a35a201"
version = "2.7.3+0"

[[deps.ExprTools]]
git-tree-sha1 = "27415f162e6028e81c72b82ef756bf321213b6ec"
registries = "General"
uuid = "e2ba6199-217a-4e67-a87a-7c52f15ade04"
version = "0.1.10"

[[deps.ExproniconLite]]
git-tree-sha1 = "c13f0b150373771b0fdc1713c97860f8df12e6c2"
registries = "General"
uuid = "55351af7-c7e9-48d6-89ff-24e801d99491"
version = "0.10.14"

[[deps.FFMPEG]]
deps = ["FFMPEG_jll"]
git-tree-sha1 = "95ecf07c2eea562b5adbd0696af6db62c0f52560"
registries = "General"
uuid = "c87230d0-a227-11e9-1b43-d7ebe4e7570a"
version = "0.4.5"

[[deps.FFMPEG_jll]]
deps = ["Artifacts", "Bzip2_jll", "FreeType2_jll", "FriBidi_jll", "JLLWrappers", "LAME_jll", "Libdl", "Ogg_jll", "OpenSSL_jll", "Opus_jll", "PCRE2_jll", "Zlib_jll", "libaom_jll", "libass_jll", "libfdk_aac_jll", "libvorbis_jll", "x264_jll", "x265_jll"]
git-tree-sha1 = "ccc81ba5e42497f4e76553a5545665eed577a663"
registries = "General"
uuid = "b22a6f82-2f65-5046-a5b2-351ab43fb4e5"
version = "8.0.0+0"

[[deps.FileWatching]]
uuid = "7b1f6079-737a-58dc-b8bc-7a2ca5c1b5ee"
version = "1.11.0"

[[deps.FixedPointNumbers]]
deps = ["Statistics"]
git-tree-sha1 = "05882d6995ae5c12bb5f36dd2ed3f61c98cbb172"
registries = "General"
uuid = "53c48c17-4a7d-5ca2-90c5-79b7896eea93"
version = "0.8.5"

[[deps.Fontconfig_jll]]
deps = ["Artifacts", "Bzip2_jll", "Expat_jll", "FreeType2_jll", "JLLWrappers", "Libdl", "Libuuid_jll", "Zlib_jll"]
git-tree-sha1 = "f85dac9a96a01087df6e3a749840015a0ca3817d"
registries = "General"
uuid = "a3f928ae-7b40-5064-980b-68af3947d34b"
version = "2.17.1+0"

[[deps.Format]]
git-tree-sha1 = "9c68794ef81b08086aeb32eeaf33531668d5f5fc"
registries = "General"
uuid = "1fa38f19-a742-5d3f-a2b9-30dd87b9d5f8"
version = "1.3.7"

[[deps.ForwardDiff]]
deps = ["CommonSubexpressions", "DiffResults", "DiffRules", "LinearAlgebra", "LogExpFunctions", "NaNMath", "Preferences", "Printf", "Random", "SpecialFunctions"]
git-tree-sha1 = "ba6ce081425d0afb2bedd00d9884464f764a9225"
registries = "General"
uuid = "f6369f11-7733-5829-9624-2563aa707210"
version = "1.2.2"
weakdeps = ["StaticArrays"]

    [deps.ForwardDiff.extensions]
    ForwardDiffStaticArraysExt = "StaticArrays"

[[deps.FreeType2_jll]]
deps = ["Artifacts", "Bzip2_jll", "JLLWrappers", "Libdl", "Zlib_jll"]
git-tree-sha1 = "2c5512e11c791d1baed2049c5652441b28fc6a31"
registries = "General"
uuid = "d7e528f0-a631-5988-bf34-fe36492bcfd7"
version = "2.13.4+0"

[[deps.FriBidi_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "7a214fdac5ed5f59a22c2d9a885a16da1c74bbc7"
registries = "General"
uuid = "559328eb-81f9-559d-9380-de523a88c83c"
version = "1.0.17+0"

[[deps.Future]]
deps = ["Random"]
uuid = "9fa8497b-333b-5362-9e8d-4d0656e87820"
version = "1.11.0"

[[deps.GLFW_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Libglvnd_jll", "Xorg_libXcursor_jll", "Xorg_libXi_jll", "Xorg_libXinerama_jll", "Xorg_libXrandr_jll", "libdecor_jll", "xkbcommon_jll"]
git-tree-sha1 = "fcb0584ff34e25155876418979d4c8971243bb89"
registries = "General"
uuid = "0656b61e-2033-5cc2-a64a-77c0f6c09b89"
version = "3.4.0+2"

[[deps.GR]]
deps = ["Artifacts", "Base64", "DelimitedFiles", "Downloads", "GR_jll", "HTTP", "JSON", "Libdl", "LinearAlgebra", "Preferences", "Printf", "Qt6Wayland_jll", "Random", "Serialization", "Sockets", "TOML", "Tar", "Test", "p7zip_jll"]
git-tree-sha1 = "f52c27dd921390146624f3aab95f4e8614ad6531"
registries = "General"
uuid = "28b8d3ca-fb5f-59d9-8090-bfdbd6d07a71"
version = "0.73.18"

[[deps.GR_jll]]
deps = ["Artifacts", "Bzip2_jll", "Cairo_jll", "FFMPEG_jll", "Fontconfig_jll", "FreeType2_jll", "GLFW_jll", "JLLWrappers", "JpegTurbo_jll", "Libdl", "Libtiff_jll", "Pixman_jll", "Qt6Base_jll", "Zlib_jll", "libpng_jll"]
git-tree-sha1 = "4b0406b866ea9fdbaf1148bc9c0b887e59f9af68"
registries = "General"
uuid = "d2c73de3-f751-5644-a686-071e5b155ba9"
version = "0.73.18+0"

[[deps.GettextRuntime_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "JLLWrappers", "Libdl", "Libiconv_jll"]
git-tree-sha1 = "45288942190db7c5f760f59c04495064eedf9340"
registries = "General"
uuid = "b0724c58-0f36-5564-988d-3bb0596ebc4a"
version = "0.22.4+0"

[[deps.Ghostscript_jll]]
deps = ["Artifacts", "JLLWrappers", "JpegTurbo_jll", "Libdl", "Zlib_jll"]
git-tree-sha1 = "38044a04637976140074d0b0621c1edf0eb531fd"
registries = "General"
uuid = "61579ee1-b43e-5ca0-a5da-69d92c66a64b"
version = "9.55.1+0"

[[deps.Glib_jll]]
deps = ["Artifacts", "GettextRuntime_jll", "JLLWrappers", "Libdl", "Libffi_jll", "Libiconv_jll", "Libmount_jll", "PCRE2_jll", "Zlib_jll"]
git-tree-sha1 = "50c11ffab2a3d50192a228c313f05b5b5dc5acb2"
registries = "General"
uuid = "7746bdde-850d-59dc-9ae8-88ece973131d"
version = "2.86.0+0"

[[deps.Graphite2_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "8a6dbda1fd736d60cc477d99f2e7a042acfa46e8"
registries = "General"
uuid = "3b182d85-2403-5c21-9c21-1e1f0cc25472"
version = "1.3.15+0"

[[deps.Grisu]]
git-tree-sha1 = "53bb909d1151e57e2484c3d1b53e19552b887fb2"
registries = "General"
uuid = "42e2da0e-8278-4e71-bc24-59509adca0fe"
version = "1.0.2"

[[deps.HTTP]]
deps = ["Base64", "CodecZlib", "ConcurrentUtilities", "Dates", "ExceptionUnwrapping", "Logging", "LoggingExtras", "MbedTLS", "NetworkOptions", "OpenSSL", "PrecompileTools", "Random", "SimpleBufferStream", "Sockets", "URIs", "UUIDs"]
git-tree-sha1 = "5e6fe50ae7f23d171f44e311c2960294aaa0beb5"
registries = "General"
uuid = "cd3eb016-35fb-5094-929b-558a96fad6f3"
version = "1.10.19"

[[deps.HarfBuzz_jll]]
deps = ["Artifacts", "Cairo_jll", "Fontconfig_jll", "FreeType2_jll", "Glib_jll", "Graphite2_jll", "JLLWrappers", "Libdl", "Libffi_jll"]
git-tree-sha1 = "f923f9a774fcf3f5cb761bfa43aeadd689714813"
registries = "General"
uuid = "2e76f6c2-a576-52d4-95c1-20adfe4de566"
version = "8.5.1+0"

[[deps.Hyperscript]]
deps = ["Test"]
git-tree-sha1 = "179267cfa5e712760cd43dcae385d7ea90cc25a4"
registries = "General"
uuid = "47d2ed2b-36de-50cf-bf87-49c2cf4b8b91"
version = "0.0.5"

[[deps.HypertextLiteral]]
deps = ["Tricks"]
git-tree-sha1 = "7134810b1afce04bbc1045ca1985fbe81ce17653"
registries = "General"
uuid = "ac1192a8-f4b3-4bfe-ba22-af5b92cd3ab2"
version = "0.9.5"

[[deps.IOCapture]]
deps = ["Logging", "Random"]
git-tree-sha1 = "0ee181ec08df7d7c911901ea38baf16f755114dc"
registries = "General"
uuid = "b5f81e59-6552-4d32-b1f0-c071b021bf89"
version = "1.0.0"

[[deps.IntegerMathUtils]]
git-tree-sha1 = "4c1acff2dc6b6967e7e750633c50bc3b8d83e617"
registries = "General"
uuid = "18e54dd8-cb9d-406c-a71d-865a43cbb235"
version = "0.1.3"

[[deps.InteractiveUtils]]
deps = ["Markdown"]
uuid = "b77e0a4c-d291-57a0-90e8-8db25a27a240"
version = "1.11.0"

[[deps.IntervalSets]]
git-tree-sha1 = "03b4f40b4987baa6a653a21f6f33f902af6255f3"
registries = "General"
uuid = "8197267c-284f-5f27-9208-e0e47529a953"
version = "0.7.12"
weakdeps = ["Printf", "Random", "RecipesBase", "Statistics"]

    [deps.IntervalSets.extensions]
    IntervalSetsPrintfExt = "Printf"
    IntervalSetsRandomExt = "Random"
    IntervalSetsRecipesBaseExt = "RecipesBase"
    IntervalSetsStatisticsExt = "Statistics"

[[deps.InverseFunctions]]
git-tree-sha1 = "a779299d77cd080bf77b97535acecd73e1c5e5cb"
registries = "General"
uuid = "3587e190-3f89-42d0-90ee-14403ec27112"
version = "0.1.17"
weakdeps = ["Dates", "Test"]

    [deps.InverseFunctions.extensions]
    InverseFunctionsDatesExt = "Dates"
    InverseFunctionsTestExt = "Test"

[[deps.IrrationalConstants]]
git-tree-sha1 = "b2d91fe939cae05960e760110b328288867b5758"
registries = "General"
uuid = "92d709cd-6900-40b7-9082-c6be49f344b6"
version = "0.2.6"

[[deps.JLFzf]]
deps = ["REPL", "Random", "fzf_jll"]
git-tree-sha1 = "82f7acdc599b65e0f8ccd270ffa1467c21cb647b"
registries = "General"
uuid = "1019f520-868f-41f5-a6de-eb00f4b6a39c"
version = "0.1.11"

[[deps.JLLWrappers]]
deps = ["Artifacts", "Preferences"]
git-tree-sha1 = "0533e564aae234aff59ab625543145446d8b6ec2"
registries = "General"
uuid = "692b3bcd-3c85-4b1f-b108-f13ce0eb3210"
version = "1.7.1"

[[deps.JSON]]
deps = ["Dates", "Mmap", "Parsers", "Unicode"]
git-tree-sha1 = "31e996f0a15c7b280ba9f76636b3ff9e2ae58c9a"
registries = "General"
uuid = "682c06a0-de6a-54ab-a142-c8b1cf79cde6"
version = "0.21.4"

[[deps.Jieko]]
deps = ["ExproniconLite"]
git-tree-sha1 = "2f05ed29618da60c06a87e9c033982d4f71d0b6c"
registries = "General"
uuid = "ae98c720-c025-4a4a-838c-29b094483192"
version = "0.2.1"

[[deps.JpegTurbo_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "4255f0032eafd6451d707a51d5f0248b8a165e4d"
registries = "General"
uuid = "aacddb02-875f-59d6-b918-886e6ef4fbf8"
version = "3.1.3+0"

[[deps.JuliaSyntaxHighlighting]]
deps = ["StyledStrings"]
uuid = "ac6e5ff7-fb65-4e79-a425-ec3bc9c03011"
version = "1.12.0"

[[deps.LAME_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "059aabebaa7c82ccb853dd4a0ee9d17796f7e1bc"
registries = "General"
uuid = "c1c5ebd0-6772-5130-a774-d5fcae4a789d"
version = "3.100.3+0"

[[deps.LERC_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "aaafe88dccbd957a8d82f7d05be9b69172e0cee3"
registries = "General"
uuid = "88015f11-f218-50d7-93a8-a6af411a945d"
version = "4.0.1+0"

[[deps.LLVMOpenMP_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "eb62a3deb62fc6d8822c0c4bef73e4412419c5d8"
registries = "General"
uuid = "1d63c593-3942-5779-bab2-d838dc0a180e"
version = "18.1.8+0"

[[deps.LZO_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "1c602b1127f4751facb671441ca72715cc95938a"
registries = "General"
uuid = "dd4b983a-f0e5-5f8d-a1b7-129d4a5fb1ac"
version = "2.10.3+0"

[[deps.LaTeXStrings]]
git-tree-sha1 = "dda21b8cbd6a6c40d9d02a73230f9d70fed6918c"
registries = "General"
uuid = "b964fa9f-0449-5b57-a5c2-d3ea65f4040f"
version = "1.4.0"

[[deps.Latexify]]
deps = ["Format", "Ghostscript_jll", "InteractiveUtils", "LaTeXStrings", "MacroTools", "Markdown", "OrderedCollections", "Requires"]
git-tree-sha1 = "44f93c47f9cd6c7e431f2f2091fcba8f01cd7e8f"
registries = "General"
uuid = "23fbe1c1-3f47-55db-b15f-69d7ec21a316"
version = "0.16.10"

    [deps.Latexify.extensions]
    DataFramesExt = "DataFrames"
    SparseArraysExt = "SparseArrays"
    SymEngineExt = "SymEngine"
    TectonicExt = "tectonic_jll"

    [deps.Latexify.weakdeps]
    DataFrames = "a93c6f00-e57d-5684-b7b6-d8193f3e46c0"
    SparseArrays = "2f01184e-e22b-5df5-ae63-d93ebab69eaf"
    SymEngine = "123dc426-2d89-5057-bbad-38513e3affd8"
    tectonic_jll = "d7dd28d6-a5e6-559c-9131-7eb760cdacc5"

[[deps.LibCURL]]
deps = ["LibCURL_jll", "MozillaCACerts_jll"]
uuid = "b27032c2-a3e7-50c8-80cd-2d36dbcbfd21"
version = "1.0.0"

[[deps.LibCURL_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "LibSSH2_jll", "Libdl", "OpenSSL_jll", "Zlib_jll", "Zstd_jll", "nghttp2_jll"]
uuid = "deac9b47-8bc7-5906-a0fe-35ac56dc84c0"
version = "8.22.0+0"

[[deps.LibGit2]]
deps = ["LibGit2_jll", "NetworkOptions", "Printf", "SHA"]
uuid = "76f85450-5226-5b5a-8eaa-529ad045b433"
version = "1.11.0"

[[deps.LibGit2_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "LibSSH2_jll", "Libdl", "OpenSSL_jll", "PCRE2_jll", "Zlib_jll"]
uuid = "e37daf67-58a4-590a-8e99-b0245dd2ffc5"
version = "1.9.7+0"

[[deps.LibSSH2_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "Libdl", "OpenSSL_jll", "Zlib_jll"]
uuid = "29816b5a-b9ab-546f-933c-edad1886dfa8"
version = "1.11.104+0"

[[deps.Libdl]]
uuid = "8f399da3-3557-5675-b5ff-fb832c97cbdb"
version = "1.11.0"

[[deps.Libffi_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "c8da7e6a91781c41a863611c7e966098d783c57a"
registries = "General"
uuid = "e9f186c6-92d2-5b65-8a66-fee21dc1b490"
version = "3.4.7+0"

[[deps.Libglvnd_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_libX11_jll", "Xorg_libXext_jll"]
git-tree-sha1 = "d36c21b9e7c172a44a10484125024495e2625ac0"
registries = "General"
uuid = "7e76a0d4-f3c7-5321-8279-8d96eeed0f29"
version = "1.7.1+1"

[[deps.Libiconv_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "be484f5c92fad0bd8acfef35fe017900b0b73809"
registries = "General"
uuid = "94ce4f54-9a6c-5748-9c1c-f9c7231a4531"
version = "1.18.0+0"

[[deps.Libmount_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "3acf07f130a76f87c041cfb2ff7d7284ca67b072"
registries = "General"
uuid = "4b2f31a3-9ecc-558c-b454-b3730dcb73e9"
version = "2.41.2+0"

[[deps.Libtiff_jll]]
deps = ["Artifacts", "JLLWrappers", "JpegTurbo_jll", "LERC_jll", "Libdl", "XZ_jll", "Zlib_jll", "Zstd_jll"]
git-tree-sha1 = "f04133fe05eff1667d2054c53d59f9122383fe05"
registries = "General"
uuid = "89763e89-9b03-5906-acba-b20f662cd828"
version = "4.7.2+0"

[[deps.Libuuid_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "2a7a12fc0a4e7fb773450d17975322aa77142106"
registries = "General"
uuid = "38a345b3-de98-5d2b-a5d3-14cd9215e700"
version = "2.41.2+0"

[[deps.LinearAlgebra]]
deps = ["Libdl", "OpenBLAS_jll", "libblastrampoline_jll"]
uuid = "37e2e46d-f89d-539d-b4ee-838fcccc9c8e"
version = "1.13.0"

[[deps.LogExpFunctions]]
deps = ["DocStringExtensions", "IrrationalConstants", "LinearAlgebra"]
git-tree-sha1 = "13ca9e2586b89836fd20cccf56e57e2b9ae7f38f"
registries = "General"
uuid = "2ab3a3ac-af41-5b50-aa03-7779005ae688"
version = "0.3.29"

    [deps.LogExpFunctions.extensions]
    LogExpFunctionsChainRulesCoreExt = "ChainRulesCore"
    LogExpFunctionsChangesOfVariablesExt = "ChangesOfVariables"
    LogExpFunctionsInverseFunctionsExt = "InverseFunctions"

    [deps.LogExpFunctions.weakdeps]
    ChainRulesCore = "d360d2e6-b24c-11e9-a2a3-2a2ae2dbcce4"
    ChangesOfVariables = "9e997f8a-9a97-42d5-a9f1-ce6bfc15e2c0"
    InverseFunctions = "3587e190-3f89-42d0-90ee-14403ec27112"

[[deps.Logging]]
uuid = "56ddb016-857b-54e1-b83d-db4d58db5568"
version = "1.11.0"

[[deps.LoggingExtras]]
deps = ["Dates", "Logging"]
git-tree-sha1 = "f00544d95982ea270145636c181ceda21c4e2575"
registries = "General"
uuid = "e6f89c97-d47a-5376-807f-9c37f3926c36"
version = "1.2.0"

[[deps.MIMEs]]
git-tree-sha1 = "c64d943587f7187e751162b3b84445bbbd79f691"
registries = "General"
uuid = "6c6e2e6c-3030-632d-7369-2d6c69616d65"
version = "1.1.0"

[[deps.MacroTools]]
git-tree-sha1 = "1e0228a030642014fe5cfe68c2c0a818f9e3f522"
registries = "General"
uuid = "1914dd2f-81c6-5fcd-8719-6d5c9610ff09"
version = "0.5.16"

[[deps.Markdown]]
deps = ["Base64", "JuliaSyntaxHighlighting", "StyledStrings"]
uuid = "d6f4376e-aef5-505a-96c1-9c027394607a"
version = "1.11.0"

[[deps.MbedTLS]]
deps = ["Dates", "MbedTLS_jll", "MozillaCACerts_jll", "NetworkOptions", "Random", "Sockets"]
git-tree-sha1 = "c067a280ddc25f196b5e7df3877c6b226d390aaf"
registries = "General"
uuid = "739be429-bea8-5141-9913-cc70e7f3736d"
version = "1.1.9"

[[deps.MbedTLS_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "3cce3511ca2c6f87b19c34ffc623417ed2798cbd"
registries = "General"
uuid = "c8ffd9c3-330d-5841-b78e-0817d7145fa1"
version = "2.28.10+0"

[[deps.Measures]]
git-tree-sha1 = "b513cedd20d9c914783d8ad83d08120702bf2c77"
registries = "General"
uuid = "442fdcdd-2543-5da2-b0f3-8c86c306513e"
version = "0.3.3"

[[deps.Missings]]
deps = ["DataAPI"]
git-tree-sha1 = "ec4f7fbeab05d7747bdf98eb74d130a2a2ed298d"
registries = "General"
uuid = "e1d29d7a-bbdc-5cf2-9ac0-f12de2c33e28"
version = "1.2.0"

[[deps.Mmap]]
uuid = "a63ad114-7e13-5084-954f-fe012c677804"
version = "1.11.0"

[[deps.Moshi]]
deps = ["ExproniconLite", "Jieko"]
git-tree-sha1 = "53f817d3e84537d84545e0ad749e483412dd6b2a"
registries = "General"
uuid = "2e0e35c7-a2e4-4343-998d-7ef72827ed2d"
version = "0.3.7"

[[deps.MozillaCACerts_jll]]
uuid = "14a3606d-f60d-562e-9121-12d972cd8159"
version = "2026.8.13"

[[deps.MultivariatePolynomials]]
deps = ["DataStructures", "LinearAlgebra", "MutableArithmetics"]
git-tree-sha1 = "d38b8653b1cdfac5a7da3b819c0a8d6024f9a18c"
registries = "General"
uuid = "102ac46a-7ee4-5c85-9060-abc95bfdeaa3"
version = "0.5.13"

    [deps.MultivariatePolynomials.extensions]
    MultivariatePolynomialsChainRulesCoreExt = "ChainRulesCore"

    [deps.MultivariatePolynomials.weakdeps]
    ChainRulesCore = "d360d2e6-b24c-11e9-a2a3-2a2ae2dbcce4"

[[deps.MutableArithmetics]]
deps = ["LinearAlgebra", "SparseArrays", "Test"]
git-tree-sha1 = "22df8573f8e7c593ac205455ca088989d0a2c7a0"
registries = "General"
uuid = "d8a4904e-b15c-11e9-3269-09a3773c0cb0"
version = "1.6.7"

[[deps.NaNMath]]
deps = ["OpenLibm_jll"]
git-tree-sha1 = "9b8215b1ee9e78a293f99797cd31375471b2bcae"
registries = "General"
uuid = "77ba4419-2d1f-58cd-9bb1-8ffee604a2e3"
version = "1.1.3"

[[deps.NetworkOptions]]
uuid = "ca575930-c2e3-43a9-ace4-1e988b2c1908"
version = "1.3.0"

[[deps.Ogg_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "b6aa4566bb7ae78498a5e68943863fa8b5231b59"
registries = "General"
uuid = "e7412a2a-1a6e-54c0-be00-318e2571c051"
version = "1.3.6+0"

[[deps.OpenBLAS_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "Libdl"]
uuid = "4536629a-c528-5b80-bd46-f80d51c5b363"
version = "0.3.30+0"

[[deps.OpenLibm_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "Libdl"]
uuid = "05823500-19ac-5b8b-9628-191a04bc5112"
version = "0.8.7+0"

[[deps.OpenSSL]]
deps = ["BitFlags", "Dates", "MozillaCACerts_jll", "NetworkOptions", "OpenSSL_jll", "Sockets"]
git-tree-sha1 = "386b47442468acfb1add94bf2d85365dea10cbab"
registries = "General"
uuid = "4d8831e6-92b7-49fb-bdf8-b643e874388c"
version = "1.6.0"

[[deps.OpenSSL_jll]]
deps = ["Artifacts", "Libdl"]
uuid = "458c3c95-2e84-50aa-8efc-19380b2a3a95"
version = "3.5.8+0"

[[deps.OpenSpecFun_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "JLLWrappers", "Libdl"]
git-tree-sha1 = "1346c9208249809840c91b26703912dff463d335"
registries = "General"
uuid = "efe28fd5-8261-553b-a9e1-b2916fc3738e"
version = "0.5.6+0"

[[deps.Opus_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "c392fc5dd032381919e3b22dd32d6443760ce7ea"
registries = "General"
uuid = "91d4177d-7536-5919-b921-800302f37372"
version = "1.5.2+0"

[[deps.OrderedCollections]]
git-tree-sha1 = "05868e21324cede2207c6f0f466b4bfef6d5e7ee"
registries = "General"
uuid = "bac558e1-5e72-5ebc-8fee-abe8a469f55d"
version = "1.8.1"

[[deps.PCRE2_jll]]
deps = ["Artifacts", "Libdl"]
uuid = "efcefdf7-47ab-520b-bdef-62a2eaa19f15"
version = "10.46.0+0"

[[deps.Pango_jll]]
deps = ["Artifacts", "Cairo_jll", "Fontconfig_jll", "FreeType2_jll", "FriBidi_jll", "Glib_jll", "HarfBuzz_jll", "JLLWrappers", "Libdl"]
git-tree-sha1 = "1f7f9bbd5f7a2e5a9f7d96e51c9754454ea7f60b"
registries = "General"
uuid = "36c8627f-9965-5494-a995-c6b170f724f3"
version = "1.56.4+0"

[[deps.Parsers]]
deps = ["Dates", "PrecompileTools", "UUIDs"]
git-tree-sha1 = "7d2f8f21da5db6a806faf7b9b292296da42b2810"
registries = "General"
uuid = "69de0a69-1ddd-5017-9359-2bf0b02dc9f0"
version = "2.8.3"

[[deps.Pixman_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "JLLWrappers", "LLVMOpenMP_jll", "Libdl"]
git-tree-sha1 = "db76b1ecd5e9715f3d043cec13b2ec93ce015d53"
registries = "General"
uuid = "30392449-352a-5448-841d-b1acce4e97dc"
version = "0.44.2+0"

[[deps.Pkg]]
deps = ["Artifacts", "Dates", "Downloads", "FileWatching", "LibGit2", "Libdl", "Logging", "Markdown", "Printf", "Random", "SHA", "TOML", "Tar", "UUIDs", "Zstd_jll", "p7zip_jll"]
uuid = "44cfe95a-1eb2-52ea-b672-e2afdf69b78f"
version = "1.13.0"
weakdeps = ["REPL"]

    [deps.Pkg.extensions]
    REPLExt = "REPL"

[[deps.PlotThemes]]
deps = ["PlotUtils", "Statistics"]
git-tree-sha1 = "41031ef3a1be6f5bbbf3e8073f210556daeae5ca"
registries = "General"
uuid = "ccf2f8ad-2431-5c83-bf29-c5338b663b6a"
version = "3.3.0"

[[deps.PlotUtils]]
deps = ["ColorSchemes", "Colors", "Dates", "PrecompileTools", "Printf", "Random", "Reexport", "StableRNGs", "Statistics"]
git-tree-sha1 = "26ca162858917496748aad52bb5d3be4d26a228a"
registries = "General"
uuid = "995b91a9-d308-5afd-9ec6-746e21dbc043"
version = "1.4.4"

[[deps.Plots]]
deps = ["Base64", "Contour", "Dates", "Downloads", "FFMPEG", "FixedPointNumbers", "GR", "JLFzf", "JSON", "LaTeXStrings", "Latexify", "LinearAlgebra", "Measures", "NaNMath", "Pkg", "PlotThemes", "PlotUtils", "PrecompileTools", "Printf", "REPL", "Random", "RecipesBase", "RecipesPipeline", "Reexport", "RelocatableFolders", "Requires", "Scratch", "Showoff", "SparseArrays", "Statistics", "StatsBase", "TOML", "UUIDs", "UnicodeFun", "Unzip"]
git-tree-sha1 = "12ce661880f8e309569074a61d3767e5756a199f"
registries = "General"
uuid = "91a5bcdd-55d7-5caf-9e0b-520d859cae80"
version = "1.41.1"

    [deps.Plots.extensions]
    FileIOExt = "FileIO"
    GeometryBasicsExt = "GeometryBasics"
    IJuliaExt = "IJulia"
    ImageInTerminalExt = "ImageInTerminal"
    UnitfulExt = "Unitful"

    [deps.Plots.weakdeps]
    FileIO = "5789e2e9-d7fb-5bc7-8068-2c6fae9b9549"
    GeometryBasics = "5c1252a2-5f33-56bf-86c9-59e7332b4326"
    IJulia = "7073ff75-c697-5162-941a-fcdaad2a7d2a"
    ImageInTerminal = "d8c32880-2388-543b-8c61-d9f865259254"
    Unitful = "1986cc42-f94f-5a68-af5c-568840ba703d"

[[deps.PlutoTeachingTools]]
deps = ["Downloads", "HypertextLiteral", "Latexify", "Markdown", "PlutoUI"]
git-tree-sha1 = "dacc8be63916b078b592806acd13bb5e5137d7e9"
registries = "General"
uuid = "661c6b06-c737-4d37-b85c-46df65de6f69"
version = "0.4.6"

[[deps.PlutoUI]]
deps = ["AbstractPlutoDingetjes", "Base64", "ColorTypes", "Dates", "Downloads", "FixedPointNumbers", "Hyperscript", "HypertextLiteral", "IOCapture", "InteractiveUtils", "JSON", "Logging", "MIMEs", "Markdown", "Random", "Reexport", "URIs", "UUIDs"]
git-tree-sha1 = "3faff84e6f97a7f18e0dd24373daa229fd358db5"
registries = "General"
uuid = "7f904dfe-b85e-4ff6-b463-dae2292396a8"
version = "0.7.73"

[[deps.PrecompileTools]]
deps = ["Preferences"]
git-tree-sha1 = "07a921781cab75691315adc645096ed5e370cb77"
registries = "General"
uuid = "aea7be01-6a6a-4083-8856-8a6e6704d82a"
version = "1.3.3"

[[deps.Preferences]]
deps = ["TOML"]
git-tree-sha1 = "0f27480397253da18fe2c12a4ba4eb9eb208bf3d"
registries = "General"
uuid = "21216c6a-2e73-6563-6e65-726566657250"
version = "1.5.0"

[[deps.Primes]]
deps = ["IntegerMathUtils"]
git-tree-sha1 = "25cdd1d20cd005b52fc12cb6be3f75faaf59bb9b"
registries = "General"
uuid = "27ebfcd6-29c5-5fa9-bf4b-fb8fc14df3ae"
version = "0.5.7"

[[deps.Printf]]
deps = ["Unicode"]
uuid = "de0858da-6303-5e67-8744-51eddeeeb8d7"
version = "1.11.0"

[[deps.PtrArrays]]
git-tree-sha1 = "1d36ef11a9aaf1e8b74dacc6a731dd1de8fd493d"
registries = "General"
uuid = "43287f4e-b6f4-7ad1-bb20-aadabca52c3d"
version = "1.3.0"

[[deps.Qt6Base_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "Fontconfig_jll", "Glib_jll", "JLLWrappers", "Libdl", "Libglvnd_jll", "OpenSSL_jll", "Vulkan_Loader_jll", "Xorg_libSM_jll", "Xorg_libXext_jll", "Xorg_libXrender_jll", "Xorg_libxcb_jll", "Xorg_xcb_util_cursor_jll", "Xorg_xcb_util_image_jll", "Xorg_xcb_util_keysyms_jll", "Xorg_xcb_util_renderutil_jll", "Xorg_xcb_util_wm_jll", "Zlib_jll", "libinput_jll", "xkbcommon_jll"]
git-tree-sha1 = "34f7e5d2861083ec7596af8b8c092531facf2192"
registries = "General"
uuid = "c0090381-4147-56d7-9ebc-da0b1113ec56"
version = "6.8.2+2"

[[deps.Qt6Declarative_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Qt6Base_jll", "Qt6ShaderTools_jll"]
git-tree-sha1 = "da7adf145cce0d44e892626e647f9dcbe9cb3e10"
registries = "General"
uuid = "629bc702-f1f5-5709-abd5-49b8460ea067"
version = "6.8.2+1"

[[deps.Qt6ShaderTools_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Qt6Base_jll"]
git-tree-sha1 = "9eca9fc3fe515d619ce004c83c31ffd3f85c7ccf"
registries = "General"
uuid = "ce943373-25bb-56aa-8eca-768745ed7b5a"
version = "6.8.2+1"

[[deps.Qt6Wayland_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Qt6Base_jll", "Qt6Declarative_jll"]
git-tree-sha1 = "8f528b0851b5b7025032818eb5abbeb8a736f853"
registries = "General"
uuid = "e99dba38-086e-5de3-a5b1-6e4c66e897c3"
version = "6.8.2+2"

[[deps.REPL]]
deps = ["Base64", "Dates", "FileWatching", "InteractiveUtils", "JuliaSyntaxHighlighting", "Markdown", "Sockets", "StyledStrings", "Unicode"]
uuid = "3fa0cd96-eef1-5676-8a61-b3b8758bbffb"
version = "1.11.0"

[[deps.Random]]
deps = ["SHA"]
uuid = "9a3f8284-a2c9-5f02-9a11-845980a1fd5c"
version = "1.11.0"

[[deps.ReadOnlyArrays]]
git-tree-sha1 = "e6f7ddf48cf141cb312b078ca21cb2d29d0dc11d"
registries = "General"
uuid = "988b38a3-91fc-5605-94a2-ee2116b3bd83"
version = "0.2.0"

[[deps.RecipesBase]]
deps = ["PrecompileTools"]
git-tree-sha1 = "5c3d09cc4f31f5fc6af001c250bf1278733100ff"
registries = "General"
uuid = "3cdcf5f2-1ef4-517c-9805-6587b60abb01"
version = "1.3.4"

[[deps.RecipesPipeline]]
deps = ["Dates", "NaNMath", "PlotUtils", "PrecompileTools", "RecipesBase"]
git-tree-sha1 = "45cf9fd0ca5839d06ef333c8201714e888486342"
registries = "General"
uuid = "01d81517-befc-4cb6-b9ec-a95719d0359c"
version = "0.6.12"

[[deps.Reexport]]
git-tree-sha1 = "45e428421666073eab6f2da5c9d310d99bb12f9b"
registries = "General"
uuid = "189a3867-3050-52da-a836-e630ba90ab69"
version = "1.2.2"

[[deps.RelocatableFolders]]
deps = ["SHA", "Scratch"]
git-tree-sha1 = "ffdaf70d81cf6ff22c2b6e733c900c3321cab864"
registries = "General"
uuid = "05181044-ff0b-4ac5-8273-598c1e38db00"
version = "1.0.1"

[[deps.Requires]]
deps = ["UUIDs"]
git-tree-sha1 = "62389eeff14780bfe55195b7204c0d8738436d64"
registries = "General"
uuid = "ae029012-a4dd-5104-9daa-d747884805df"
version = "1.3.1"

[[deps.RuntimeGeneratedFunctions]]
deps = ["ExprTools", "SHA", "Serialization"]
git-tree-sha1 = "2f609ec2295c452685d3142bc4df202686e555d2"
registries = "General"
uuid = "7e49a35a-f44a-4d26-94aa-eba1b4ca6b47"
version = "0.5.16"

[[deps.SHA]]
uuid = "ea8e919c-243c-51af-8825-aaa63cd721ce"
version = "1.0.0"

[[deps.SciMLPublic]]
git-tree-sha1 = "ed647f161e8b3f2973f24979ec074e8d084f1bee"
registries = "General"
uuid = "431bcebd-1456-4ced-9d72-93c2757fff0b"
version = "1.0.0"

[[deps.Scratch]]
deps = ["Dates"]
git-tree-sha1 = "9b81b8393e50b7d4e6d0a9f14e192294d3b7c109"
registries = "General"
uuid = "6c6a2e73-6563-6170-7368-637461726353"
version = "1.3.0"

[[deps.Serialization]]
uuid = "9e88b42a-f829-5b0c-bbe9-9e923198166b"
version = "1.11.0"

[[deps.Setfield]]
deps = ["ConstructionBase", "Future", "MacroTools", "StaticArraysCore"]
git-tree-sha1 = "c5391c6ace3bc430ca630251d02ea9687169ca68"
registries = "General"
uuid = "efcf1570-3423-57d1-acb7-fd33fddbac46"
version = "1.1.2"

[[deps.Showoff]]
deps = ["Dates", "Grisu"]
git-tree-sha1 = "91eddf657aca81df9ae6ceb20b959ae5653ad1de"
registries = "General"
uuid = "992d4aef-0814-514b-bc4d-f2e9a6c4116f"
version = "1.0.3"

[[deps.SimpleBufferStream]]
git-tree-sha1 = "f305871d2f381d21527c770d4788c06c097c9bc1"
registries = "General"
uuid = "777ac1f9-54b0-4bf8-805c-2214025038e7"
version = "1.2.0"

[[deps.Sockets]]
uuid = "6462fe0b-24de-5631-8697-dd941f90decc"
version = "1.11.0"

[[deps.SortingAlgorithms]]
deps = ["DataStructures"]
git-tree-sha1 = "64d974c2e6fdf07f8155b5b2ca2ffa9069b608d9"
registries = "General"
uuid = "a2af1166-a08f-5f64-846c-94a0d3cef48c"
version = "1.2.2"

[[deps.SparseArrays]]
deps = ["Libdl", "LinearAlgebra", "Random", "Serialization", "SuiteSparse_jll"]
uuid = "2f01184e-e22b-5df5-ae63-d93ebab69eaf"
version = "1.13.0"

[[deps.SpecialFunctions]]
deps = ["IrrationalConstants", "LogExpFunctions", "OpenLibm_jll", "OpenSpecFun_jll"]
git-tree-sha1 = "f2685b435df2613e25fc10ad8c26dddb8640f547"
registries = "General"
uuid = "276daf66-3868-5448-9aa4-cd146d93841b"
version = "2.6.1"

    [deps.SpecialFunctions.extensions]
    SpecialFunctionsChainRulesCoreExt = "ChainRulesCore"

    [deps.SpecialFunctions.weakdeps]
    ChainRulesCore = "d360d2e6-b24c-11e9-a2a3-2a2ae2dbcce4"

[[deps.StableRNGs]]
deps = ["Random"]
git-tree-sha1 = "4f96c596b8c8258cc7d3b19797854d368f243ddc"
registries = "General"
uuid = "860ef19b-820b-49d6-a774-d7a799459cd3"
version = "1.0.4"

[[deps.StaticArrays]]
deps = ["LinearAlgebra", "PrecompileTools", "Random", "StaticArraysCore"]
git-tree-sha1 = "b8693004b385c842357406e3af647701fe783f98"
registries = "General"
uuid = "90137ffa-7385-5640-81b9-e52037218182"
version = "1.9.15"

    [deps.StaticArrays.extensions]
    StaticArraysChainRulesCoreExt = "ChainRulesCore"
    StaticArraysStatisticsExt = "Statistics"

    [deps.StaticArrays.weakdeps]
    ChainRulesCore = "d360d2e6-b24c-11e9-a2a3-2a2ae2dbcce4"
    Statistics = "10745b16-79ce-11e8-11f9-7d13ad32a3b2"

[[deps.StaticArraysCore]]
git-tree-sha1 = "6ab403037779dae8c514bad259f32a447262455a"
registries = "General"
uuid = "1e83bf80-4336-4d27-bf5d-d5a4f845583c"
version = "1.4.4"

[[deps.Statistics]]
deps = ["LinearAlgebra"]
git-tree-sha1 = "ae3bb1eb3bba077cd276bc5cfc337cc65c3075c0"
registries = "General"
uuid = "10745b16-79ce-11e8-11f9-7d13ad32a3b2"
version = "1.11.1"
weakdeps = ["SparseArrays"]

    [deps.Statistics.extensions]
    SparseArraysExt = ["SparseArrays"]

[[deps.StatsAPI]]
deps = ["LinearAlgebra"]
git-tree-sha1 = "9d72a13a3f4dd3795a195ac5a44d7d6ff5f552ff"
registries = "General"
uuid = "82ae8749-77ed-4fe6-ae5f-f523153014b0"
version = "1.7.1"

[[deps.StatsBase]]
deps = ["AliasTables", "DataAPI", "DataStructures", "LinearAlgebra", "LogExpFunctions", "Missings", "Printf", "Random", "SortingAlgorithms", "SparseArrays", "Statistics", "StatsAPI"]
git-tree-sha1 = "a136f98cefaf3e2924a66bd75173d1c891ab7453"
registries = "General"
uuid = "2913bbd2-ae8a-5f71-8c99-4fb6c76f3a91"
version = "0.34.7"

[[deps.StyledStrings]]
uuid = "f489334b-da3d-4c2e-b8f0-e476e12c162b"
version = "1.11.0"

[[deps.SuiteSparse_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "Libdl", "libblastrampoline_jll"]
uuid = "bea87d4a-7f5b-5778-9afe-8cc45184846c"
version = "7.10.1+0"

[[deps.SymbolicIndexingInterface]]
deps = ["Accessors", "ArrayInterface", "RuntimeGeneratedFunctions", "StaticArraysCore"]
git-tree-sha1 = "94c58884e013efff548002e8dc2fdd1cb74dfce5"
registries = "General"
uuid = "2efcf032-c050-4f8e-a9bb-153293bab1f5"
version = "0.3.46"

    [deps.SymbolicIndexingInterface.extensions]
    SymbolicIndexingInterfacePrettyTablesExt = "PrettyTables"

    [deps.SymbolicIndexingInterface.weakdeps]
    PrettyTables = "08abe8d2-0d0c-5749-adfa-8a2ac140af0d"

[[deps.SymbolicLimits]]
deps = ["SymbolicUtils", "TermInterface"]
git-tree-sha1 = "49201c2793ce02f141c6f8b5194ce34e8012cd68"
registries = "General"
uuid = "19f23fe9-fdab-4a78-91af-e7b7767979c3"
version = "0.2.4"

[[deps.SymbolicUtils]]
deps = ["AbstractTrees", "ArrayInterface", "Combinatorics", "ConstructionBase", "DataStructures", "DocStringExtensions", "DynamicPolynomials", "EnumX", "ExproniconLite", "LinearAlgebra", "MacroTools", "Moshi", "MultivariatePolynomials", "MutableArithmetics", "NaNMath", "PrecompileTools", "ReadOnlyArrays", "Setfield", "SparseArrays", "SpecialFunctions", "StaticArraysCore", "SymbolicIndexingInterface", "TaskLocalValues", "TermInterface", "WeakCacheSets"]
git-tree-sha1 = "22d5fc69a1d1c62044e8d4fc73edfc477673ec41"
registries = "General"
uuid = "d1185830-fcd6-423d-90d6-eec64667417b"
version = "4.3.0"

    [deps.SymbolicUtils.extensions]
    SymbolicUtilsChainRulesCoreExt = "ChainRulesCore"
    SymbolicUtilsDistributionsExt = "Distributions"
    SymbolicUtilsLabelledArraysExt = "LabelledArrays"
    SymbolicUtilsReverseDiffExt = "ReverseDiff"

    [deps.SymbolicUtils.weakdeps]
    ChainRulesCore = "d360d2e6-b24c-11e9-a2a3-2a2ae2dbcce4"
    Distributions = "31c24e10-a181-5473-b8eb-7969acd0382f"
    LabelledArrays = "2ee39098-c373-598a-b85f-a56591580800"
    ReverseDiff = "37e2e3b7-166d-5795-8a7a-e32c996b4267"

[[deps.Symbolics]]
deps = ["ADTypes", "AbstractPlutoDingetjes", "ArrayInterface", "Bijections", "CommonWorldInvalidations", "ConstructionBase", "DataStructures", "DiffRules", "DocStringExtensions", "DomainSets", "DynamicPolynomials", "Libdl", "LinearAlgebra", "LogExpFunctions", "MacroTools", "Markdown", "Moshi", "MultivariatePolynomials", "MutableArithmetics", "NaNMath", "PrecompileTools", "Preferences", "Primes", "RecipesBase", "Reexport", "RuntimeGeneratedFunctions", "SciMLPublic", "Setfield", "SparseArrays", "SpecialFunctions", "StaticArraysCore", "SymbolicIndexingInterface", "SymbolicLimits", "SymbolicUtils", "TermInterface"]
git-tree-sha1 = "80277c295ac0ad33adb0b4f6b909a28823d1af6b"
registries = "General"
uuid = "0c5d862f-8b57-4792-8d23-62f2024744c7"
version = "7.0.0"

    [deps.Symbolics.extensions]
    SymbolicsD3TreesExt = "D3Trees"
    SymbolicsDistributionsExt = "Distributions"
    SymbolicsForwardDiffExt = "ForwardDiff"
    SymbolicsGroebnerExt = "Groebner"
    SymbolicsLatexifyExt = ["Latexify", "LaTeXStrings"]
    SymbolicsLuxExt = "Lux"
    SymbolicsNemoExt = "Nemo"
    SymbolicsPreallocationToolsExt = ["PreallocationTools", "ForwardDiff"]
    SymbolicsSymPyExt = "SymPy"
    SymbolicsSymPyPythonCallExt = "SymPyPythonCall"

    [deps.Symbolics.weakdeps]
    D3Trees = "e3df1716-f71e-5df9-9e2d-98e193103c45"
    Distributions = "31c24e10-a181-5473-b8eb-7969acd0382f"
    ForwardDiff = "f6369f11-7733-5829-9624-2563aa707210"
    Groebner = "0b43b601-686d-58a3-8a1c-6623616c7cd4"
    LaTeXStrings = "b964fa9f-0449-5b57-a5c2-d3ea65f4040f"
    Latexify = "23fbe1c1-3f47-55db-b15f-69d7ec21a316"
    Lux = "b2108857-7c20-44ae-9111-449ecde12c47"
    Nemo = "2edaba10-b0f1-5616-af89-8c11ac63239a"
    PreallocationTools = "d236fae5-4411-538c-8e31-a6e3d9e00b46"
    SymPy = "24249f21-da20-56a4-8eb1-6a02cf4ae2e6"
    SymPyPythonCall = "bc8888f7-b21e-4b7c-a06a-5d9c9496438c"

[[deps.TOML]]
deps = ["Dates"]
uuid = "fa267f1f-6049-4f14-aa54-33bafae1ed76"
version = "1.0.3"

[[deps.Tar]]
deps = ["ArgTools", "SHA"]
uuid = "a4e569a6-e804-4fa4-b0f3-eef7a1d5b13e"
version = "1.10.0"

[[deps.TaskLocalValues]]
git-tree-sha1 = "67e469338d9ce74fc578f7db1736a74d93a49eb8"
registries = "General"
uuid = "ed4db957-447d-4319-bfb6-7fa9ae7ecf34"
version = "0.1.3"

[[deps.TensorCore]]
deps = ["LinearAlgebra"]
git-tree-sha1 = "1feb45f88d133a655e001435632f019a9a1bcdb6"
registries = "General"
uuid = "62fd8b95-f654-4bbd-a8a5-9c27f68ccd50"
version = "0.1.1"

[[deps.TermInterface]]
git-tree-sha1 = "d673e0aca9e46a2f63720201f55cc7b3e7169b16"
registries = "General"
uuid = "8ea1fca8-c5ef-4a55-8b96-4e9afe9c9a3c"
version = "2.0.0"

[[deps.Test]]
deps = ["InteractiveUtils", "Logging", "Random", "Serialization"]
uuid = "8dfed614-e22c-5e08-85e1-65c5234f0b40"
version = "1.11.0"

[[deps.TranscodingStreams]]
git-tree-sha1 = "0c45878dcfdcfa8480052b6ab162cdd138781742"
registries = "General"
uuid = "3bb67fe8-82b1-5028-8e26-92a6c54297fa"
version = "0.11.3"

[[deps.Tricks]]
git-tree-sha1 = "311349fd1c93a31f783f977a71e8b062a57d4101"
registries = "General"
uuid = "410a4b4d-49e4-4fbc-ab6d-cb71b17b3775"
version = "0.1.13"

[[deps.URIs]]
git-tree-sha1 = "bef26fb046d031353ef97a82e3fdb6afe7f21b1a"
registries = "General"
uuid = "5c2747f8-b7ea-4ff2-ba2e-563bfd36b1d4"
version = "1.6.1"

[[deps.UUIDs]]
deps = ["Random", "SHA"]
uuid = "cf7118a7-6976-5b1a-9a39-7adc72f591a4"
version = "1.11.0"

[[deps.Unicode]]
uuid = "4ec0a83e-493e-50e2-b9ac-8f72acf5a8f5"
version = "1.11.0"

[[deps.UnicodeFun]]
deps = ["REPL"]
git-tree-sha1 = "53915e50200959667e78a92a418594b428dffddf"
registries = "General"
uuid = "1cfade01-22cf-5700-b092-accc4b62d6e1"
version = "0.4.1"

[[deps.Unzip]]
git-tree-sha1 = "ca0969166a028236229f63514992fc073799bb78"
registries = "General"
uuid = "41fe7b60-77ed-43a1-b4f0-825fd5a5650d"
version = "0.2.0"

[[deps.Vulkan_Loader_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Wayland_jll", "Xorg_libX11_jll", "Xorg_libXrandr_jll", "xkbcommon_jll"]
git-tree-sha1 = "2f0486047a07670caad3a81a075d2e518acc5c59"
registries = "General"
uuid = "a44049a8-05dd-5a78-86c9-5fde0876e88c"
version = "1.3.243+0"

[[deps.Wayland_jll]]
deps = ["Artifacts", "EpollShim_jll", "Expat_jll", "JLLWrappers", "Libdl", "Libffi_jll"]
git-tree-sha1 = "96478df35bbc2f3e1e791bc7a3d0eeee559e60e9"
registries = "General"
uuid = "a2964d1f-97da-50d4-b82a-358c7fce9d89"
version = "1.24.0+0"

[[deps.WeakCacheSets]]
git-tree-sha1 = "386050ae4353310d8ff9c228f83b1affca2f7f38"
registries = "General"
uuid = "d30d5f5c-d141-4870-aa07-aabb0f5fe7d5"
version = "0.1.0"

[[deps.XZ_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "fee71455b0aaa3440dfdd54a9a36ccef829be7d4"
registries = "General"
uuid = "ffd25f8a-64ca-5728-b0f7-c24cf3aae800"
version = "5.8.1+0"

[[deps.Xorg_libICE_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "a3ea76ee3f4facd7a64684f9af25310825ee3668"
registries = "General"
uuid = "f67eecfb-183a-506d-b269-f58e52b52d7c"
version = "1.1.2+0"

[[deps.Xorg_libSM_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_libICE_jll"]
git-tree-sha1 = "9c7ad99c629a44f81e7799eb05ec2746abb5d588"
registries = "General"
uuid = "c834827a-8449-5923-a945-d239c165b7dd"
version = "1.2.6+0"

[[deps.Xorg_libX11_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_libxcb_jll", "Xorg_xtrans_jll"]
git-tree-sha1 = "b5899b25d17bf1889d25906fb9deed5da0c15b3b"
registries = "General"
uuid = "4f6342f7-b3d2-589e-9d20-edeb45f2b2bc"
version = "1.8.12+0"

[[deps.Xorg_libXau_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "aa1261ebbac3ccc8d16558ae6799524c450ed16b"
registries = "General"
uuid = "0c0b7dd1-d40b-584c-a123-a41640f87eec"
version = "1.0.13+0"

[[deps.Xorg_libXcursor_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_libXfixes_jll", "Xorg_libXrender_jll"]
git-tree-sha1 = "6c74ca84bbabc18c4547014765d194ff0b4dc9da"
registries = "General"
uuid = "935fb764-8cf2-53bf-bb30-45bb1f8bf724"
version = "1.2.4+0"

[[deps.Xorg_libXdmcp_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "52858d64353db33a56e13c341d7bf44cd0d7b309"
registries = "General"
uuid = "a3789734-cfe1-5b06-b2d0-1dd0d9d62d05"
version = "1.1.6+0"

[[deps.Xorg_libXext_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_libX11_jll"]
git-tree-sha1 = "a4c0ee07ad36bf8bbce1c3bb52d21fb1e0b987fb"
registries = "General"
uuid = "1082639a-0dae-5f34-9b06-72781eeb8cb3"
version = "1.3.7+0"

[[deps.Xorg_libXfixes_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_libX11_jll"]
git-tree-sha1 = "75e00946e43621e09d431d9b95818ee751e6b2ef"
registries = "General"
uuid = "d091e8ba-531a-589c-9de9-94069b037ed8"
version = "6.0.2+0"

[[deps.Xorg_libXi_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_libXext_jll", "Xorg_libXfixes_jll"]
git-tree-sha1 = "a376af5c7ae60d29825164db40787f15c80c7c54"
registries = "General"
uuid = "a51aa0fd-4e3c-5386-b890-e753decda492"
version = "1.8.3+0"

[[deps.Xorg_libXinerama_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_libXext_jll"]
git-tree-sha1 = "a5bc75478d323358a90dc36766f3c99ba7feb024"
registries = "General"
uuid = "d1454406-59df-5ea1-beac-c340f2130bc3"
version = "1.1.6+0"

[[deps.Xorg_libXrandr_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_libXext_jll", "Xorg_libXrender_jll"]
git-tree-sha1 = "aff463c82a773cb86061bce8d53a0d976854923e"
registries = "General"
uuid = "ec84b674-ba8e-5d96-8ba1-2a689ba10484"
version = "1.5.5+0"

[[deps.Xorg_libXrender_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_libX11_jll"]
git-tree-sha1 = "7ed9347888fac59a618302ee38216dd0379c480d"
registries = "General"
uuid = "ea2f1a96-1ddc-540d-b46f-429655e07cfa"
version = "0.9.12+0"

[[deps.Xorg_libxcb_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_libXau_jll", "Xorg_libXdmcp_jll"]
git-tree-sha1 = "bfcaf7ec088eaba362093393fe11aa141fa15422"
registries = "General"
uuid = "c7cfdc94-dc32-55de-ac96-5a1b8d977c5b"
version = "1.17.1+0"

[[deps.Xorg_libxkbfile_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_libX11_jll"]
git-tree-sha1 = "e3150c7400c41e207012b41659591f083f3ef795"
registries = "General"
uuid = "cc61e674-0454-545c-8b26-ed2c68acab7a"
version = "1.1.3+0"

[[deps.Xorg_xcb_util_cursor_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_xcb_util_image_jll", "Xorg_xcb_util_jll", "Xorg_xcb_util_renderutil_jll"]
git-tree-sha1 = "9750dc53819eba4e9a20be42349a6d3b86c7cdf8"
registries = "General"
uuid = "e920d4aa-a673-5f3a-b3d7-f755a4d47c43"
version = "0.1.6+0"

[[deps.Xorg_xcb_util_image_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_xcb_util_jll"]
git-tree-sha1 = "f4fc02e384b74418679983a97385644b67e1263b"
registries = "General"
uuid = "12413925-8142-5f55-bb0e-6d7ca50bb09b"
version = "0.4.1+0"

[[deps.Xorg_xcb_util_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_libxcb_jll"]
git-tree-sha1 = "68da27247e7d8d8dafd1fcf0c3654ad6506f5f97"
registries = "General"
uuid = "2def613f-5ad1-5310-b15b-b15d46f528f5"
version = "0.4.1+0"

[[deps.Xorg_xcb_util_keysyms_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_xcb_util_jll"]
git-tree-sha1 = "44ec54b0e2acd408b0fb361e1e9244c60c9c3dd4"
registries = "General"
uuid = "975044d2-76e6-5fbe-bf08-97ce7c6574c7"
version = "0.4.1+0"

[[deps.Xorg_xcb_util_renderutil_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_xcb_util_jll"]
git-tree-sha1 = "5b0263b6d080716a02544c55fdff2c8d7f9a16a0"
registries = "General"
uuid = "0d47668e-0667-5a69-a72c-f761630bfb7e"
version = "0.3.10+0"

[[deps.Xorg_xcb_util_wm_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_xcb_util_jll"]
git-tree-sha1 = "f233c83cad1fa0e70b7771e0e21b061a116f2763"
registries = "General"
uuid = "c22f9ab0-d5fe-5066-847c-f4bb1cd4e361"
version = "0.4.2+0"

[[deps.Xorg_xkbcomp_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_libxkbfile_jll"]
git-tree-sha1 = "801a858fc9fb90c11ffddee1801bb06a738bda9b"
registries = "General"
uuid = "35661453-b289-5fab-8a00-3d9160c6a3a4"
version = "1.4.7+0"

[[deps.Xorg_xkeyboard_config_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_xkbcomp_jll"]
git-tree-sha1 = "00af7ebdc563c9217ecc67776d1bbf037dbcebf4"
registries = "General"
uuid = "33bec58e-1273-512f-9401-5d533626f822"
version = "2.44.0+0"

[[deps.Xorg_xtrans_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "a63799ff68005991f9d9491b6e95bd3478d783cb"
registries = "General"
uuid = "c5fb5394-a638-5e4d-96e5-b29de1b5cf10"
version = "1.6.0+0"

[[deps.Zlib_jll]]
deps = ["Libdl"]
uuid = "83775a58-1f1d-513f-b197-d71354ab007a"
version = "1.3.2+0"

[[deps.Zstd_jll]]
deps = ["CompilerSupportLibraries_jll", "Libdl"]
uuid = "3161d3a3-bdf6-5164-811a-617609db77b4"
version = "1.5.7+1"

[[deps.eudev_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "c3b0e6196d50eab0c5ed34021aaa0bb463489510"
registries = "General"
uuid = "35ca27e7-8b34-5b7f-bca9-bdc33f59eb06"
version = "3.2.14+0"

[[deps.fzf_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "b6a34e0e0960190ac2a4363a1bd003504772d631"
registries = "General"
uuid = "214eeab7-80f7-51ab-84ad-2988db7cef09"
version = "0.61.1+0"

[[deps.libaom_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "371cc681c00a3ccc3fbc5c0fb91f58ba9bec1ecf"
registries = "General"
uuid = "a4ae2306-e953-59d6-aa16-d00cac43593b"
version = "3.13.1+0"

[[deps.libass_jll]]
deps = ["Artifacts", "Bzip2_jll", "FreeType2_jll", "FriBidi_jll", "HarfBuzz_jll", "JLLWrappers", "Libdl", "Zlib_jll"]
git-tree-sha1 = "125eedcb0a4a0bba65b657251ce1d27c8714e9d6"
registries = "General"
uuid = "0ac62f75-1d6f-5e53-bd7c-93b484bb37c0"
version = "0.17.4+0"

[[deps.libblastrampoline_jll]]
deps = ["Artifacts", "Libdl"]
uuid = "8e850b90-86db-534c-a0d3-1478176c7d93"
version = "5.15.0+0"

[[deps.libdecor_jll]]
deps = ["Artifacts", "Dbus_jll", "JLLWrappers", "Libdl", "Libglvnd_jll", "Pango_jll", "Wayland_jll", "xkbcommon_jll"]
git-tree-sha1 = "9bf7903af251d2050b467f76bdbe57ce541f7f4f"
registries = "General"
uuid = "1183f4f0-6f2a-5f1a-908b-139f9cdfea6f"
version = "0.2.2+0"

[[deps.libevdev_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "56d643b57b188d30cccc25e331d416d3d358e557"
registries = "General"
uuid = "2db6ffa8-e38f-5e21-84af-90c45d0032cc"
version = "1.13.4+0"

[[deps.libfdk_aac_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "646634dd19587a56ee2f1199563ec056c5f228df"
registries = "General"
uuid = "f638f0a6-7fb0-5443-88ba-1cc74229b280"
version = "2.0.4+0"

[[deps.libinput_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "eudev_jll", "libevdev_jll", "mtdev_jll"]
git-tree-sha1 = "91d05d7f4a9f67205bd6cf395e488009fe85b499"
registries = "General"
uuid = "36db933b-70db-51c0-b978-0f229ee0e533"
version = "1.28.1+0"

[[deps.libpng_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Zlib_jll"]
git-tree-sha1 = "07b6a107d926093898e82b3b1db657ebe33134ec"
registries = "General"
uuid = "b53b4c65-9356-5827-b1ea-8c7a1a84506f"
version = "1.6.50+0"

[[deps.libvorbis_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Ogg_jll"]
git-tree-sha1 = "11e1772e7f3cc987e9d3de991dd4f6b2602663a5"
registries = "General"
uuid = "f27f6e37-5d2b-51aa-960f-b287f2bc3b7a"
version = "1.3.8+0"

[[deps.mtdev_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "b4d631fd51f2e9cdd93724ae25b2efc198b059b1"
registries = "General"
uuid = "009596ad-96f7-51b1-9f1b-5ce2d5e8a71e"
version = "1.1.7+0"

[[deps.nghttp2_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "Libdl"]
uuid = "8e850ede-7688-5339-a07c-302acd2aaf8d"
version = "1.70.0+0"

[[deps.p7zip_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "Libdl"]
uuid = "3f19e933-33d8-53b3-aaab-bd5110c3b7a0"
version = "17.8.3+0"

[[deps.x264_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "14cc7083fc6dff3cc44f2bc435ee96d06ed79aa7"
registries = "General"
uuid = "1270edf5-f2f9-52d2-97e9-ab00b5d0237a"
version = "10164.0.1+0"

[[deps.x265_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "e7b67590c14d487e734dcb925924c5dc43ec85f3"
registries = "General"
uuid = "dfaa095f-4041-5dcd-9319-2fabd8486b76"
version = "4.1.0+0"

[[deps.xkbcommon_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_libxcb_jll", "Xorg_xkeyboard_config_jll"]
git-tree-sha1 = "fbf139bce07a534df0e699dbb5f5cc9346f95cc1"
registries = "General"
uuid = "d8fb68d0-12a3-5cfd-a85a-d49703b185fd"
version = "1.9.2+0"

[registries.General]
url = "https://github.com/JuliaRegistries/General.git"
uuid = "23338594-aafe-5451-b93e-139f81909106"
"""

# ╔═╡ Cell order:
# ╠═4191d221-4934-42df-8261-a5482d415d5c
# ╠═bae3dcd4-0191-4697-a03f-a4f292da8e5b
# ╠═a82568f1-b244-4f09-b1f4-68927698aa5b
# ╟─645bfd1d-a4eb-4fb5-beb2-5ebd9a98ae8d
# ╟─f51bac94-8529-11ee-3d4a-73d41cfd24cb
# ╟─bb1f8978-8cd0-41ac-a55e-5ceab6ad9a0d
# ╟─2f8bfee3-7772-4246-9bf5-33c3185d7561
# ╟─82dbee20-87e9-4ce2-b3ef-016fcf0da80e
# ╟─fcb66be6-82ad-47de-850c-baad2e0b5cdc
# ╟─aabf300e-285c-4e0b-8cfb-0916a4a25747
# ╠═0f2f37e3-5a68-4349-8998-4c2d43e1dbac
# ╠═7b823ea9-45ea-42d1-a6cf-1a9f8a445fd4
# ╠═5857cdf6-3cd4-44f6-bc04-7d8763a93571
# ╠═02025b2f-bf54-4769-b370-2a8a483c7dcb
# ╠═01c9eecb-dd50-4d74-a2e2-1800cb7055bb
# ╠═6b14638b-4cca-4b78-98fd-9c7e68786beb
# ╟─e9254a01-063c-44ab-809a-519689979e2e
# ╠═9606603a-9692-4c35-b235-ce03a7c8a5d0
# ╟─c6ff05fc-cc66-4f46-b6ff-f573f9521ae6
# ╠═8e211775-8d95-40e8-9158-4106b8dd0ff9
# ╠═f7e96975-ebe0-4b38-b85e-95bd267ed60b
# ╟─bf84b23f-e27c-416c-b250-3731675000ad
# ╠═f8bd7af4-e01a-4daf-8192-89856b6bd112
# ╟─765b5bd0-178c-4212-9227-e40dd2ea99c2
# ╟─34f232b4-35ee-4e27-86f5-fe396b588302
# ╟─9c1ac6bb-6786-4e72-be6c-8b5c6d18ba1e
# ╟─89288dbc-b240-4fb3-bb98-1097fcc9276c
# ╠═de2ffdc5-7cb9-48c5-90ac-c5e6c06f5c2b
# ╟─319f2c35-1bed-42fe-8e97-25f0407cd7a3
# ╠═892e2c20-5677-4e49-8a59-344f78752e85
# ╟─3c42c321-8ea2-4c37-9fe1-46a46daeecbc
# ╠═b5414a2b-8699-437e-bc60-bd24bb7eee5c
# ╠═fef0caed-50c9-40a5-92d9-69b9dbcc4ace
# ╟─17aec22f-a4fc-40fc-a727-48d6e33656f9
# ╠═9f0655de-7932-4907-ac0d-a30f6c2a47bc
# ╟─db3a4a54-f24a-44f6-917e-d34e8bd59b9e
# ╠═e3326197-3b05-46c3-99dd-f5e94d030215
# ╠═73822d14-fc23-4eb9-a0e0-5abb7d89d106
# ╟─bf981de3-d4d5-45ab-ac68-6602432cad43
# ╠═8e4f4d54-d6a1-4ffe-b120-ae7ca8ed8b7e
# ╟─20f471dd-efea-4be4-aee2-9bfcda972304
# ╟─1d6fca66-dedb-442d-b5a7-7ce66248b01a
# ╠═cf84a880-fe11-4473-965c-4a6dc138fbe8
# ╟─1699e41a-8bb0-47ee-bd7b-af620b28a74c
# ╠═4b2fd84c-5b21-4bc8-8e72-660b53fab3c5
# ╟─e49f7147-e96a-4c97-b029-51eeb43ecf2c
# ╟─391e303b-53ba-4656-ac0a-7b8d959d16f1
# ╠═89fb2b9d-cdfe-4292-96ac-923986f93142
# ╟─bfb61371-183f-4305-be86-32a4c7068dbb
# ╠═ca62f2a3-ee72-4d92-8c9f-27adcb5f613d
# ╟─9528a8f1-97b6-4583-af73-79345c3df3eb
# ╟─10fbeea9-a00e-440a-8d12-2f75e9f2453f
# ╠═bdb1aca3-f641-48b4-9ef7-8508c9e58dfc
# ╠═dac80088-0121-4308-9216-791e4972add8
# ╟─bdad7df7-c115-46c7-8158-db0b48b43d40
# ╟─23f2742f-f216-44d9-9695-4788a6acdeee
# ╟─94197945-8c09-49df-a317-26c248d85586
# ╟─350825da-f559-474a-8a47-b6c3eca33f5d
# ╠═bf82fee4-5ced-4771-864b-5c4690676397
# ╠═018cb2d8-a2ea-45f8-8036-202764632627
# ╟─107e1ced-376b-4bc9-9743-62b25536f3a5
# ╠═66fe1ebe-c31f-4bc6-8c37-bb12783c2ca9
# ╠═957c4276-795b-4df0-b09c-7df1aa7df5c1
# ╟─8e1815e5-7317-48c8-885a-6eeb467c8000
# ╠═76989058-2b04-449d-b946-985e5bc2171c
# ╠═6427ec36-e8af-4315-a431-b929f988cb6c
# ╠═10f3eed2-bcd9-49fa-bd2b-27f216d8ef0b
# ╠═8ad3689d-b337-4a38-ae5e-892a52d4fde7
# ╠═3e7953f9-1504-49d4-8489-566729894bb5
# ╟─936fd5cf-e687-45af-81de-e1111185f3ff
# ╟─58b6f92e-718c-41d6-8f46-bceed8965db1
# ╠═0ce74f64-de3c-4047-b119-f737678b9c04
# ╟─af577ba7-c576-4ef5-96e0-763fd11ecfb7
# ╠═a5ce1aa1-6515-4393-aba2-3a61fe19a18f
# ╟─49bb5218-ef2d-40e6-8fb5-a4513a81b46f
# ╠═cc59d1da-279a-4b92-bfb8-f8c871f705b5
# ╠═7e88ebf1-4bf7-48f0-8ce1-d51ec780e574
# ╠═948ba781-705d-4c3f-9a5f-6dd8ef43fac3
# ╠═255f21ae-ae31-4e60-b7f9-3cb537c04d22
# ╠═350affed-6a59-4481-94df-3a77f69053d8
# ╠═e1e2b43b-a501-402f-be18-88a41de2bf6b
# ╟─241d7941-d8d1-4f41-b2e4-59ba8869c41a
# ╠═35588c2e-892f-4bb3-85a6-b13dca5e051f
# ╠═ccf239cf-a5e7-4d39-af6f-c6b4eca0d9d8
# ╟─337a0d8d-a563-40dd-95b0-69e8d89efbae
# ╠═02fee9d7-702f-4707-8c2c-6911813d179b
# ╠═76c81f9a-aa13-416f-92a6-3b79a024291e
# ╟─61e959ee-9056-4077-bd4b-8489e5b9d87c
# ╠═a61f4955-88e6-427e-8d60-8ee40e372f7b
# ╠═96f06ce9-f24c-420d-9961-ef2993db56e0
# ╟─cb9811e7-73d1-4d75-bc2a-0d3a93ef1346
# ╠═ef0e0745-ab01-4fed-b052-a36ebc234b8a
# ╠═c9f6f0ef-6e51-4b86-a611-b903ed59ebf9
# ╟─88aa86c8-684b-43c2-9287-268422fe494a
# ╟─027c74ab-9369-4560-a688-e8cd0c1fab25
# ╟─c027859d-39e2-4d98-b9df-32957dc46c17
# ╟─00000000-0000-0000-0000-000000000001
# ╟─00000000-0000-0000-0000-000000000002
