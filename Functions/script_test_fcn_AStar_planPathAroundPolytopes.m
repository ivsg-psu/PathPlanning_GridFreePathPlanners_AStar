% script_test_fcn_AStar_planPathAroundPolytopes.m
% tests fcn_AStar_planPathAroundPolytopes.m
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - first write of the code
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Each section now makes its own inputs: MATLAB's test runner, which the
%   % release check uses, runs every section on its own
% - Added TEST 20008, random maps with concave, touching and overlapping
%   % obstacles, and TEST 20009, larger maps. No planner error was found

% TO-DO:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu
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

%% DEMO case: The shortest route around one obstacle
figNum = 10001;
titleString = sprintf('DEMO case: The shortest route around one obstacle');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% The obstacle: a wall that reaches further up than down
polytopes = fcn_AStar_definePolytopes({[4 -3; 8 -3; 8 6; 4 6]});

% Number the corners, the start at (0,0) and the finish at (12,0)
[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [0 0], [12 0]);

% The call, exactly as you would type it:
%   startPoint, finishPoint - the two ends of the route
%   polytopes               - the obstacle, defined above
%   allPoints               - every corner, numbered
%   FigNum                  - the figure to plot into (omit it for no plot)
[cost, route] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints, FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
% Check variable types
assert(isnumeric(cost));
assert(isnumeric(route));

% Check variable sizes
assert(isscalar(cost));
assert(isequal(size(route),[4 5]));

% Check variable values: under the wall, 5 + 4 + 5
assert(isequal(cost,14));
assert(isequal(route(:,1:2),[0 0; 4 -3; 8 -3; 12 0]));

% Make sure plot opened up
assert(~isempty(findobj(figHandle,'Type','axes')));

%% DEMO case: Dijkstra's method, by turning the heuristic off
figNum = 10002;
titleString = sprintf('DEMO case: Dijkstra''s method, by turning the heuristic off');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% A row of obstacles behind the start, which A* has no reason to explore
polytopes = fcn_AStar_definePolytopes({[4 -3; 8 -3; 8 6; 4 6], [-3 -1; -2 -1; -2 1; -3 1], [-6 -1; -5 -1; -5 1; -6 1]});
[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [0 0], [12 0]);

% The call, exactly as you would type it:
%   HeuristicWeight - 1 (the default) is A*, 0 is Dijkstra's method
%   searchHistory   - one entry per step of the search
[costAStar, routeAStar, historyAStar] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints);
[costDijkstra, routeDijkstra, historyDijkstra] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints, ...
    HeuristicWeight=0, FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
% The same route, found in fewer steps with the heuristic
assert(isequal(costAStar,costDijkstra));
assert(isequal(routeAStar,routeDijkstra));
assert(isstruct(historyAStar));
assert(numel(historyAStar)<numel(historyDijkstra));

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

%% TEST case: A clear path is a straight line
figNum = 20001;
titleString = sprintf('TEST case: A clear path is a straight line');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

polytopes = fcn_AStar_definePolytopes({[1 1; 2 1; 2 2; 1 2]});
[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [0 0], [4 -3]);
[cost, route, searchHistory] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints, FigNum=[]);
assert(isequal(cost,5));
assert(isequal(route,[startPoint; finishPoint]));
assert(isequal([searchHistory.CurrentID],[startPoint(3) finishPoint(3)]));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: No obstacles at all
figNum = 20002;
titleString = sprintf('TEST case: No obstacles at all');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable([], [0 0], [4 -3]);
[cost, route] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, [], allPoints, FigNum=[]);
assert(isequal(cost,5));
assert(isequal(route,[startPoint; finishPoint]));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: No way out gives an infinite cost and an empty route
figNum = 20003;
titleString = sprintf('TEST case: No way out gives an infinite cost and an empty route');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% Four walls around the start, overlapping at the corners
walls = fcn_AStar_definePolytopes({[-3 -3; 3 -3; 3 -2; -3 -2], [-3 2; 3 2; 3 3; -3 3], ...
    [-3 -3; -2 -3; -2 3; -3 3], [2 -3; 3 -3; 3 3; 2 3]});
