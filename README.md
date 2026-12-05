# Structural Topology Optimization in MATLAB

Three MATLAB studies on distributing material to improve structural stiffness under a volume constraint, plus a technical report on a hub carrier.

**Project 4:** [Topology Optimisation of a Hub Carrier (PDF)](hub-carrier-topology-optimization.pdf) covers the finite element model, optimisation results, solid extraction, and static reanalysis.

| Study | MATLAB entry point | Output |
| --- | --- | --- |
| Plane truss at four volume fractions | [run_assignment1.m](run_assignment1.m) | [Optimized structures](results/assignment1/optimized_structures.png) |
| Motorcycle frame with two load cases | [run_assignment2.m](run_assignment2.m) | [Optimized frame](results/assignment2/equal_weight_structure_histories.png) |
| Continuum topology optimization | [run_assignment3.m](run_assignment3.m) | [Continuum examples](results/assignment3/a3_exercises.png) |

![Continuum topology optimization examples](results/assignment3/a3_exercises.png)

The [continuum solver](solveTop99.m) adapts the method and element formulation in Ole Sigmund's [99-line educational MATLAB code](https://www.topopt.mek.dtu.dk/apps-and-software/a-99-line-topology-optimization-code-written-in-matlab).
