# Prisoners and Boxes Monte Carlo App for MATLAB

This is an interactive MATLAB&reg; app for exploring the prisoners-and-boxes problem through Monte Carlo simulation. Choose the number of boxes/prisoners (2 to 500) and the number of Monte Carlo trials, then compare the random strategy with the cycle-following strategy.

This app is useful for teaching and demonstrating the prisoners-and-boxes problem, showing through interactive visualizations and Monte Carlo simulations why the cycle-following strategy gives the whole group a much higher chance of success than random guessing.

`PrisonersBoxesMonteCarloApp` is implemented as a MATLAB class. Its graphical interface is built using `uifigure`, the window that contains the app's controls and plots.

## The problem

In the classic problem, 100 prisoners must each find their own number among 100 numbered boxes. The boxes contain the prisoners' numbers in a random arrangement, with one number in each box. Each prisoner enters alone and may open at most 50 boxes. They can agree on a strategy beforehand but cannot communicate during the search or change the arrangement. All prisoners survive only if every prisoner finds their own number.

Choosing the boxes at random gives the group an extremely small chance of success. With the cycle-following strategy, each prisoner starts at the box labeled with their own number, then uses the number inside each box to choose the next box. The group succeeds if every cycle in the arrangement fits within the opening limit, giving about a 31% chance of success for 100 prisoners.

The app generalizes the problem to N prisoners and N boxes, allowing each prisoner to open at most `floor(N/2)` boxes.

## Required Products

MATLAB

## Getting started

1. Download or clone this repository.
2. Open MATLAB and navigate to the repository folder.
3. Launch the app from the Command Window:

   ```matlab
   PrisonersBoxesMonteCarloApp
   ```

4. Choose the number of boxes/prisoners and Monte Carlo trials using the app controls, then run the simulation.
5. Click a box in the winning arrangement to explore the path that prisoner would follow.

## App layout

The following image shows the app environment:
![App screenshot](app_screenshot.png)

- **Upper-left panel:** Simulation controls, a short explanation of the problem, current numeric results, and the theoretical cycle-strategy formula rendered in LaTeX.
- **Upper-right plot:** Survival probability versus problem size from 2 to 500, showing the exact random-strategy curve, the theoretical cycle-strategy curve, and the current Monte Carlo cycle estimate at the selected problem size.
- **Lower-left plot:** One winning box arrangement. Clicking a box highlights the actual path that prisoner would follow.
- **Lower-right plot:** The selected path as an ordered sequence of boxes connected by orthogonal lines, making the traversal easy to follow step by step.

## Reference

See [Timothee Schoen's paper on the prisoners problem](https://math.mit.edu/~apost/courses/18.204_2018/Timothee_Schoen_paper.pdf) for a detailed reading of the prisoners problem. 

## Images

- The image boxes_image.png is a screenshot of a possible selection of boxes when using the app.
- The image app_screenshot.png is a screenshot  of the entire app.