[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(walls, [0 0], [10 0]);
[cost, route] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, walls, allPoints, FigNum=[]);
assert(isequal(cost,Inf));
assert(isempty(route));

% A finish inside an obstacle cannot be reached either
[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(walls, [10 0], [2.5 0]);
[cost, route] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, walls, allPoints, FigNum=[]);
assert(isequal(cost,Inf));
assert(isempty(route));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: Two equal routes give one of them, the same one every time
figNum = 20004;
titleString = sprintf('TEST case: Two equal routes give one of them, the same one every time');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% A diamond on the straight line: 5 + 5 over the top or under the bottom.
% The corner listed first is found first, so its route is the one returned
topFirst = fcn_AStar_definePolytopes({[4 3; 3 0; 4 -3; 5 0]});
[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(topFirst, [0 0], [8 0]);
[cost, route] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, topFirst, allPoints, FigNum=[]);
assert(isequal(cost,10));
assert(isequal(route(:,1:2),[0 0; 4 3; 8 0]));
for ith_repeat = 1:3
    [~, routeAgain] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, topFirst, allPoints, FigNum=[]);
    assert(isequal(routeAgain,route));
end

bottomFirst = fcn_AStar_definePolytopes({[4 -3; 5 0; 4 3; 3 0]});
[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(bottomFirst, [0 0], [8 0]);
[cost, route] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, bottomFirst, allPoints, FigNum=[]);
assert(isequal(cost,10));
assert(isequal(route(:,1:2),[0 0; 4 -3; 8 0]));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: On random maps, no route enters an obstacle and none is shorter
figNum = 20005;
titleString = sprintf('TEST case: On random maps, no route enters an obstacle and none is shorter');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% Two checks that share no code with the planner or its visibility
% function. (1) Points sampled along the route are never inside an
% obstacle, by MATLAB's inpolygon. (2) MATLAB's own shortestpath, on a
% graph whose lines are also tested by sampling with inpolygon, gives the
% same length
numMaps = 25;
fprintf(1,'Checking %.0f random maps (about 10 s)...\n', numMaps);
randomStream = RandStream('mt19937ar','Seed',1);
for ith_map = 1:numMaps
    polytopes = fcn_INTERNAL_makeRandomMap(randomStream);
    [allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [-1 5], [11 5]);
    [cost, route] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints, FigNum=[]);

    % The cost is the length of the route
    assert(abs(cost-sum(sqrt(sum(diff(route(:,1:2)).^2,2))))<1e-9);

    % (1) The route is clear
    for ith_leg = 1:size(route,1)-1
        assert(fcn_INTERNAL_isClearBySampling(route(ith_leg,1:2),route(ith_leg+1,1:2),polytopes),'map %.0f, leg %.0f',ith_map,ith_leg);
    end

    % (2) No route is shorter
    allXY = [allPoints(:,1:2); startPoint(1:2); finishPoint(1:2)];
    numXY = size(allXY,1);
    weights = zeros(numXY);
    for ith_point = 1:numXY-1
        for jth_point = ith_point+1:numXY
            if fcn_INTERNAL_isClearBySampling(allXY(ith_point,:),allXY(jth_point,:),polytopes)
                weights(ith_point,jth_point) = norm(allXY(ith_point,:)-allXY(jth_point,:));
            end
        end
    end
    [~, costFromMATLAB] = shortestpath(graph(weights+weights'),numXY-1,numXY);
    assert(abs(cost-costFromMATLAB)<1e-9,'map %.0f: %.6f, but shortestpath gives %.6f',ith_map,cost,costFromMATLAB);

    % Dijkstra's method gives the same length
    costDijkstra = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints, HeuristicWeight=0, FigNum=-1);
    assert(abs(cost-costDijkstra)<1e-9);
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: The search history tells the story of the search
figNum = 20006;
titleString = sprintf('TEST case: The search history tells the story of the search');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

polytopes = fcn_AStar_definePolytopes({[4 -3; 8 -3; 8 6; 4 6]});
[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [0 0], [12 0]);
[cost, route, searchHistory] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints, FigNum=[]);

