% script_test_fcn_AStar_planPath.m
% tests fcn_AStar_planPath.m
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - first write of the code

% TO-DO:
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


%% Set up the workspace
close all

%% Code demos start here
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%   _____                              ____   __    _____          _
%  |  __ \                            / __ \ / _|  / ____|        | |
%  | |  | | ___ _ __ ___   ___  ___  | |  | | |_  | |     ___   __| | ___
%  | |  | |/ _ \ '_ ` _ \ / _ \/ __| | |  | |  _| | |    / _ \ / _` |/ _ \
%  | |__| |  __/ | | | | | (_) \__ \ | |__| | |   | |___| (_) | (_| |  __/
%  |_____/ \___|_| |_| |_|\___/|___/  \____/|_|    \_____\___/ \__,_|\___|
%
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Demos%20Of%20Code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 1
%
% Each DEMO case is written to be copied: the call is on its own line,
% exactly as a person would type it, with a comment explaining each input.
% Anything only the test needs is marked "For automatic testing only".
% Checks that need captured output (evalc) or hidden setup go in the TEST
% cases below, never here.

close all;
fprintf(1,'Figure: 1XXXXXX: DEMO cases\n');

%% DEMO case: The cheapest route on a small graph
figNum = 10001;
titleString = sprintf('DEMO case: The cheapest route on a small graph');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% Four points: 1 is the start, 4 is the finish
points = [0 0; 3 4; 3 -1; 6 0];

% Which points can be reached from which: 1 in row i, column j if point j
% can be reached from point i. Points 1 and 4 cannot reach each other
visibilityGraph = [1 1 1 0; 1 1 0 1; 1 0 1 1; 0 1 1 1];

% The cost of each leg, and the least it can cost to go on to the finish
[costGraph, heuristicCosts] = fcn_AStar_generateCostGraph(points, 4);

