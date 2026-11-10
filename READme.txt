Prisoner Problem

The app is a MATLAB uifigure demo of the prisoners-and-boxes problem. It lets 
you choose the number of boxes/prisoners (2 to 500) and the number of Monte 
Carlo trials, then compares the random strategy against the cycle-following 
strategy.

The upper-left panel contains the controls, a short explanation of the problem, 
the current numeric results, and the theoretical cycle-strategy formula in 
LaTeX. The upper-right plot shows survival probability versus problem size from 
2 to 500, including the exact random curve, the theoretical cycle-strategy 
curve, and the current Monte Carlo cycle estimate at the selected N.

The lower-left plot shows one winning box arrangement. When you click a box, it 
highlights the actual path that prisoner would follow. The lower-right plot 
shows that same path as an ordered sequence of boxes connected by orthogonal 
lines, so it is easy to read the traversal step by step.

To run the app: >> PrisonersBoxesMonteCarloApp.m

Reference:
https://math.mit.edu/~apost/courses/18.204_2018/Timothee_Schoen_paper.pdf