% It begins at the start and ends at the finish, and explores no point twice
exploredIDs = [searchHistory.CurrentID];
assert(exploredIDs(1)==startPoint(3) && exploredIDs(end)==finishPoint(3));
assert(numel(unique(exploredIDs))==numel(exploredIDs));
for ith_step = 1:numel(searchHistory)
    assert(ismember(searchHistory(ith_step).CurrentID,searchHistory(ith_step).OpenIDs));
    assert(isequal(sort(exploredIDs(1:ith_step-1)),reshape(searchHistory(ith_step).ClosedIDs,1,[])));
end

% At the last step, the parents lead back along the route
assert(isequal(searchHistory(end).CostSoFar(finishPoint(3)),cost));
assert(isequal(searchHistory(end).ParentIDs(finishPoint(3)),route(end-1,3)));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: Wrong inputs are errors, each with its own ID
figNum = 20007;
titleString = sprintf('TEST case: Wrong inputs are errors, each with its own ID');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

polytopes = fcn_AStar_definePolytopes({[4 -3; 8 -3; 8 6; 4 6]});
[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [0 0], [12 0]);
wrongIDs = allPoints; wrongIDs(:,3) = wrongIDs(:,3)+10;
badCases = {
    {startPoint, finishPoint, polytopes, allPoints(:,1:2)},                    'AStar:planPathAroundPolytopes:badPoints';    % two columns
    {[0 0], finishPoint, polytopes, allPoints},                                'AStar:planPathAroundPolytopes:badPoints';    % the start is only x and y
    {startPoint, finishPoint*NaN, polytopes, allPoints},                       'AStar:planPathAroundPolytopes:badPoints';    % NaN
    {startPoint, finishPoint, polytopes, wrongIDs},                            'AStar:planPathAroundPolytopes:badPointIDs';  % IDs are not row numbers
    {finishPoint, startPoint, polytopes, allPoints},                           'AStar:planPathAroundPolytopes:badPointIDs';  % the ends swapped
    {startPoint, finishPoint, 'abc', allPoints},                               'AStar:planPathAroundPolytopes:badPolytopes'; % not a structure
    {startPoint, finishPoint, polytopes, allPoints, 'HeuristicWeight', 2},     'AStar:planPathAroundPolytopes:badOption';    % above 1
    {startPoint, finishPoint, polytopes, allPoints, 'HeuristicWeight', NaN},   'AStar:planPathAroundPolytopes:badOption'};   % NaN
for ith_case = 1:size(badCases,1)
    flag_errored = false;
    try
        fcn_AStar_planPathAroundPolytopes(badCases{ith_case,1}{:});
    catch ME
        flag_errored = true;
        assert(strcmp(ME.identifier, badCases{ith_case,2}), 'case %.0f: error ID %s', ith_case, ME.identifier);
    end
    assert(flag_errored, 'case %.0f did not error', ith_case);
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: Concave, touching and overlapping obstacles, on random maps
figNum = 20008;
titleString = sprintf('TEST case: Concave, touching and overlapping obstacles, on random maps');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% The planner's length against MATLAB's own shortestpath, on a graph whose
% lines are tested with MATLAB's own polygon tools (polyshape), so the two
% share no code. "No route" must agree too
numMaps = 15;
mapKinds = {'concave','touching','overlapping'};
fprintf(1,'Checking %.0f random maps of each of %.0f kinds (about 10 s)...\n', numMaps, numel(mapKinds));
for ith_kind = 1:numel(mapKinds)
    randomStream = RandStream('mt19937ar','Seed',ith_kind);
    numRoutesThatTurn = 0;
    for ith_map = 1:numMaps
        polytopes = fcn_INTERNAL_makeRandomMapOfKind(mapKinds{ith_kind}, 4, randomStream);
        [allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [-1 14*rand(randomStream)], [15 14*rand(randomStream)]);
        [cost, route] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints, FigNum=[]);
        costFromMATLAB = fcn_INTERNAL_costFromMATLAB(polytopes, [allPoints; startPoint; finishPoint]);
        assert(isequal(cost,costFromMATLAB) || abs(cost-costFromMATLAB)<1e-6, ...
            '%s map %.0f: %.6f, but shortestpath gives %.6f', mapKinds{ith_kind}, ith_map, cost, costFromMATLAB);
        numRoutesThatTurn = numRoutesThatTurn + (size(route,1)>2);
    end
    % The maps are a real test only if most routes have to turn
    assert(numRoutesThatTurn > numMaps/2);
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: Larger maps
figNum = 20009;
titleString = sprintf('TEST case: Larger maps');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% 25 obstacles, against shortestpath as above
fprintf(1,'Checking maps of 25 and 100 obstacles (about 5 s)...\n');
randomStream = RandStream('mt19937ar','Seed',1);
polytopes = fcn_INTERNAL_makeRandomMapOfKind('concave', 5, randomStream);
[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [-1 8], [18 9]);
cost = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints, FigNum=[]);
costFromMATLAB = fcn_INTERNAL_costFromMATLAB(polytopes, [allPoints; startPoint; finishPoint]);
assert(numel(polytopes)==25);
assert(abs(cost-costFromMATLAB)<1e-6);