% The call, exactly as you would type it:
%   visibilityGraph - which points can be reached from which, defined above
%   costGraph       - what each leg costs, made above
%   heuristicCosts  - the least it can cost from each point to the finish
%   1               - the number of the start point
%   4               - the number of the finish point
%   Points          - the points' coordinates, only needed for the plot
%   FigNum          - the figure to plot into (omit it for no plot)
[cost, routeIDs] = fcn_AStar_planPath(visibilityGraph, costGraph, heuristicCosts, 1, 4, Points=points, FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
assert(isequal(size(cost),[1 1]));
assert(isequal(routeIDs,[1 3 4]));
assert(abs(cost-2*sqrt(10))<1e-12);

% Make sure plot opened up
assert(~isempty(findobj(figHandle,'Type','axes')));

%% DEMO case: The best of several finishes
figNum = 10002;
titleString = sprintf('DEMO case: The best of several finishes');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% Points 4 and 5 are both finishes. 4 is closer in a straight line, but the
% way to it is longer
points = [0 0; 0 6; 4 0; 3 3; 7 0];
visibilityGraph = [1 1 1 0 0; 1 1 0 1 0; 1 0 1 0 1; 0 1 0 1 0; 0 0 1 0 1];
[costGraph, heuristicCosts] = fcn_AStar_generateCostGraph(points, [4 5]);

% The call, as above, with the numbers of both finishes
[cost, routeIDs] = fcn_AStar_planPath(visibilityGraph, costGraph, heuristicCosts, 1, [4 5], Points=points, FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
assert(isequal(routeIDs,[1 3 5]));
assert(abs(cost-7)<1e-12);

% Make sure plot opened up
assert(~isempty(findobj(figHandle,'Type','axes')));

%% Check assertions for basic operations and function testing
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                              _   _
%      /\                     | | (_)
%     /  \   ___ ___  ___ _ __| |_ _  ___  _ __  ___
%    / /\ \ / __/ __|/ _ \ '__| __| |/ _ \| '_ \/ __|
%   / ____ \\__ \__ \  __/ |  | |_| | (_) | | | \__ \
%  /_/    \_\___/___/\___|_|   \__|_|\___/|_| |_|___/
%
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Assertions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 2

close all;
fprintf(1,'Figure: 2XXXXXX: TEST cases\n');

%% TEST case: No way to the finish ends, with an infinite cost
% The 2D planner this function replaces never ended here
figNum = 20001;
titleString = sprintf('TEST case: No way to the finish ends, with an infinite cost');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

[costGraph, heuristicCosts] = fcn_AStar_generateCostGraph([3 4; 0 0; 6 8], 3);
[cost, routeIDs, searchHistory] = fcn_AStar_planPath([1 1 0; 1 1 0; 0 0 1], costGraph, heuristicCosts, 2, 3);
assert(isinf(cost) && isempty(routeIDs));
assert(isequal(sort([searchHistory.CurrentID]),[1 2])); % it tried every point it could reach

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: The cost is the legs' own, not the heuristic's
% The 2D planner this function replaces took the last leg's cost from the
% heuristic: 5 here, not 10
figNum = 20002;
titleString = sprintf('TEST case: The cost is the legs'' own, not the heuristic''s');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

costGraph = fcn_AStar_generateCostGraph([3 4; 0 0; 6 8], 3);
for heuristicCell = {zeros(1,3), zeros(3,1), []}
    [cost, routeIDs] = fcn_AStar_planPath([1 1 1; 1 1 0; 1 0 1], costGraph, heuristicCell{1}, 2, 3);
    assert(abs(cost-10)<1e-12 && isequal(routeIDs,[2 1 3]));
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: A direct leg that costs more than the way around is not taken
% The planners this function replaces took it, for a cost of 30
figNum = 20003;
titleString = sprintf('TEST case: A direct leg that costs more than the way around is not taken');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

[costGraph, heuristicCosts] = fcn_AStar_generateCostGraph([3 4; 0 0; 6 8], 3);
costGraph(2,3) = 30;
[cost, routeIDs] = fcn_AStar_planPath(ones(3), costGraph, heuristicCosts, 2, 3);
assert(abs(cost-10)<1e-12 && isequal(routeIDs,[2 1 3]));

% The leg costs 30 one way only
[costGraph, heuristicCosts] = fcn_AStar_generateCostGraph([3 4; 0 0; 6 8], 2);
costGraph(2,3) = 30;
[cost, routeIDs] = fcn_AStar_planPath(ones(3), costGraph, heuristicCosts, 3, 2);
assert(abs(cost-10)<1e-12 && isequal(routeIDs,[3 2]));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: The start is a finish
figNum = 20004;
titleString = sprintf('TEST case: The start is a finish');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

[costGraph, heuristicCosts] = fcn_AStar_generateCostGraph([3 4; 0 0; 6 8], [2 3]);
[cost, routeIDs] = fcn_AStar_planPath(ones(3), costGraph, heuristicCosts, 2, [2 3]);
assert(cost==0 && isequal(routeIDs,2));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: On random graphs, the cost equals that of MATLAB's own search
% One to four finishes; costs that are distances, costs above the distance
% and not the same both ways, and no heuristic
figNum = 20005;
titleString = sprintf('TEST case: On random graphs, the cost equals that of MATLAB''s own search');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

rng(5);
numWithoutRoute = 0;
numThroughOthers = 0;
for ith_graph = 1:300
    numPoints = 30;
    finishIDs = numPoints - (0:randi(4)-1);
    startID = randi(20);
    [costGraph, heuristicCosts] = fcn_AStar_generateCostGraph(10*rand(numPoints,3), finishIDs, CostMode="distanceAndTime");
    if mod(ith_graph,3)==1
        costGraph = costGraph.*(1+2*rand(numPoints));
    elseif mod(ith_graph,3)==2
        heuristicCosts = [];
    end
    visibilityGraph = rand(numPoints)<0.08;

    [cost, routeIDs] = fcn_AStar_planPath(visibilityGraph, costGraph, heuristicCosts, startID, finishIDs);

    legCosts = costGraph.*visibilityGraph;
    legCosts(1:numPoints+1:end) = 0; % no leg from a point to itself
    trueCost = min(distances(digraph(legCosts), startID, finishIDs));
    if isinf(trueCost)
        numWithoutRoute = numWithoutRoute + 1;
        assert(isinf(cost) && isempty(routeIDs));
    else
        numThroughOthers = numThroughOthers + (numel(routeIDs)>2);
        assert(abs(cost-trueCost)<1e-9, 'graph %.0f: cost %.6f, but %.6f is possible', ith_graph, cost, trueCost);
        legs = sub2ind([numPoints numPoints], routeIDs(1:end-1), routeIDs(2:end));
        assert(routeIDs(1)==startID && any(routeIDs(end)==finishIDs) && all(visibilityGraph(legs)));
        assert(abs(sum(costGraph(legs))-cost)<1e-9);
    end
end
assert(numWithoutRoute>10 && numThroughOthers>100); % the graphs are a real test

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: On random maps, the same length as the planner that looks as it goes
figNum = 20006;
titleString = sprintf('TEST case: On random maps, the same length as the planner that looks as it goes');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

rng(6);
for ith_map = 1:10
    verticesByObstacle = cell(1,9);
    for ith_obstacle = 1:9
        [column, row] = ind2sub([3 3],ith_obstacle);
        angles = 2*pi*((0:4)' + 0.6*rand(5,1))/5;
        verticesByObstacle{ith_obstacle} = 3.3*[column row] + (0.8+0.7*rand)*[cos(angles) sin(angles)];
    end
    polytopes = fcn_AStar_definePolytopes(verticesByObstacle);
    [allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [0 10*rand], [13 10*rand]);
    pointTable = [allPoints; startPoint; finishPoint];
    numPoints = size(pointTable,1);
    visibilityGraph = false(numPoints);
    for ith_point = 1:numPoints
        visibilityGraph(ith_point,:) = fcn_AStar_findVisiblePoints(pointTable(ith_point,:), pointTable, polytopes)';
    end
    [costGraph, heuristicCosts] = fcn_AStar_generateCostGraph(pointTable, numPoints);

    cost = fcn_AStar_planPath(visibilityGraph, costGraph, heuristicCosts, numPoints-1, numPoints);
    costAsItGoes = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints);
    assert(isfinite(cost) && abs(cost-costAsItGoes)<1e-9);
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: With time as a coordinate, waiting for a gate to open
figNum = 20007;
titleString = sprintf('TEST case: With time as a coordinate, waiting for a gate to open');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% x, y and time. The gate at (5,0) is open only at time 10. The finish at
% (10,0) may be reached at time 20 or 30
points = [0 0 0; 5 0 5; 5 0 10; 10 0 20; 10 0 30];
visibilityGraph = zeros(5);
visibilityGraph(1,[2 3]) = 1;
visibilityGraph(3,[4 5]) = 1; % nothing leads on from point 2: the gate is closed then
[costGraph, heuristicCosts] = fcn_AStar_generateCostGraph(points, [4 5], CostMode="time");
[cost, routeIDs] = fcn_AStar_planPath(visibilityGraph, costGraph, heuristicCosts, 1, [4 5], Points=points, FigNum=figNum);
assert(abs(cost-20)<1e-12 && isequal(routeIDs,[1 3 4]));

% Make sure plot opened up
assert(~isempty(findobj(figHandle,'Type','axes')));

%% TEST case: The search history tells the story of the search
figNum = 20008;
titleString = sprintf('TEST case: The search history tells the story of the search');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

points = [0 0; 3 4; 3 -1; 6 0];
[costGraph, heuristicCosts] = fcn_AStar_generateCostGraph(points, 4);
[cost, ~, searchHistory] = fcn_AStar_planPath([1 1 1 0; 1 1 0 1; 1 0 1 1; 0 1 1 1], costGraph, heuristicCosts, 1, 4);
assert(isequal([searchHistory.CurrentID],[1 3 4]));
assert(isequal(searchHistory(1).OpenIDs,1) && isempty(searchHistory(1).ClosedIDs));
assert(isequal(searchHistory(3).ClosedIDs,[1 3]) && searchHistory(3).CostSoFar(4)==cost);
assert(isequal(searchHistory(3).ParentIDs,[0 1 1 3]));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: Wrong inputs are errors, each with its own ID
figNum = 20009;
titleString = sprintf('TEST case: Wrong inputs are errors, each with its own ID');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

V = ones(3); C = ones(3); h = zeros(1,3);
badCases = {
    {ones(2,3),C,h,1,3},           'AStar:planPath:badGraph';      % not square
    {V,ones(2),h,1,3},             'AStar:planPath:badGraph';      % another size
    {V,-C,h,1,3},                  'AStar:planPath:badCosts';      % negative costs
    {V,nan(3),h,1,3},              'AStar:planPath:badCosts';      % a leg without a cost
    {V,C,[0 0],1,3},               'AStar:planPath:badHeuristic';  % too few
    {V,C,[0 0 -1],1,3},            'AStar:planPath:badHeuristic';  % negative
    {V,C,h,4,3},                   'AStar:planPath:badPointIDs';   % no such start
    {V,C,h,[1 2],3},               'AStar:planPath:badPointIDs';   % two starts
    {V,C,h,1,[]},                  'AStar:planPath:badPointIDs';   % no finish
    {V,C,h,1,2.5},                 'AStar:planPath:badPointIDs';   % not a whole number
    {V,C,h,1,3,'FigNum',figNum},   'AStar:planPath:badPoints'};    % a plot, but no coordinates
for ith_case = 1:size(badCases,1)
    flag_errored = false;
    try
        fcn_AStar_planPath(badCases{ith_case,1}{:});
    catch ME
        flag_errored = true;
        assert(strcmp(ME.identifier, badCases{ith_case,2}), 'case %.0f: error ID %s', ith_case, ME.identifier);
    end
    assert(flag_errored, 'case %.0f did not error', ith_case);
end

% A pair that cannot be reached needs no cost
cost = fcn_AStar_planPath([1 1 0; 1 1 1; 0 1 1], [0 1 nan; 1 0 1; nan 1 0], h, 1, 3);
assert(cost==2);

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Fast Mode Tests
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  ______        _     __  __           _        _______        _
% |  ____|      | |   |  \/  |         | |      |__   __|      | |
% | |__ __ _ ___| |_  | \  / | ___   __| | ___     | | ___  ___| |_ ___
% |  __/ _` / __| __| | |\/| |/ _ \ / _` |/ _ \    | |/ _ \/ __| __/ __|
% | | | (_| \__ \ |_  | |  | | (_) | (_| |  __/    | |  __/\__ \ |_\__ \
% |_|  \__,_|___/\__| |_|  |_|\___/ \__,_|\___|    |_|\___||___/\__|___/
%
%
% See: http://patorjk.com/software/taag/#p=display&f=Big&t=Fast%20Mode%20Tests
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 8

close all;
fprintf(1,'Figure: 8XXXXXX: FAST mode cases\n');

%% Basic example - NO FIGURE
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty figNum\n',figNum);
figure(figNum); close(figNum);

[costGraph, heuristicCosts] = fcn_AStar_generateCostGraph([3 4; 0 0; 6 8], 3);
cost = fcn_AStar_planPath(ones(3), costGraph, heuristicCosts, 2, 3, FigNum=[]);
assert(abs(cost-10)<1e-12);

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

[costGraph, heuristicCosts] = fcn_AStar_generateCostGraph([3 4; 0 0; 6 8], 3);
[cost, routeIDs] = fcn_AStar_planPath(ones(3), costGraph, heuristicCosts, 2, 3, FigNum=-1);

% The same answer as in normal mode
[costNormal, routeNormal] = fcn_AStar_planPath(ones(3), costGraph, heuristicCosts, 2, 3, FigNum=[]);
assert(cost==costNormal && isequal(routeIDs,routeNormal));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Compare speeds of normal mode, checks off by environment variable, and fast mode
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum);
close(figNum);

Niterations = 100;
[costGraph, heuristicCosts] = fcn_AStar_generateCostGraph([3 4; 0 0; 6 8], 3);
visibilityGraph = ones(3);
fprintf(1,'Timing %.0f calls in each of three modes (about 1 s)...\n', Niterations);

% Normal mode
tic;
for ith_test = 1:Niterations
    cost = fcn_AStar_planPath(visibilityGraph, costGraph, heuristicCosts, 2, 3, FigNum=[]);
end
slow_method = toc;

% Fast mode, FigNum=-1
tic;
for ith_test = 1:Niterations
    cost = fcn_AStar_planPath(visibilityGraph, costGraph, heuristicCosts, 2, 3, FigNum=-1);
end
fast_method = toc;

% Input checks turned off by environment variable. The code reads these
% variables only when both are set. Save the user's settings and restore
% them afterward, even if a call errors.
old_check_inputs = getenv("MATLABFLAG_ASTAR_FLAG_CHECK_INPUTS");
old_do_debug     = getenv("MATLABFLAG_ASTAR_FLAG_DO_DEBUG");
setenv("MATLABFLAG_ASTAR_FLAG_CHECK_INPUTS","0");
setenv("MATLABFLAG_ASTAR_FLAG_DO_DEBUG","0");
try
    tic;
    for ith_test = 1:Niterations
        cost = fcn_AStar_planPath(visibilityGraph, costGraph, heuristicCosts, 2, 3, FigNum=[]);
    end
    env_method = toc;
catch ME
    setenv("MATLABFLAG_ASTAR_FLAG_CHECK_INPUTS",old_check_inputs);
    setenv("MATLABFLAG_ASTAR_FLAG_DO_DEBUG",old_do_debug);
    rethrow(ME);
end
setenv("MATLABFLAG_ASTAR_FLAG_CHECK_INPUTS",old_check_inputs);
setenv("MATLABFLAG_ASTAR_FLAG_DO_DEBUG",old_do_debug);

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

% Plot results as bar chart
figure(373737);
clf;
hold on;

barLabels = {'Normal mode','Checks off (environment variable)','Fast mode (FigNum=-1)'};
X = categorical(barLabels);
X = reordercats(X,barLabels); % Forces bars to appear in this exact order, not alphabetized
Y = [slow_method env_method fast_method]*1000/Niterations;
bar(X,Y)
ylabel('Execution time (Milliseconds)')
fprintf(1,'Average time per call (ms): normal %.3f, checks off by environment variable %.3f, fast mode %.3f\n',Y(1),Y(2),Y(3));

%% BUG cases
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  ____  _    _  _____
% |  _ \| |  | |/ ____|
% | |_) | |  | | |  __    ___ __ _ ___  ___  ___
% |  _ <| |  | | | |_ |  / __/ _` / __|/ _ \/ __|
% | |_) | |__| | |__| | | (_| (_| \__ \  __/\__ \
% |____/ \____/ \_____|  \___\__,_|___/\___||___/
%
% See: http://patorjk.com/software/taag/#p=display&v=0&f=Big&t=BUG%20cases
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% All bug case figures start with the number 9

% close all;

%% BUG
% (none yet)

%% Fail conditions
if 1==0

    %% Fails because there is no point 4
    fcn_AStar_planPath(ones(3), ones(3), [], 1, 4);

end


%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   ______                _   _
%  |  ____|              | | (_)
%  | |__ _   _ _ __   ___| |_ _  ___  _ __  ___
%  |  __| | | | '_ \ / __| __| |/ _ \| '_ \/ __|
%  | |  | |_| | | | | (__| |_| | (_) | | | \__ \
%  |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Functions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
