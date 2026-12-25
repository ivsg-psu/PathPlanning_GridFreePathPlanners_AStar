function isVisible = fcn_AStar_findVisiblePoints(fromPoint, toPoints, polytopes, options)
% fcn_AStar_findVisiblePoints
% Finds which points can be reached from one point in a straight line,
% without passing through the inside of any obstacle. The answer comes from
% the VGraph library, fcn_VGraph_clearAndBlockedPoints; this function only
% puts the question to it and plots the answer.
%
% A line may run along an obstacle's side, and may end at a corner. A line
% that goes on past a corner it touches is not visible: a route stops at
% that corner and goes on from there, with the same length. So two obstacles
% that touch still leave a gap of zero width between them: to close it, let
% them overlap, or make them one obstacle.
%
% A line between corners may dip into an obstacle by up to 0.01% of the
% obstacle's size: VGraph counts that as rounding.
%
% FORMAT:
%
%       isVisible = fcn_AStar_findVisiblePoints(fromPoint, toPoints, ...
%           polytopes, (FigNum=figNum))
%
%      Optional inputs are given as Name=Value pairs after the required
%      inputs, in any order. Any option not given takes its default.
%
% INPUTS:
%
%      fromPoint: a 1 x K row, with K of at least 2, whose first two columns
%      are x and y. Other columns are ignored, so a row made by
%      fcn_AStar_makePointsTable can be given as it is.
%
%      toPoints: an N x K matrix of points in the same form, one per row
%
%      polytopes: a structure array of obstacles, as made by
%      fcn_AStar_definePolytopes. Only the fields xv and yv are used. The
%      obstacles may be concave (have corners that point inward). Use [] for
%      a map with no obstacles.
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      FigNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%
%      isVisible: an N x 1 vector, true for each of toPoints that can be
%      reached in a straight line
%
% DEPENDENCIES:
%
%      fcn_VGraph_clearAndBlockedPoints (the VGraph library, release
%      VGraph_v2026_12_24b or later)
%
% EXAMPLES:
%
%       See the script:
%       script_test_fcn_AStar_findVisiblePoints for a full
%       test suite.
%
% This function was written on 2026_12_23 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - wrote the code, in place of fcn_find_clear_and_blocked_points, which
%   % the 2018 planner called but which was never in this repo. One
%   % difference from VGraph's newer version of it,
%   % fcn_VGraph_clearAndBlockedPoints: there, a line that only touches a
%   % corner is blocked; here it is clear. The shortest route's length is
%   % the same either way
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In the plot, blocked lines are thin, pale solid lines, not dotted
% - The VGraph library does the calculation now. What changes: a line that
%   % goes on past a corner it touches is not visible any more, and a line may
%   % dip into an obstacle by up to 0.01% of its size

% TO-DO:
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)



% Declare the inputs. This block only names the inputs and sets the
% option defaults. The real input checks are in the gated section below,
% which can be skipped with FigNum=-1 or with the
% MATLABFLAG_ASTAR_FLAG_CHECK_INPUTS environment variable.
arguments
    fromPoint
    toPoints
    polytopes
    options.FigNum = [] % Figure to plot into; [] for no plot, -1 for fast mode
end

%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if the FigNum option is given
% a value of -1, which is not a valid figure number.
flag_max_speed = 0; % The default. This runs code with all error checking
if isequal(options.FigNum,-1)
    flag_do_debug = 0; % Flag to plot the results for debugging
    flag_check_inputs = 0; % Flag to perform input checking
    flag_max_speed = 1;
else
    % Check to see if we are externally setting debug mode to be "on"
    flag_do_debug = 0; % Flag to plot the results for debugging
    flag_check_inputs = 1; % Flag to perform input checking
    MATLABFLAG_ASTAR_FLAG_CHECK_INPUTS = getenv("MATLABFLAG_ASTAR_FLAG_CHECK_INPUTS");
    MATLABFLAG_ASTAR_FLAG_DO_DEBUG = getenv("MATLABFLAG_ASTAR_FLAG_DO_DEBUG");
    if ~isempty(MATLABFLAG_ASTAR_FLAG_CHECK_INPUTS) && ~isempty(MATLABFLAG_ASTAR_FLAG_DO_DEBUG)
        flag_do_debug = str2double(MATLABFLAG_ASTAR_FLAG_DO_DEBUG);
        flag_check_inputs  = str2double(MATLABFLAG_ASTAR_FLAG_CHECK_INPUTS);
    end
end

% flag_do_debug = 1;

if flag_do_debug % If debugging is on, print on entry/exit to the function
    st = dbstack; %#ok<*UNRCH>
    fprintf(1,'STARTING function: %s, in file: %s\n',st(1).name,st(1).file);
    debug_figNum = 999978; %#ok<NASGU>
else
    debug_figNum = []; %#ok<NASGU>
end