% 100 obstacles: A* and Dijkstra's method agree, and no leg of the route is
% blocked, by MATLAB's own polygon tools
polytopes = fcn_INTERNAL_makeRandomMapOfKind('touching', 14, randomStream);
polytopes = polytopes(1:100);
[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [-1 20], [48 25]);
[cost, route] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints, FigNum=[]);
costDijkstra = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints, HeuristicWeight=0, FigNum=-1);
assert(size(route,1)>2);
assert(abs(cost-costDijkstra)<1e-9);
assert(abs(cost-sum(sqrt(sum(diff(route(:,1:2)).^2,2))))<1e-9);
shrunkShapes = fcn_INTERNAL_shrinkToShapes(polytopes);
for ith_leg = 1:size(route,1)-1
    assert(fcn_INTERNAL_isClearByPolyshape(route(ith_leg,1:2),route(ith_leg+1,1:2),polytopes,shrunkShapes),'leg %.0f',ith_leg);
end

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

polytopes = fcn_AStar_definePolytopes({[4 -3; 8 -3; 8 6; 4 6]}); [allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [0 0], [12 0]);
result = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints, FigNum=[]);
assert(~isempty(result));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

polytopes = fcn_AStar_definePolytopes({[4 -3; 8 -3; 8 6; 4 6]}); [allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [0 0], [12 0]);
result = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints, FigNum=-1);

% The same answer as in normal mode
resultNormal = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints, FigNum=[]);
assert(isequal(result,resultNormal));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Compare speeds of normal mode, checks off by environment variable, and fast mode
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum);
close(figNum);

Niterations = 100;
polytopes = fcn_AStar_definePolytopes({[4 -3; 8 -3; 8 6; 4 6]}); [allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [0 0], [12 0]);

% A step that may take more than about 2 s says so first, in one line:
% what it does, and roughly how long. (Here it is quick; the pattern is
% what to copy.)
fprintf(1,'Timing %.0f calls in each of three modes (about 1 s)...\n', Niterations);

% A long loop shows its progress. A waitbar pops up even where other
% figures are hidden, so make it hidden when there is no desktop to show
% it on (matlab -batch, or Claude's MATLAB). Never use dialogs such as
% uiprogressdlg or uialert there: they stop with an error.
if usejava('desktop')
    waitbarVisible = 'on';
else
    waitbarVisible = 'off';
end
progressBar = waitbar(0, 'Timing normal mode...', 'Visible', waitbarVisible);

% Normal mode
tic;
for ith_test = 1:Niterations
    result = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints, FigNum=[]);
end
slow_method = toc;

% Fast mode, FigNum=-1
waitbar(1/3, progressBar, 'Timing fast mode...');
tic;
for ith_test = 1:Niterations
    result = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints, FigNum=-1);
end
fast_method = toc;
waitbar(2/3, progressBar, 'Timing with input checks off...');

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
        result = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints, FigNum=[]);
    end
    env_method = toc;
catch ME
    setenv("MATLABFLAG_ASTAR_FLAG_CHECK_INPUTS",old_check_inputs);
    setenv("MATLABFLAG_ASTAR_FLAG_DO_DEBUG",old_do_debug);
    close(progressBar);
    rethrow(ME);
