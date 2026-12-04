# Structural Topology Optimization in MATLAB

Three studies on distributing material to improve structural stiffness under a volume constraint, from discrete trusses to two-dimensional continua.

**[Read the complete technical report (PDF)](docs/topology-optimization-reports.pdf)**

| Study | Run in MATLAB | Preview |
| --- | --- | --- |
| Plane truss at four volume fractions | [run_assignment1.m](run_assignment1.m) | [Optimized structures](results/assignment1/optimized_structures.png) |
| Motorcycle frame with two loading cases | [run_assignment2.m](run_assignment2.m) | [Compliance trade-off](results/assignment2/compliance_tradeoff.png) |
| Continuum topology optimization | [run_assignment3.m](run_assignment3.m) | [Parameter study](results/assignment3/a3_study.png) · [Examples](results/assignment3/a3_exercises.png) · [Convergence](results/assignment3/a3_histories.png) |

![Continuum topology optimization examples](results/assignment3/a3_exercises.png)

## Run the studies

Open MATLAB in the repository root and run the desired assignment:

```matlab
assignment1 = run_assignment1;
assignment2 = run_assignment2;
assignment3 = run_assignment3;
```

The functions display plots and return computed results. The saved figures and tables are reference outputs and are not overwritten. Assignments 1 and 2 use the included geometry and the [CONLIN solver](solveConlin.m). Its default uses `fsolve` when available and `fzero` otherwise. Assignment 3 uses base MATLAB and normalized material units. It covers the half-MBB beam, cantilever, simultaneous and independent loads, and a prescribed circular void.

The [continuum solver](solveTop99.m) adapts the method and element formulation in Ole Sigmund's [99-line educational MATLAB code](https://www.topopt.mek.dtu.dk/apps-and-software/a-99-line-topology-optimization-code-written-in-matlab). [Archived numerical summary for Assignments 1 and 2](REPORT.md).
