function [allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, startXY, finishXY, options)
% fcn_AStar_makePointsTable
% Numbers every obstacle corner, then the start and the finish, and returns
% them in the form the planner needs. The planner finds a point by its
% number, so the numbers must follow the order of the rows; this function
% makes sure they do.
%
% FORMAT:
%
%       [allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(...
%           polytopes, startXY, finishXY, (FigNum=figNum))
%
%      Optional inputs are given as Name=Value pairs after the required
%      inputs, in any order. Any option not given takes its default.
%
% INPUTS:
%
%      polytopes: a structure array of obstacles, as made by
%      fcn_AStar_definePolytopes. Only the fields xv and yv are used. Use []
%      for a map with no obstacles.
%
%      startXY: the start point, as [x y]
%
%      finishXY: the finish point, as [x y]
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      FigNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%
%      allPoints: a P x 5 matrix, one row per obstacle corner, with columns
%          1. x-coordinate
%          2. y-coordinate
%          3. point ID: the row's number, 1 to P
%          4. obstacle ID: which obstacle the corner is on
%          5. 1 if the corner is the first or last one listed for its
%             obstacle, 0 otherwise
%
%      startPoint: a 1 x 5 row in the same form, with point ID P+1 and
%      obstacle ID -1 (it is on no obstacle)
%
%      finishPoint: a 1 x 5 row in the same form, with point ID P+2 and
%      obstacle ID -1
%
% DEPENDENCIES:
%
%      (none outside base MATLAB)
%
% EXAMPLES:
%
%       See the script:
%       script_test_fcn_AStar_makePointsTable for a full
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
% - wrote the code, for the point numbering the 2018 planner needed but its
%   % header did not state

% TO-DO:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)



% Declare the inputs. This block only names the inputs and sets the
% option defaults. The real input checks are in the gated section below,
% which can be skipped with FigNum=-1 or with the
% MATLABFLAG_ASTAR_FLAG_CHECK_INPUTS environment variable.
arguments
    polytopes
    startXY
    finishXY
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
        % Check the polytopes input
        if ~isempty(polytopes) && (~isstruct(polytopes) || ~all(isfield(polytopes,{'xv','yv'})))
            error('AStar:makePointsTable:badPolytopes', ...
                'polytopes must be a structure array with the fields xv and yv (see fcn_AStar_definePolytopes), or [].');
        end

        % Check the startXY and finishXY inputs
        if ~isnumeric(startXY) || ~isequal(size(startXY),[1 2]) || any(~isfinite(startXY))
            error('AStar:makePointsTable:badPoint','startXY must be one [x y] row of finite numbers.');
        end
        if ~isnumeric(finishXY) || ~isequal(size(finishXY),[1 2]) || any(~isfinite(finishXY))
            error('AStar:makePointsTable:badPoint','finishXY must be one [x y] row of finite numbers.');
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

% One block of rows per obstacle, then the point IDs down all of them
pointBlocks = cell(numel(polytopes),1);
for ith_polytope = 1:numel(polytopes)
    numCorners = numel(polytopes(ith_polytope).xv);
    isFirstOrLast = zeros(numCorners,1);
    isFirstOrLast([1 numCorners]) = 1;
    pointBlocks{ith_polytope} = [polytopes(ith_polytope).xv(:), polytopes(ith_polytope).yv(:), ...
        zeros(numCorners,1), ith_polytope*ones(numCorners,1), isFirstOrLast];
end
allPoints = [zeros(0,5); vertcat(pointBlocks{:})];
numPoints = size(allPoints,1);
allPoints(:,3) = (1:numPoints)';

% The start and the finish are numbered after the last corner
startPoint  = [startXY,  numPoints+1, -1, 0];
finishPoint = [finishXY, numPoints+2, -1, 0];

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
    plot(axesHandle,allPoints(:,1),allPoints(:,2),'k.','MarkerSize',15,'DisplayName','Corners');
    plot(axesHandle,startPoint(1),startPoint(2),'go','MarkerFaceColor','g','MarkerSize',9,'DisplayName','Start');
    plot(axesHandle,finishPoint(1),finishPoint(2),'rs','MarkerFaceColor','r','MarkerSize',9,'DisplayName','Finish');
    labeledPoints = [allPoints; startPoint; finishPoint];
    text(axesHandle,labeledPoints(:,1),labeledPoints(:,2),compose('  %.0f',labeledPoints(:,3)));

    title(axesHandle,'Point IDs');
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

% (none)