end
setenv("MATLABFLAG_ASTAR_FLAG_CHECK_INPUTS",old_check_inputs);
setenv("MATLABFLAG_ASTAR_FLAG_DO_DEBUG",old_do_debug);
close(progressBar); % the progress bar is done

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

%% BUG: a tie between the finish and a corner stopped the planner (B001)
figNum = 90001;
titleString = sprintf('BUG case: a tie between the finish and a corner stopped the planner');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% The 2018 planner stopped here with "Index in position 1 exceeds array
% bounds". Over the top, one corner and then the finish: 5 + 5. Under the
% bottom, also 10, but the second obstacle's corner at (6,-1.5) touches
% the last leg. So when the finish is already waiting, a corner with the
% same estimated total, 10, joins it
polytopes = fcn_AStar_definePolytopes({[4 3; 3 0; 4 -3; 5 0], [6 -1.5; 7 -3; 7 -2]});
[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [0 0], [8 0]);
[cost, route] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints, FigNum=[]);
assert(isequal(cost,10));
assert(isequal(route(:,1:2),[0 0; 4 3; 8 0]));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Fail conditions
if 1==0

    %% Fails because the heuristic weight is above 1
    fcn_AStar_planPathAroundPolytopes([0 0 1 -1 0], [1 1 2 -1 0], [], zeros(0,5), HeuristicWeight=2);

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

%% fcn_INTERNAL_makeRandomMap
function polytopes = fcn_INTERNAL_makeRandomMap(randomStream)
% Nine convex obstacles, one in each cell of a 3 x 3 grid, so none overlap
verticesByObstacle = cell(1,9);
for ith_cell = 1:9
    [rowInGrid, columnInGrid] = ind2sub([3 3],ith_cell);
    cellCenter = [columnInGrid-0.5, rowInGrid-0.5]*10/3;
    numCorners = 3 + floor(4*rand(randomStream));
    angles = sort(2*pi*((0:numCorners-1) + 0.6*rand(randomStream,1,numCorners))/numCorners)';
    radius = 0.8 + 0.7*rand(randomStream);
    verticesByObstacle{ith_cell} = cellCenter + radius*[cos(angles) sin(angles)];
end
polytopes = fcn_AStar_definePolytopes(verticesByObstacle);
end % Ends fcn_INTERNAL_makeRandomMap

%% fcn_INTERNAL_isClearBySampling
function isClear = fcn_INTERNAL_isClearBySampling(fromXY, toXY, polytopes)
% True if no point sampled along the line is inside an obstacle. Each
% obstacle is shrunk a hair toward its mean first, so that a line along a
% side does not count as inside.
fractions = linspace(0,1,2001)';
samples = fromXY + fractions.*(toXY-fromXY);
isClear = true;
for ith_polytope = 1:numel(polytopes)
    centerXY = polytopes(ith_polytope).mean;
    shrunkX = centerXY(1) + (1-1e-7)*(polytopes(ith_polytope).xv-centerXY(1));
    shrunkY = centerXY(2) + (1-1e-7)*(polytopes(ith_polytope).yv-centerXY(2));
    if any(inpolygon(samples(:,1),samples(:,2),shrunkX,shrunkY))
        isClear = false;
        return;
    end
end
end % Ends fcn_INTERNAL_isClearBySampling

