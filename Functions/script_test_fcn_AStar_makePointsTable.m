% script_test_fcn_AStar_makePointsTable.m
% tests fcn_AStar_makePointsTable.m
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

%% DEMO case: Number the points of a map with two obstacles
figNum = 10001;
titleString = sprintf('DEMO case: Number the points of a map with two obstacles');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% The obstacles: a rectangle and a triangle
polytopes = fcn_AStar_definePolytopes({[0 0; 4 0; 4 2; 0 2], [6 0; 9 0; 6 4]});

% The call, exactly as you would type it:
%   polytopes - the obstacles, defined above
%   [-2 1]    - the start point, x and y
%   [11 1]    - the finish point, x and y
%   FigNum    - the figure to plot into (omit it for no plot)
[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [-2 1], [11 1], FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
% Check variable types
assert(isnumeric(allPoints));
assert(isnumeric(startPoint));
assert(isnumeric(finishPoint));

% Check variable sizes
assert(isequal(size(allPoints),[7 5]));
assert(isequal(size(startPoint),[1 5]));
assert(isequal(size(finishPoint),[1 5]));

% Check variable values
assert(isequal(allPoints(:,1:2),[0 0; 4 0; 4 2; 0 2; 6 0; 9 0; 6 4]));
assert(isequal(allPoints(:,3),(1:7)'));
assert(isequal(allPoints(:,4),[1 1 1 1 2 2 2]'));
assert(isequal(allPoints(:,5),[1 0 0 1 1 0 1]'));
assert(isequal(startPoint,[-2 1 8 -1 0]));
assert(isequal(finishPoint,[11 1 9 -1 0]));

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

%% TEST case: A map with no obstacles
figNum = 20001;
titleString = sprintf('TEST case: A map with no obstacles');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable([], [0 0], [1 1], FigNum=[]);
assert(isequal(size(allPoints),[0 5]));
assert(isequal(startPoint,[0 0 1 -1 0]));
assert(isequal(finishPoint,[1 1 2 -1 0]));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: Wrong inputs are errors, each with its own ID
figNum = 20002;
titleString = sprintf('TEST case: Wrong inputs are errors, each with its own ID');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

polytopes = fcn_AStar_definePolytopes({[0 0; 1 0; 0 1]});
badCases = {
    {'abc', [0 0], [1 1]},              'AStar:makePointsTable:badPolytopes'; % not a structure
    {struct('x',1), [0 0], [1 1]},      'AStar:makePointsTable:badPolytopes'; % wrong fields
    {polytopes, [0 0 0], [1 1]},        'AStar:makePointsTable:badPoint';     % three numbers
    {polytopes, [0 0], [1; 1]},         'AStar:makePointsTable:badPoint';     % a column
    {polytopes, [0 NaN], [1 1]},        'AStar:makePointsTable:badPoint'};    % a NaN
for ith_case = 1:size(badCases,1)
    flag_errored = false;
    try
        fcn_AStar_makePointsTable(badCases{ith_case,1}{:});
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

polytopes = fcn_AStar_definePolytopes({[0 0; 4 0; 4 2; 0 2], [6 0; 9 0; 6 4]});
result = fcn_AStar_makePointsTable(polytopes, [-2 1], [11 1], FigNum=[]);
assert(~isempty(result));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

polytopes = fcn_AStar_definePolytopes({[0 0; 4 0; 4 2; 0 2], [6 0; 9 0; 6 4]});
result = fcn_AStar_makePointsTable(polytopes, [-2 1], [11 1], FigNum=-1);

% The same answer as in normal mode
resultNormal = fcn_AStar_makePointsTable(polytopes, [-2 1], [11 1], FigNum=[]);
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
polytopes = fcn_AStar_definePolytopes({[0 0; 4 0; 4 2; 0 2], [6 0; 9 0; 6 4]});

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
    result = fcn_AStar_makePointsTable(polytopes, [-2 1], [11 1], FigNum=[]);
end
slow_method = toc;

% Fast mode, FigNum=-1
waitbar(1/3, progressBar, 'Timing fast mode...');
tic;
for ith_test = 1:Niterations
    result = fcn_AStar_makePointsTable(polytopes, [-2 1], [11 1], FigNum=-1);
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
        result = fcn_AStar_makePointsTable(polytopes, [-2 1], [11 1], FigNum=[]);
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

    %% Fails because the start has three numbers
    fcn_AStar_makePointsTable([], [0 0 0], [1 1]);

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
