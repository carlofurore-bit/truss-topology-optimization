function result = solveTop99(problem, options)
% SOLVETOP99 Adaptation of Ole Sigmund's supplied 99-line code (2000/2002).
% Same Q4 stiffness, SIMP law, sensitivity filter and OC update.
% Additions: separate loads, passive voids and histories at consistent designs.
% This function computes results only. run_assignment3 displays the plots.
if nargin < 2
    options = struct;
end
if ~isfield(options, 'maxIter'), options.maxIter = 2000; end
if ~isfield(options, 'tolerance'), options.tolerance = 0.01; end
if ~isfield(options, 'ocTolerance'), options.ocTolerance = 1e-8; end

nelx = problem.nelx;
nely = problem.nely;
numberOfElements = nelx * nely;
numberOfDofs = 2 * (nelx+1) * (nely+1);
elementStiffness = stiffnessQ4;

% 1. Prepare element DOFs and sparse assembly indices once.
elementDofs = zeros(numberOfElements, 8);
for column = 1:nelx
    for row = 1:nely
        element = row + (column-1)*nely;
        n1 = (nely+1)*(column-1) + row;
        n2 = (nely+1)*column + row;
        elementDofs(element,:) = [2*n1-1,2*n1,2*n2-1,2*n2, ...
            2*n2+1,2*n2+2,2*n1+1,2*n1+2];
    end
end
assemblyRows = reshape(kron(elementDofs,ones(8,1))',[],1);
assemblyColumns = reshape(kron(elementDofs,ones(1,8))',[],1);
freeDofs = setdiff(1:numberOfDofs, problem.fixedDofs);
filter = sensitivityWeights(nelx,nely,problem.filterRadius);
filterSums = sum(filter,2);

% 2. Use the same uniform initial density as top.m, except inside the hole.
density = problem.volumeFraction * ones(nely,nelx);
density(problem.passive) = 1e-4;
history.objective = zeros(options.maxIter+1,1);
history.volumeFraction = zeros(options.maxIter+1,1);
history.change = zeros(options.maxIter+1,1);
[objective, gradient, displacement, compliances] = analyze(density);
history.objective(1) = objective;
history.volumeFraction(1) = mean(density(:));

% 3. Repeatedly filter sensitivities and redistribute material using OC.
for iteration = 1:options.maxIter
    filteredGradient = (filter*(density(:).*gradient(:))) ./ ...
        (density(:).*filterSums);
    filteredGradient = reshape(filteredGradient,nely,nelx);
    newDensity = updateOC(density,filteredGradient,problem,options.ocTolerance);
    change = max(abs(newDensity(:)-density(:)));
    density = newDensity;
    [objective, gradient, displacement, compliances] = analyze(density);
    history.objective(iteration+1) = objective;
    history.volumeFraction(iteration+1) = mean(density(:));
    history.change(iteration+1) = change;
    if change <= options.tolerance
        break;
    end
end

history.iteration = (0:iteration)';
history.objective = history.objective(1:iteration+1);
history.volumeFraction = history.volumeFraction(1:iteration+1);
history.change = history.change(1:iteration+1);
result.problem = problem;
result.density = density;
result.objective = objective;
result.compliances = compliances;
result.displacement = displacement;
result.history = history;
result.iterations = iteration;
result.converged = change <= options.tolerance;
result.grayFraction = mean(density(~problem.passive)>0.1 & density(~problem.passive)<0.9);
if ~result.converged
    warning('TOP99:MaxIterations','%s: density change %.4g after %d updates.', ...
        problem.name,change,iteration);
end

    function [compliance, derivative, u, caseCompliance] = analyze(x)
        values = reshape(elementStiffness(:)*(x(:)'.^problem.penal),[],1);
        stiffness = sparse(assemblyRows,assemblyColumns,values,numberOfDofs,numberOfDofs);
        stiffness = (stiffness+stiffness')/2;
        u = zeros(numberOfDofs,size(problem.loads,2));
        u(freeDofs,:) = stiffness(freeDofs,freeDofs)\problem.loads(freeDofs,:);
        derivative = zeros(numberOfElements,1);
        caseCompliance = zeros(size(problem.loads,2),1);
        for loadCase = 1:size(problem.loads,2)
            nodalDisplacements = u(:,loadCase);
            localDisplacements = nodalDisplacements(elementDofs);
            elementEnergy = sum((localDisplacements*elementStiffness).*localDisplacements,2);
            caseCompliance(loadCase) = problem.loads(:,loadCase)'*u(:,loadCase);
            derivative = derivative - problem.weights(loadCase)*problem.penal* ...
                x(:).^(problem.penal-1).*elementEnergy;
        end
        compliance = problem.weights'*caseCompliance;
        derivative = reshape(derivative,nely,nelx);
    end
end

function newDensity = updateOC(density,gradient,problem,tolerance)
% Same move limit and multiplier bisection as the supplied top.m.
lowerMultiplier = 0;
upperMultiplier = 100000;
move = 0.2;
while upperMultiplier-lowerMultiplier > tolerance
    multiplier = (lowerMultiplier+upperMultiplier)/2;
    newDensity = max(0.001,max(density-move, ...
        min(1,min(density+move,density.*sqrt(-gradient/multiplier)))));
    % Restore the hole BEFORE evaluating volume in every bisection trial.
    newDensity(problem.passive) = 1e-4;
    if sum(newDensity(:)) > problem.volumeFraction*numel(density)
        lowerMultiplier = multiplier;
    else
        upperMultiplier = multiplier;
    end
end
end

function filter = sensitivityWeights(nelx,nely,radius)
% H_ij = max(0,rmin-distance), identical to check() in the supplied code.
maximumEntries = nelx*nely*(2*floor(radius)+1)^2;
rows = zeros(maximumEntries,1); columns = rows; values = rows;
entry = 0;
for column = 1:nelx
    for row = 1:nely
        element = row+(column-1)*nely;
        for otherColumn = max(1,column-floor(radius)):min(nelx,column+floor(radius))
            for otherRow = max(1,row-floor(radius)):min(nely,row+floor(radius))
                weight = max(0,radius-hypot(column-otherColumn,row-otherRow));
                if weight>0
                    entry=entry+1;
                    rows(entry)=element;
                    columns(entry)=otherRow+(otherColumn-1)*nely;
                    values(entry)=weight;
                end
            end
        end
    end
end
filter=sparse(rows(1:entry),columns(1:entry),values(1:entry),nelx*nely,nelx*nely);
end

function stiffness = stiffnessQ4
% Ole Sigmund's unit-square plane-stress element: E=1, nu=0.3, thickness=1.
nu = 0.3;
k = [1/2-nu/6,1/8+nu/8,-1/4-nu/12,-1/8+3*nu/8, ...
    -1/4+nu/12,-1/8-nu/8,nu/6,1/8-3*nu/8];
stiffness = 1/(1-nu^2)* ...
    [k(1) k(2) k(3) k(4) k(5) k(6) k(7) k(8);
     k(2) k(1) k(8) k(7) k(6) k(5) k(4) k(3);
     k(3) k(8) k(1) k(6) k(7) k(4) k(5) k(2);
     k(4) k(7) k(6) k(1) k(8) k(3) k(2) k(5);
     k(5) k(6) k(7) k(8) k(1) k(2) k(3) k(4);
     k(6) k(5) k(4) k(3) k(2) k(1) k(8) k(7);
     k(7) k(4) k(5) k(2) k(3) k(8) k(1) k(6);
     k(8) k(3) k(2) k(5) k(4) k(7) k(6) k(1)];
end