%% fcn_INTERNAL_makeRandomMapOfKind
function polytopes = fcn_INTERNAL_makeRandomMapOfKind(mapKind, gridSize, randomStream)
% A map on a gridSize x gridSize grid of square cells:
%   'concave'     - a star in each cell, with corners that point inward
%   'touching'    - about half the cells filled whole, so that neighbors
%                   share a side or a corner
%   'overlapping' - a rectangle near each cell, often over its neighbors
cellSize = 10/3;
verticesByObstacle = {};
for ith_cell = 1:gridSize^2
    [columnInGrid, rowInGrid] = ind2sub([gridSize gridSize],ith_cell);
    cellCenter = [columnInGrid-0.5, rowInGrid-0.5]*cellSize;
    switch mapKind
        case 'concave'
            numCorners = 2*(3 + floor(3*rand(randomStream)));
            angles = 2*pi*((0:numCorners-1)' + 0.3*rand(randomStream,numCorners,1))/numCorners;
            radii = 0.9 + 0.7*rand(randomStream,numCorners,1);
            radii(2:2:end) = 0.35*radii(2:2:end);
            verticesByObstacle{end+1} = cellCenter + radii.*[cos(angles) sin(angles)]; %#ok<AGROW>
        case 'touching'
            if rand(randomStream) < 0.55
                % Corners as whole numbers of cells, so that shared corners
                % are exactly equal
                lowerLeft = [columnInGrid-1, rowInGrid-1];
                verticesByObstacle{end+1} = (lowerLeft + [0 0; 1 0; 1 1; 0 1])*cellSize; %#ok<AGROW>
            end
        case 'overlapping'
            shiftXY = (rand(randomStream,1,2)-0.5)*cellSize;
            halfSizes = 0.4 + 1.6*rand(randomStream,1,2);
            verticesByObstacle{end+1} = cellCenter + shiftXY + halfSizes.*[-1 -1; 1 -1; 1 1; -1 1]; %#ok<AGROW>
    end
end
polytopes = fcn_AStar_definePolytopes(verticesByObstacle);
end % Ends fcn_INTERNAL_makeRandomMapOfKind

%% fcn_INTERNAL_shrinkToShapes
function shrunkShapes = fcn_INTERNAL_shrinkToShapes(polytopes)
% Each obstacle as a polyshape, shrunk a hair, so that a line along a side
% does not count as inside
shrunkShapes = cell(1,numel(polytopes));
for ith_polytope = 1:numel(polytopes)
    shrunkShapes{ith_polytope} = polybuffer(polyshape(polytopes(ith_polytope).xv,polytopes(ith_polytope).yv),-1e-7,'JointType','miter');
end
end % Ends fcn_INTERNAL_shrinkToShapes

%% fcn_INTERNAL_isClearByPolyshape
function isClear = fcn_INTERNAL_isClearByPolyshape(fromXY, toXY, polytopes, shrunkShapes)
% True if no part of the line is inside an obstacle, by MATLAB's own
% intersection of a line and a polygon. Obstacles whose circle (mean and
% max_radius) the line does not reach are skipped, to save time.
lineXY = toXY - fromXY;
centersXY = vertcat(polytopes.mean);
fractions = min(max((centersXY-fromXY)*lineXY'/(lineXY*lineXY'),0),1);
distancesSquared = sum((fromXY + fractions.*lineXY - centersXY).^2,2);
isClear = true;
for ith_polytope = find(distancesSquared < ([polytopes.max_radius]'+1e-9).^2)'
    if ~isempty(intersect(shrunkShapes{ith_polytope},[fromXY; toXY]))
        isClear = false;
        return;
    end
end
end % Ends fcn_INTERNAL_isClearByPolyshape

%% fcn_INTERNAL_costFromMATLAB
function cost = fcn_INTERNAL_costFromMATLAB(polytopes, pointTable)
% The length of the shortest route between the last two points, by MATLAB's
% own shortestpath, over every clear line between two points. Two corners
% at the same place are joined by a line of almost no length, because a
% weight of 0 would mean "not joined".
shrunkShapes = fcn_INTERNAL_shrinkToShapes(polytopes);
numXY = size(pointTable,1);
weights = zeros(numXY);
for ith_point = 1:numXY-1
    for jth_point = ith_point+1:numXY
        fromXY = pointTable(ith_point,1:2);
        toXY = pointTable(jth_point,1:2);
        if isequal(fromXY,toXY)
            weights(ith_point,jth_point) = realmin;
        elseif fcn_INTERNAL_isClearByPolyshape(fromXY,toXY,polytopes,shrunkShapes)
            weights(ith_point,jth_point) = norm(toXY-fromXY);
        end
    end
end
[~, cost] = shortestpath(graph(weights+weights'),numXY-1,numXY);
end % Ends fcn_INTERNAL_costFromMATLAB
