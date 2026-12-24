% script_test_fcn_AStar_generateCostGraph.m
% tests fcn_AStar_generateCostGraph.m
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

%% DEMO case: The distances between points, and to the nearest finish
figNum = 10001;
titleString = sprintf('DEMO case: The distances between points, and to the nearest finish');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% Four points, one [x y] row each. Points 3 and 4 are finishes
points = [0 0; 3 4; 6 0; 3 10];

% The call, exactly as you would type it:
%   points - the coordinates of every point, defined above
%   [3 4]  - the numbers of the finish points
%   FigNum - the figure to plot into (omit it for no plot)
[costGraph, heuristicCosts] = fcn_AStar_generateCostGraph(points, [3 4], FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
assert(isequal(size(costGraph),[4 4]) && isequal(size(heuristicCosts),[1 4]));
assert(max(abs(costGraph(1,:)-[0 5 6 sqrt(109)]))<1e-12);
assert(isequal(costGraph,costGraph'));
assert(max(abs(heuristicCosts-[6 5 0 0]))<1e-12); % point 2 is 5 from finish 3, and 6 from finish 4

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

%% TEST case: The three cost modes
figNum = 20001;
titleString = sprintf('TEST case: The three cost modes');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

points = [0 0 0; 3 4 12; 3 4 0]; % 5 apart in x and y, 12 apart in time
[costGraph, heuristicCosts] = fcn_AStar_generateCostGraph(points, 2, CostMode="distance");
assert(max(abs(costGraph-[0 5 5; 5 0 0; 5 0 0]),[],'all')<1e-12 && max(abs(heuristicCosts-[5 0 0]))<1e-12);
[costGraph, heuristicCosts] = fcn_AStar_generateCostGraph(points, 2, CostMode="distanceAndTime");
assert(max(abs(costGraph-[0 13 5; 13 0 12; 5 12 0]),[],'all')<1e-12 && max(abs(heuristicCosts-[13 0 12]))<1e-12);
[costGraph, heuristicCosts] = fcn_AStar_generateCostGraph(points, 2, CostMode="time");
assert(isequal(costGraph,[0 12 0; 12 0 12; 0 12 0]) && isequal(heuristicCosts,[12 0 12]));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: A points table is used by its first two columns only
figNum = 20002;
titleString = sprintf('TEST case: A points table is used by its first two columns only');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

polytopes = fcn_AStar_definePolytopes({[2 -1; 3 -1; 3 2; 2 2]});
[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [0 0], [5 0]);
pointTable = [allPoints; startPoint; finishPoint];
costGraph = fcn_AStar_generateCostGraph(pointTable, 6);
assert(isequal(costGraph,fcn_AStar_generateCostGraph(pointTable(:,1:2), 6)));
assert(costGraph(5,6)==5);

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: Wrong inputs are errors, each with its own ID
figNum = 20003;
titleString = sprintf('TEST case: Wrong inputs are errors, each with its own ID');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

badCases = {
    {[1;2],1},                                   'AStar:generateCostGraph:badPoints';    % one column
    {[0 0; NaN 1],1},                            'AStar:generateCostGraph:badPoints';    % a NaN
    {[0 0; 1 1],3},                              'AStar:generateCostGraph:badPointIDs';  % no such point
    {[0 0; 1 1],[]},                             'AStar:generateCostGraph:badPointIDs';  % no finish
    {[0 0; 1 1],1,'CostMode',"fuel"},            'AStar:generateCostGraph:badOption';    % no such mode
    {[0 0; 1 1],1,'CostMode',"time"},            'AStar:generateCostGraph:badPoints';    % no time column
    {[0 0 1 1 1; 1 1 2 1 1],1,'CostMode',"time"},'AStar:generateCostGraph:badPoints'};   % column 3 is a point ID here
for ith_case = 1:size(badCases,1)
    flag_errored = false;
    try
        fcn_AStar_generateCostGraph(badCases{ith_case,1}{:});
    catch ME
        flag_errored = true;
        assert(strcmp(ME.identifier, badCases{ith_case,2}), 'case %.0f: error ID %s', ith_case, ME.identifier);
    end
    assert(flag_errored, 'case %.0f did not error', ith_case);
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

result = fcn_AStar_generateCostGraph([0 0; 3 4; 6 0], 3, FigNum=[]);
assert(~isempty(result));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

result = fcn_AStar_generateCostGraph([0 0; 3 4; 6 0], 3, FigNum=-1);

% The same answer as in normal mode
resultNormal = fcn_AStar_generateCostGraph([0 0; 3 4; 6 0], 3, FigNum=[]);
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
points = [0 0; 3 4; 6 0];
fprintf(1,'Timing %.0f calls in each of three modes (about 1 s)...\n', Niterations);

% Normal mode
tic;
for ith_test = 1:Niterations
    result = fcn_AStar_generateCostGraph(points, 3, FigNum=[]);
end
slow_method = toc;

% Fast mode, FigNum=-1
tic;
for ith_test = 1:Niterations
    result = fcn_AStar_generateCostGraph(points, 3, FigNum=-1);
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
        result = fcn_AStar_generateCostGraph(points, 3, FigNum=[]);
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

    %% Fails because there is no point 3
    fcn_AStar_generateCostGraph([0 0; 1 1], 3);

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
