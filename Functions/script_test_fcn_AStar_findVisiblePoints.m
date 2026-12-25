% script_test_fcn_AStar_findVisiblePoints.m
% tests fcn_AStar_findVisiblePoints.m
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
% - The VGraph library answers now: case 20001 follows its rule at corners,
%   % and cases 20008 (its allowance) and 20009 (no library) are new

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

%% DEMO case: Which corners can the start see?
figNum = 10001;
titleString = sprintf('DEMO case: Which corners can the start see?');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% The obstacles: two squares, the second one behind the first
polytopes = fcn_AStar_definePolytopes({[2 -1; 4 -1; 4 1; 2 1], [6 -1; 8 -1; 8 1; 6 1]});

% Every corner, and the start, numbered
[allPoints, startPoint] = fcn_AStar_makePointsTable(polytopes, [0 0], [10 0]);

% The call, exactly as you would type it:
%   startPoint - the point to look from
%   allPoints  - the points to look at, one per row
%   polytopes  - the obstacles, defined above
%   FigNum     - the figure to plot into (omit it for no plot)
isVisible = fcn_AStar_findVisiblePoints(startPoint, allPoints, polytopes, FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
% Check variable types
assert(islogical(isVisible));

% Check variable sizes
assert(isequal(size(isVisible),[8 1]));

% Check variable values: only the two near corners of the near square
assert(isequal(isVisible,logical([1 0 0 1 0 0 0 0]')));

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

%% TEST case: A line may end at a corner, but not go on past it
figNum = 20001;
titleString = sprintf('TEST case: A line may end at a corner, but not go on past it');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

square = fcn_AStar_definePolytopes({[0 0; 2 0; 2 2; 0 2]});
% Corner to next corner; part of a side; from outside to a corner; the whole
% side and beyond; the diagonal; past one corner at 45 degrees; just inside
% that corner
fromTo = [0 0  2 0;  0.5 0  1.5 0;  -1 -1  0 0;  -1 0  3 0;  0 0  2 2;  1 3  3 1;  1 2.9  2.9 1];
expected = logical([1 1 1 0 0 0 0]);
for ith_line = 1:size(fromTo,1)
    isVisible = fcn_AStar_findVisiblePoints(fromTo(ith_line,1:2), fromTo(ith_line,3:4), square, FigNum=[]);
    assert(isequal(isVisible,expected(ith_line)), 'line %.0f', ith_line);
    % The same line the other way around gives the same answer
    isVisible = fcn_AStar_findVisiblePoints(fromTo(ith_line,3:4), fromTo(ith_line,1:2), square, FigNum=[]);
    assert(isequal(isVisible,expected(ith_line)), 'line %.0f, reversed', ith_line);
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: Entering and leaving exactly at corners is blocked
figNum = 20002;
titleString = sprintf('TEST case: Entering and leaving exactly at corners is blocked');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% The line crosses the square from corner to corner, starting and ending
% outside it: it meets no side except at its ends
square = fcn_AStar_definePolytopes({[0 0; 2 0; 2 2; 0 2]});
assert(~fcn_AStar_findVisiblePoints([-1 -1], [3 3], square, FigNum=[]));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: A concave obstacle
figNum = 20003;
titleString = sprintf('TEST case: A concave obstacle');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% A U shape, open at the top. Its two inner corners see each other, and a
% point in the opening sees them; across a wall is blocked; from one top
% to the other passes over the opening, which is clear
uShape = fcn_AStar_definePolytopes({[0 0; 6 0; 6 4; 4 4; 4 1; 2 1; 2 4; 0 4]});
assert(fcn_AStar_findVisiblePoints([4 1], [2 1], uShape, FigNum=[]));
assert(isequal(fcn_AStar_findVisiblePoints([3 3], [4 1; 2 1; 7 3; 3 6], uShape, FigNum=[]),logical([1 1 0 1]')));
assert(fcn_AStar_findVisiblePoints([4 4], [2 4], uShape, FigNum=[]));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: Inside an obstacle, everything is blocked
figNum = 20004;
titleString = sprintf('TEST case: Inside an obstacle, everything is blocked');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

square = fcn_AStar_definePolytopes({[0 0; 2 0; 2 2; 0 2]});
assert(~any(fcn_AStar_findVisiblePoints([1 1], [0 0; 2 1; 5 5], square, FigNum=[])));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: No obstacles, and no points
figNum = 20005;
titleString = sprintf('TEST case: No obstacles, and no points');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

assert(isequal(fcn_AStar_findVisiblePoints([0 0], [1 1; 2 2], [], FigNum=[]),true(2,1)));
square = fcn_AStar_definePolytopes({[0 0; 2 0; 2 2; 0 2]});
assert(isequal(size(fcn_AStar_findVisiblePoints([5 5], zeros(0,2), square, FigNum=[])),[0 1]));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: Moving and scaling the map changes nothing
figNum = 20006;
titleString = sprintf('TEST case: Moving and scaling the map changes nothing');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

corners = {[2 -1; 4 -1; 4 1; 2 1], [6 -1; 8 -1; 8 1; 6 1]};
targets = [vertcat(corners{:}); 10 0; 5 5; 3 1];
expected = fcn_AStar_findVisiblePoints([0 0], targets, fcn_AStar_definePolytopes(corners), FigNum=[]);
for mapScale = [1e-3 1 1e4]
    offset = mapScale*[300 -700];
    movedPolytopes = fcn_AStar_definePolytopes(cellfun(@(c) c*mapScale+offset, corners,'UniformOutput',false));
    isVisible = fcn_AStar_findVisiblePoints(offset, targets*mapScale+offset, movedPolytopes, FigNum=[]);
    assert(isequal(isVisible,expected),'scale %g',mapScale);
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: Wrong inputs are errors, each with its own ID
figNum = 20007;
titleString = sprintf('TEST case: Wrong inputs are errors, each with its own ID');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

square = fcn_AStar_definePolytopes({[0 0; 2 0; 2 2; 0 2]});
badCases = {
    {[0 0; 1 1], [5 5], square},  'AStar:findVisiblePoints:badPoint';      % two points to look from
    {[0 0], 5, square},           'AStar:findVisiblePoints:badPoint';      % one column
    {[0 0], [5 NaN], square},     'AStar:findVisiblePoints:badPoint';      % a NaN
    {[0 0], [5 5], 'abc'},        'AStar:findVisiblePoints:badPolytopes'}; % not a structure
for ith_case = 1:size(badCases,1)
    flag_errored = false;
    try
        fcn_AStar_findVisiblePoints(badCases{ith_case,1}{:});
    catch ME
        flag_errored = true;
        assert(strcmp(ME.identifier, badCases{ith_case,2}), 'case %.0f: error ID %s', ith_case, ME.identifier);
    end
    assert(flag_errored, 'case %.0f did not error', ith_case);
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: A line may dip into an obstacle by 0.01% of its size, no more
% VGraph counts that much as rounding. If this test fails, VGraph has changed
% its allowance: correct the number in the function's header too
figNum = 20008;
titleString = sprintf('TEST case: A line may dip into an obstacle by 0.01%% of its size, no more');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% A square of side 1 with a low peak on its top side. From one top corner to
% the other, the line runs just under the peak
for isDeeper = [false true]
    peakHeight = 0.9e-4 + 0.2e-4*isDeeper;
    squareWithPeak = fcn_AStar_definePolytopes({[0 0; 1 0; 1 1; 0.5 1+peakHeight; 0 1]});
    assert(~isDeeper==fcn_AStar_findVisiblePoints([1 1], [0 1], squareWithPeak, FigNum=[]));
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: Without the VGraph library, the error says what to do
figNum = 20009;
titleString = sprintf('TEST case: Without the VGraph library, the error says what to do');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% For automatic testing only: take VGraph off the path, and put it back
% whatever happens
square = fcn_AStar_definePolytopes({[0 0; 2 0; 2 2; 0 2]});
pathBefore = path;
rmpath(fileparts(which('fcn_VGraph_clearAndBlockedPoints')));
errorID = '';
try
    fcn_AStar_findVisiblePoints([-1 -1], [3 3], square, FigNum=-1);
catch ME
    errorID = ME.identifier;
end
path(pathBefore);
assert(strcmp(errorID,'AStar:findVisiblePoints:noVGraph'));
assert(~fcn_AStar_findVisiblePoints([-1 -1], [3 3], square, FigNum=-1)); % it works again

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

polytopes = fcn_AStar_definePolytopes({[2 -1; 4 -1; 4 1; 2 1], [6 -1; 8 -1; 8 1; 6 1]});
result = fcn_AStar_findVisiblePoints([0 0], [2 1; 6 1; 5 5], polytopes, FigNum=[]);
assert(~isempty(result));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

polytopes = fcn_AStar_definePolytopes({[2 -1; 4 -1; 4 1; 2 1], [6 -1; 8 -1; 8 1; 6 1]});
result = fcn_AStar_findVisiblePoints([0 0], [2 1; 6 1; 5 5], polytopes, FigNum=-1);

% The same answer as in normal mode
resultNormal = fcn_AStar_findVisiblePoints([0 0], [2 1; 6 1; 5 5], polytopes, FigNum=[]);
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
polytopes = fcn_AStar_definePolytopes({[2 -1; 4 -1; 4 1; 2 1], [6 -1; 8 -1; 8 1; 6 1]});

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
    result = fcn_AStar_findVisiblePoints([0 0], [2 1; 6 1; 5 5], polytopes, FigNum=[]);
end
slow_method = toc;

% Fast mode, FigNum=-1
waitbar(1/3, progressBar, 'Timing fast mode...');
tic;
for ith_test = 1:Niterations
    result = fcn_AStar_findVisiblePoints([0 0], [2 1; 6 1; 5 5], polytopes, FigNum=-1);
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
        result = fcn_AStar_findVisiblePoints([0 0], [2 1; 6 1; 5 5], polytopes, FigNum=[]);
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

%% BUG
% (none yet)

%% Fail conditions
if 1==0

    %% Fails because the point to look at has only one number
    fcn_AStar_findVisiblePoints([0 0], 5, []);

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
