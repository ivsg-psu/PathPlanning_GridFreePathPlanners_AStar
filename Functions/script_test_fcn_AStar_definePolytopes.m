% script_test_fcn_AStar_definePolytopes.m
% tests fcn_AStar_definePolytopes.m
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
% - Added BUG case 90001: obstacles whose own sides cross (B002)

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

%% DEMO case: Two obstacles
figNum = 10001;
titleString = sprintf('DEMO case: Two obstacles');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% The corners: one cell per obstacle, one [x y] row per corner, in order
% around the obstacle
verticesByObstacle = {[0 0; 4 0; 4 2; 0 2], [6 0; 9 0; 6 4]};

% The call, exactly as you would type it:
%   verticesByObstacle - the corners of each obstacle, defined above
%   FigNum             - the figure to plot into (omit it for no plot)
polytopes = fcn_AStar_definePolytopes(verticesByObstacle, FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
% Check variable types
assert(isstruct(polytopes));
assert(all(isfield(polytopes,{'vertices','xv','yv','distances','mean','area','max_radius'})));

% Check variable sizes
assert(isequal(size(polytopes),[1 2]));
assert(isequal(size(polytopes(1).vertices),[5 2]));
assert(isequal(size(polytopes(2).xv),[1 3]));

% Check variable values: a 4 x 2 rectangle, and a 3-4-5 triangle
assert(isequal(polytopes(1).vertices(end,:),[0 0]));
assert(isequal(polytopes(1).distances,[4 2 4 2]));
assert(max(abs(polytopes(1).mean-[2 1]))<1e-12);
assert(abs(polytopes(1).area-8)<1e-12);
assert(abs(polytopes(1).max_radius-sqrt(5))<1e-12);
assert(isequal(polytopes(2).distances,[3 5 4]));
assert(max(abs(polytopes(2).mean-[7 4/3]))<1e-12);
assert(abs(polytopes(2).area-6)<1e-12);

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

%% TEST case: A repeated first corner changes nothing
figNum = 20001;
titleString = sprintf('TEST case: A repeated first corner changes nothing');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

openList   = fcn_AStar_definePolytopes({[0 0; 1 0; 0 1]}, FigNum=[]);
closedList = fcn_AStar_definePolytopes({[0 0; 1 0; 0 1; 0 0]}, FigNum=[]);
assert(isequal(openList,closedList));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: The direction around the obstacle does not change its size
figNum = 20002;
titleString = sprintf('TEST case: The direction around the obstacle does not change its size');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

corners = [0 0; 5 1; 4 4; 1 3];
oneWay   = fcn_AStar_definePolytopes({corners}, FigNum=[]);
otherWay = fcn_AStar_definePolytopes({flipud(corners)}, FigNum=[]);
assert(oneWay.area>0 && abs(oneWay.area-otherWay.area)<1e-12);
assert(max(abs(oneWay.mean-otherWay.mean))<1e-12);

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: A small obstacle far from the origin keeps its accuracy
figNum = 20003;
titleString = sprintf('TEST case: A small obstacle far from the origin keeps its accuracy');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

offset = [1e6 -2e6];
polytopes = fcn_AStar_definePolytopes({[0 0; 1 0; 1 1; 0 1]+offset}, FigNum=[]);
assert(abs(polytopes.area-1)<1e-9);
assert(max(abs(polytopes.mean-offset-[0.5 0.5]))<1e-6);

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: Wrong inputs are errors, each with its own ID
figNum = 20004;
titleString = sprintf('TEST case: Wrong inputs are errors, each with its own ID');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

badCases = {
    {[0 0; 1 0; 0 1]},      'AStar:definePolytopes:badVertices';  % not in a cell
    {{}},                   'AStar:definePolytopes:badVertices';  % no obstacles
    {{[0 0; 1 1]}},         'AStar:definePolytopes:badVertices';  % two corners
    {{[0 0; 1 1; 0 0]}},    'AStar:definePolytopes:badVertices';  % two different corners
    {{[0 0; 1 1; 2 2]}},    'AStar:definePolytopes:badVertices';  % all on one line
    {{[0 0; 1 0; NaN 1]}},  'AStar:definePolytopes:badVertices';  % a NaN
    {{ones(3,3)}},          'AStar:definePolytopes:badVertices'}; % three columns
for ith_case = 1:size(badCases,1)
    flag_errored = false;
    try
        fcn_AStar_definePolytopes(badCases{ith_case,1}{:});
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

verticesByObstacle = {[0 0; 4 0; 4 2; 0 2], [6 0; 9 0; 6 4]};
result = fcn_AStar_definePolytopes(verticesByObstacle, FigNum=[]);
assert(~isempty(result));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

verticesByObstacle = {[0 0; 4 0; 4 2; 0 2], [6 0; 9 0; 6 4]};
result = fcn_AStar_definePolytopes(verticesByObstacle, FigNum=-1);

% The same answer as in normal mode
resultNormal = fcn_AStar_definePolytopes(verticesByObstacle, FigNum=[]);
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
verticesByObstacle = {[0 0; 4 0; 4 2; 0 2], [6 0; 9 0; 6 4]};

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
    result = fcn_AStar_definePolytopes(verticesByObstacle, FigNum=[]);
end
slow_method = toc;

% Fast mode, FigNum=-1
waitbar(1/3, progressBar, 'Timing fast mode...');
tic;
for ith_test = 1:Niterations
    result = fcn_AStar_definePolytopes(verticesByObstacle, FigNum=-1);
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
        result = fcn_AStar_definePolytopes(verticesByObstacle, FigNum=[]);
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

%% BUG case: An obstacle whose own sides cross was accepted, with a wrong area
% (B002) A bow tie of 10 square units was given an area of 6 and a mean at
% one of its ends. A symmetric one was refused, but as "on one line".
figNum = 90001;
titleString = sprintf('BUG case: An obstacle whose own sides cross');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

starAngles = 90 + 144*(0:4)'; % a five-pointed star, drawn without lifting the pen
crossingShapes = {
    [0 0; 6 4; 6 0; 0 2];                 % an uneven bow tie
    [0 0; 2 2; 2 0; 0 2];                 % a symmetric bow tie: its two halves cancel
    [cosd(starAngles) sind(starAngles)];  % the star
    [0 0; 6 4; 6 0; 0 2] + [1e6 -2e6]};   % far from the origin
for ith_shape = 1:numel(crossingShapes)
    flag_errored = false;
    try
        fcn_AStar_definePolytopes(crossingShapes(ith_shape), FigNum=[]);
    catch ME
        flag_errored = true;
        assert(strcmp(ME.identifier,'AStar:definePolytopes:sidesCross'), 'shape %.0f: error ID %s', ith_shape, ME.identifier);
    end
    assert(flag_errored, 'shape %.0f did not error', ith_shape);
end

% The message names the obstacle and the two sides
try
    fcn_AStar_definePolytopes({[0 0; 1 0; 0 1], [0 0; 6 4; 6 0; 0 2]}, FigNum=[]);
catch ME
    assert(contains(ME.message,'Obstacle 2') && contains(ME.message,'sides 1 and 3'));
end

% Shapes whose sides only touch are still accepted, with the right area
touchingShapes = {
    [0 0; 4 0; 4 4; 2 4; 2 0; 2 4; 0 4],                         16;  % a slit across a square
    [0 0; 6 0; 6 6; 0 6; 0 0; 2 2; 2 4; 4 4; 4 2; 2 2],          32;  % a ring, joined by a side used twice
    [0 0; 2 0; 1 1; 2 2; 0 2; 1 1],                               2;  % two halves that share a corner
    [0 0; 0 0; 1 0; 2 0; 2 2; 0 2],                               4}; % a corner twice, and one in mid-side
for ith_shape = 1:size(touchingShapes,1)
    polytopes = fcn_AStar_definePolytopes(touchingShapes(ith_shape,1), FigNum=[]);
    assert(abs(polytopes.area-touchingShapes{ith_shape,2})<1e-12, 'shape %.0f: area %.4f', ith_shape, polytopes.area);
end

% Random shapes whose sides cannot cross, since their corners go once
% around a middle point: none may be refused. Each has an extra corner in
% the middle of a side, where rounding could look like a crossing.
rng(2);
for ith_shape = 1:300
    numCorners = randi([5 25]);
    angles = 2*pi*((1:numCorners)' + 0.8*rand(numCorners,1))/numCorners; % gaps of less than half a turn
    corners = (0.05+rand(numCorners,1)).*[cos(angles) sin(angles)]*10^(6*rand-3);
    corners = [corners(1,:); mean(corners(1:2,:),1); corners(2:end,:)];
    fcn_AStar_definePolytopes({corners + randn(1,2)*1000*max(abs(corners(:)))}, FigNum=[]);
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Fail conditions
if 1==0

    %% Fails because the obstacle has only two corners
    fcn_AStar_definePolytopes({[0 0; 1 1]});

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
