function [costGraph, heuristicCosts] = fcn_AStar_generateCostGraph(points, finishIDs, options)
% fcn_AStar_generateCostGraph
% Makes the two cost inputs of fcn_AStar_planPath from the points'
% coordinates: what each leg between two points costs, and the least it can
% cost to go on from each point to a finish.
%
% FORMAT:
%
%       [costGraph, heuristicCosts] = fcn_AStar_generateCostGraph(...
%           points, finishIDs, (CostMode=costMode), (FigNum=figNum))
%
%      Optional inputs are given as Name=Value pairs after the required
%      inputs, in any order. Any option not given takes its default.
%
% INPUTS:
%
%      points: an N x K matrix, one point per row. Columns 1 and 2 are x and
%      y. A point's number is its row. A table made by
%      fcn_AStar_makePointsTable may be given as it is (allPoints, then
%      startPoint, then finishPoint). For the modes that use time, the
%      matrix must be N x 3, with the time in column 3. Any unit works, if
%      every point uses the same one.
%
%      finishIDs: the numbers of the finish points, one or several
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      CostMode: what a leg costs. One of
%          "distance": the straight-line distance in x and y (the default)
%          "distanceAndTime": the straight-line distance in all three
%              columns. Column 3 may also be a height
%          "time": the difference in column 3 only
%
%      FigNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%
%      costGraph: an N x N matrix; row i, column j is the cost of the leg
%      from point i to point j. It says nothing about whether the leg is
%      free of obstacles: that is the visibility graph's part.
%
%      heuristicCosts: a 1 x N vector, the cost of a straight leg from each
%      point to the finish that is nearest to it. No route can cost less.
%
%      To make some legs cost more (rough ground, for example), raise their
%      values in costGraph and leave heuristicCosts as it is. If legs are
%      made cheaper, heuristicCosts may become too high; use [] for it then.
%
% DEPENDENCIES:
%
%      (none outside base MATLAB)
%
% EXAMPLES:
%
%       See the script:
%       script_test_fcn_AStar_generateCostGraph for a full
%       test suite.
%
% This function was written in December 2023 by Steve Harnett, as
% fcn_algorithm_generate_cost_graph, and rewritten on 2026_12_24 by
% S. Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% As: fcn_algorithm_generate_cost_graph, then
% fcn_BoundedAStar_generateCostGraph (in BoundedAStar)
%
% 2023, December by Steve Harnett
% - wrote the code
%
% 2025_07_17 by K. Hayes, kxh1031@psu.edu
% - renamed, and formatted to the library's conventions
%
% As: fcn_AStar_generateCostGraph
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Rewritten for this repo, with the same calculation. One matrix of points
%   % and the finishes' row numbers take the place of three tables of points
% - The three modes have new names: "distance" was "xy spatial only",
%   % "distanceAndTime" was "xyz or xyt", "time" was "time or z only"
% - Asking for a plot works. It stopped with an error before

% TO-DO:
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)



% Declare the inputs. This block only names the inputs and sets the
% option defaults. The real input checks are in the gated section below,
% which can be skipped with FigNum=-1 or with the
% MATLABFLAG_ASTAR_FLAG_CHECK_INPUTS environment variable.
arguments
    points
    finishIDs
    options.CostMode = "distance" % What a leg costs
    options.FigNum = []           % Figure to plot into; [] for no plot, -1 for fast mode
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
        % Check the points input
        if ~isnumeric(points) || ~ismatrix(points) || isempty(points) || size(points,2)<2 || any(~isfinite(points(:)))
            error('AStar:generateCostGraph:badPoints','points must be a matrix of finite numbers, one point per row, starting with x and y.');
        end

        % Check the finishIDs input
        if ~isnumeric(finishIDs) || isempty(finishIDs) || ~isvector(finishIDs) || ~all(ismember(finishIDs,1:size(points,1)))
            error('AStar:generateCostGraph:badPointIDs','finishIDs must be row numbers of points, at least one.');
        end

        % Check the CostMode option. Column 3 of a points table is a point
        % number, not a time, so only a matrix of exactly 3 columns will do
        if ~(ischar(options.CostMode) || isstring(options.CostMode)) || ~any(strcmp(options.CostMode,["distance","distanceAndTime","time"]))
            error('AStar:generateCostGraph:badOption','The CostMode option must be "distance", "distanceAndTime" or "time".');
        end
        if ~strcmp(options.CostMode,"distance") && size(points,2)~=3
            error('AStar:generateCostGraph:badPoints','For CostMode "%s", points must have 3 columns: x, y and time.',options.CostMode);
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

% Which columns count
switch options.CostMode
    case "distance"
        costColumns = [1 2];
    case "distanceAndTime"
        costColumns = [1 2 3];
    case "time"
        costColumns = 3;
end

% The distance between every two points: a column minus its own transpose
% holds the difference of every pair
sumOfSquares = zeros(size(points,1));
for ith_column = costColumns
    sumOfSquares = sumOfSquares + (points(:,ith_column) - points(:,ith_column)').^2;
end
costGraph = sqrt(sumOfSquares);

% The nearest finish, from each point
heuristicCosts = min(costGraph(:,finishIDs),[],2)';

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

    % Each point, with the least it can cost from there to a finish
    plot(axesHandle,points(:,1),points(:,2),'k.','MarkerSize',20,'DisplayName','Points, each with its heuristic cost');
    plot(axesHandle,points(finishIDs,1),points(finishIDs,2),'rs','MarkerFaceColor','r','MarkerSize',10,'DisplayName','Finishes');
    text(axesHandle,points(:,1),points(:,2),compose('  %.2f',heuristicCosts(:)),'VerticalAlignment','bottom');

    title(axesHandle,sprintf('Costs between %.0f points (%s)',size(points,1),options.CostMode));
    xlabel(axesHandle,'X');
    ylabel(axesHandle,'Y');
    legend(axesHandle,'Interpreter','none','Location','southoutside');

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

% (none)
