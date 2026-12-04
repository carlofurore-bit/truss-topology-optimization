function results = run_assignment3(options)
% RUN_ASSIGNMENT3 Solve all four Training 7 exercises and display the results.
% No files are saved. Use results = run_assignment3 to retain the solutions.
if nargin < 1, options = struct; end

% Exercise 1: vary one parameter at a time about (p,rmin)=(3,1.5).
parameters = [3 1.5;1 1.5;2 1.5;4 1.5;3 0.5;3 3.0];
results.study = cell(size(parameters,1),1);
figure('Name','Assignment 3 - MBB parameter study','Theme','light');
tiledlayout(3,2);
for caseIndex = 1:size(parameters,1)
    problem = makeContinuumProblem(1);
    problem.penal = parameters(caseIndex,1);
    problem.filterRadius = parameters(caseIndex,2);
    solution = solveTop99(problem,options);
    results.study{caseIndex} = solution;
    nexttile; showDensity(solution);
    title(sprintf('p = %g, r = %g; C = %.3f',problem.penal,problem.filterRadius,solution.objective));
end

% Exercises 2-4: cantilever, separate/simultaneous forces, and passive hole.
problems = {makeContinuumProblem(2),makeContinuumProblem(3,'simultaneous'), ...
    makeContinuumProblem(3,'separate'),makeContinuumProblem(4)};
results.exercises = cell(4,1);
figure('Name','Assignment 3 - Exercises 2 to 4','Theme','light');
tiledlayout(2,2);
for caseIndex = 1:4
    solution = solveTop99(problems{caseIndex},options);
    results.exercises{caseIndex} = solution;
    nexttile; showDensity(solution);
    title(sprintf('%s; C = %.3f',solution.problem.name,solution.objective));
end

figure('Name','Assignment 3 - Iteration histories','Theme','light');
tiledlayout(2,3);
mainCases = [results.study(1);results.exercises];
for caseIndex = 1:numel(mainCases)
    solution = mainCases{caseIndex}; history = solution.history;
    nexttile;
    yyaxis left; plot(history.iteration,history.objective,'LineWidth',1.3);
    ylabel('Compliance');
    yyaxis right; plot(history.iteration,history.volumeFraction,'LineWidth',1.3);
    hold on; yline(solution.problem.volumeFraction,'--'); ylim([0 1]); ylabel('Volume fraction');
    xlabel('Iteration'); title(solution.problem.name); grid on;
end

allCases = [results.study;results.exercises];
fprintf('\nAssignment 3 results (normalized units)\n');
for caseIndex = 1:numel(allCases)
    solution = allCases{caseIndex};
    fprintf('%s | p=%g r=%g | C=%.6f | V=%.6f | %d iterations\n', ...
        solution.problem.name,solution.problem.penal,solution.problem.filterRadius, ...
        solution.objective,solution.history.volumeFraction(end),solution.iterations);
end
end

function showDensity(solution)
imagesc(1-solution.density,[0 1]); colormap(gray);
axis equal tight off;
end