%% check input arguments?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____                   _
%  |_   _|                 | |
%    | |  _ __  _ __  _   _| |_ ___
%    | | | '_ \| '_ \| | | | __/ __|
%   _| |_| | | | |_) | |_| | |_\__ \
%  |_____|_| |_| .__/ \__,_|\__|___/
%              | |
%              |_|
% See: http://patorjk.com/software/taag/#p=display&f=Big&t=Inputs
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if 0==flag_max_speed
    if flag_check_inputs
        % Check the fromPoint and toPoints inputs
        if ~isnumeric(fromPoint) || size(fromPoint,1)~=1 || size(fromPoint,2)<2 || any(~isfinite(fromPoint(1:2)))
            error('AStar:findVisiblePoints:badPoint','fromPoint must be one row that starts with x and y, both finite.');
        end
        if ~isnumeric(toPoints) || ~ismatrix(toPoints) || size(toPoints,2)<2 || any(~isfinite(toPoints(:,1:2)),'all')
            error('AStar:findVisiblePoints:badPoint','toPoints must be a matrix whose rows start with x and y, all finite.');
        end

        % Check the polytopes input
        if ~isempty(polytopes) && (~isstruct(polytopes) || ~all(isfield(polytopes,{'xv','yv'})))
            error('AStar:findVisiblePoints:badPolytopes', ...
                'polytopes must be a structure array with the fields xv and yv (see fcn_AStar_definePolytopes), or [].');
        end
    end
end

% Does user want to show the plots?
flag_do_plots = 0; % Default is to NOT show plots
if (0==flag_max_speed)
    temp = options.FigNum;
    if ~isempty(temp) % Did the user NOT give an empty figure number?
        figNum = temp;
        flag_do_plots = 1;
    end
end

%% Main code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   __  __       _
%  |  \/  |     (_)
%  | \  / | __ _ _ _ __
%  | |\/| |/ _` | | '_ \
%  | |  | | (_| | | | | |
%  |_|  |_|\__,_|_|_| |_|
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

numPoints = size(toPoints,1);
if isempty(polytopes) || 0==numPoints
    isVisible = true(numPoints,1); % nothing can block, or nothing to ask
else
    % VGraph wants each point as a row of 5 numbers. In its concave mode it
    % reads only x and y, so the point and obstacle IDs can be zero here. That
    % mode is right for every obstacle, convex ones too. The sixth output
    % counts what blocks each line
    isConcave = 1;
    idColumns = zeros(numPoints,3);
    try
        [~,~,~,~,~,numBlocking] = fcn_VGraph_clearAndBlockedPoints(polytopes, ...
            [fromPoint(1:2) 0 0 0], [toPoints(:,1:2) idColumns], isConcave, -1);
    catch ME
        % Looking for the library before every call would take longer than
        % the call, so look only after an error
        if isempty(which('fcn_VGraph_clearAndBlockedPoints'))
            error('AStar:findVisiblePoints:noVGraph', ...
                'The VGraph library is not on the MATLAB path. Run script_demo_AStar once: it installs VGraph and puts it on the path.');
        end
        rethrow(ME);
    end
    isVisible = numBlocking==0;
end

%% Plot the results (for debugging)?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____       _
%  |  __ \     | |
%  | |  | | ___| |__  _   _  __ _
%  | |  | |/ _ \ '_ \| | | |/ _` |
%  | |__| |  __/ |_) | |_| | (_| |
%  |_____/ \___|_.__/ \__,_|\__, |
%                            __/ |
%                           |___/
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if flag_do_plots

    % Prep the figure. Every plotting call below is given the figure or
    % axes handle, so nothing can land in another figure
    figHandle = figure(figNum);
    clf(figHandle);
    axesHandle = axes('Parent',figHandle);
    hold(axesHandle,'on');
    grid(axesHandle,'on');
    axis(axesHandle,'equal');

    for ith_polytope = 1:numel(polytopes)
        patch(axesHandle, polytopes(ith_polytope).xv, polytopes(ith_polytope).yv, [0.75 0.75 0.75], ...
            'EdgeColor','k','LineWidth',1.5,'HandleVisibility','off');
    end

    % All the lines of one kind are one plotted object: x and y of both
    % ends, then a NaN to lift the pen
    [clearX, clearY] = fcn_INTERNAL_linesToPlot(fromPoint, toPoints(isVisible,:));
    [blockedX, blockedY] = fcn_INTERNAL_linesToPlot(fromPoint, toPoints(~isVisible,:));
    plot(axesHandle,blockedX,blockedY,'-','Color',[0.95 0.6 0.6],'LineWidth',0.75,'DisplayName','Blocked');
    plot(axesHandle,clearX,clearY,'-','Color',[0 0.6 0],'LineWidth',1.5,'DisplayName','Visible');
    plot(axesHandle,fromPoint(1),fromPoint(2),'bo','MarkerFaceColor','b','MarkerSize',9,'DisplayName','From this point');

    title(axesHandle,sprintf('Visible: %.0f of %.0f points',sum(isVisible),numel(isVisible)));
    xlabel(axesHandle,'X');
    ylabel(axesHandle,'Y');
    legend(axesHandle,'Interpreter','none');

end

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function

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

%% fcn_INTERNAL_linesToPlot
function [linesX, linesY] = fcn_INTERNAL_linesToPlot(fromPoint, toPoints)
% The lines from one point to many, as one x and one y vector for plot
numLines = size(toPoints,1);
linesX = [fromPoint(1)*ones(1,numLines); toPoints(:,1)'; nan(1,numLines)];
linesY = [fromPoint(2)*ones(1,numLines); toPoints(:,2)'; nan(1,numLines)];
linesX = [linesX(:); nan];
linesY = [linesY(:); nan];
end % Ends fcn_INTERNAL_linesToPlot
