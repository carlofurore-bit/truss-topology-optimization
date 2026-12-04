function problem = makeContinuumProblem(exercise, scenario)
% MAKECONTINUUMPROBLEM Loads, supports and parameters from Training 7.
% Node numbers increase down each column, starting at the upper-left corner.
if nargin < 2
    scenario = 'simultaneous';
end

switch exercise
    case 1
        parameters = [60, 20, 0.5, 3, 1.5];
        name = 'Half MBB beam';
    case 2
        parameters = [32, 20, 0.4, 3, 1.2];
        name = 'Cantilever';
    case 3
        parameters = [30, 30, 0.4, 3, 1.2];
        name = ['Two forces: ', scenario];
    case 4
        parameters = [45, 30, 0.5, 3, 1.5];
        name = 'Cantilever with a circular hole';
    otherwise
        error('Exercise must be 1, 2, 3 or 4.');
end

problem.name = name;
problem.nelx = parameters(1);
problem.nely = parameters(2);
problem.volumeFraction = parameters(3);
problem.penal = parameters(4);
problem.filterRadius = parameters(5);
problem.exercise = exercise;
numberOfDofs = 2 * (problem.nelx + 1) * (problem.nely + 1);
bottomRight = numberOfDofs;
topRight = 2 * (problem.nelx * (problem.nely + 1) + 1);
problem.loads = sparse(numberOfDofs, 1);

if exercise == 1
    problem.loads(2) = -1;
    problem.fixedDofs = union(1:2:2*(problem.nely+1), bottomRight);
else
    problem.fixedDofs = 1:2*(problem.nely+1);
    if exercise == 3
        if strcmp(scenario, 'separate')
            problem.loads = sparse(numberOfDofs, 2);
            problem.loads(topRight, 1) = 1;
            problem.loads(bottomRight, 2) = -1;
        elseif strcmp(scenario, 'simultaneous')
            problem.loads(topRight) = 1;
            problem.loads(bottomRight) = -1;
        else
            error('Scenario must be simultaneous or separate.');
        end
    else
        problem.loads(bottomRight) = -1;
    end
end
% Training 7 p.13 asks for BOTH weights equal to one, not one half.
problem.weights = ones(size(problem.loads, 2), 1);
problem.passive = false(problem.nely, problem.nelx);
if exercise == 4
    [column, row] = meshgrid(1:problem.nelx, 1:problem.nely);
    problem.passive = (row-problem.nely/2).^2 + ...
        (column-problem.nelx/3).^2 < (problem.nely/3)^2;
end
end
