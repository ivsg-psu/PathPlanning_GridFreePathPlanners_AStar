function [cost, route, searchHistory] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints, options)
% fcn_AStar_planPathAroundPolytopes
% Finds the shortest route from a start point to a finish point around
% polygon obstacles ("polytopes"), with the A* algorithm. It is grid-free:
% the route goes in straight lines from obstacle corner to obstacle corner.
%
% FORMAT:
%
%       [cost, route, searchHistory] = fcn_AStar_planPathAroundPolytopes(...
%           startPoint, finishPoint, polytopes, allPoints, ...
%           (HeuristicWeight=heuristicWeight), (FigNum=figNum))
%
%      Optional inputs are given as Name=Value pairs after the required
%      inputs, in any order. Any option not given takes its default.
%
% INPUTS:
%
%      startPoint, finishPoint: the two ends of the route, each a 1 x 5 row
%      in the form of allPoints. The start's point ID is P+1 and the
%      finish's is P+2, where P is the number of rows of allPoints.
%
%      polytopes: a structure array of obstacles, as made by
%      fcn_AStar_definePolytopes. Only the fields xv and yv are used. Use []
%      for a map with no obstacles.
%
%      allPoints: a P x 5 matrix, one row per obstacle corner, with columns
%          1. x-coordinate
%          2. y-coordinate
%          3. point ID, which must be the row's number, 1 to P
%          4. obstacle ID: which obstacle the corner is on
%          5. 1 if the corner is the first or last one listed for its
%             obstacle, 0 otherwise (not used by the planner)
%
%      fcn_AStar_makePointsTable makes startPoint, finishPoint and allPoints
%      in this form. Any length unit works, if every input uses the same
%      one.
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      HeuristicWeight: how much the straight-line distance to the finish
%      counts when choosing which point to explore next, from 0 to 1.
%      Default is 1, which is A*. 0 ignores it, which is Dijkstra's method:
%      it finds a route just as short, but explores more points. Above 1 is
%      not allowed, because the route might then not be the shortest.
%
%      FigNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%
%      cost: the length of the shortest route. Inf if there is no route.
%
%      route: an M x 5 matrix of the points along the route, in order, from
%      startPoint to finishPoint, in the form of allPoints. [] if there is
%      no route.
%
%      searchHistory: a structure array with one entry per step of the
%      search, in order, for showing how the search went. Fields:
%          CurrentID: the ID of the point explored in this step
%          OpenIDs: the points found but not yet explored, as this step
%              begins (the current point is one of them)
%          ClosedIDs: the points already explored, as this step begins
%          CostSoFar: (P+2) x 1 vector, the shortest distance found so far
%              from the start to each point (Inf if not found yet)
%          ParentIDs: (P+2) x 1 vector, the point before each point on that
%              shortest way (0 for the start, and for points not found yet)
%
%      If points tie for the lowest estimated total, the one found first is
%      explored first. So when two routes are equally short, one of them is
%      returned, the same one every time.
%
% DEPENDENCIES:
%
%      fcn_AStar_findVisiblePoints (this repo; nothing outside base MATLAB)
%
% EXAMPLES:
%
%       polytopes = fcn_AStar_definePolytopes({[2 -1; 3 -1; 3 2; 2 2]});
%       [allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [0 0], [5 0]);
%       [cost, route] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints, FigNum=1);
%
%       See the script:
%       script_test_fcn_AStar_planPathAroundPolytopes for a full
%       test suite.
%
% This function was written on 2018_06_13 by Seth Tau, as
% fcn_Astar_path_plan, and rewritten on 2026_12_23 by S. Brennan (drafted
% with Claude)
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% As: fcn_Astar_path_plan
%
% 2018_06_13 by Seth Tau
% - wrote the code
%
% As: fcn_AStar_planPathAroundPolytopes
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Renamed, and moved to the IVSG function template. The method, the first
%   % four inputs and the first two outputs are the same
% - Fixed bug where a tie for the lowest cost between the finish and a
%   % corner stopped the planner with an index error (B001). It tested a
%   % list of tied points as if it were one point
% - Runs from this repo alone: fcn_AStar_findVisiblePoints takes the place
%   % of fcn_find_clear_and_blocked_points and
%   % fcn_find_polytopes_near_the_line, and plain MATLAB takes the place of
%   % fcn_euclidean_point_to_point_distance. None was ever in this repo
% - Removed the call to fcn_find_intersections: its result was never used
% - The costs and parents are one column each. They were square tables, of
%   % which only the first column was used
% - Added the HeuristicWeight and FigNum options, the searchHistory output
%   % and the input checks, including the point numbering the code relies on

% TO-DO:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)



% Declare the inputs. This block only names the inputs and sets the
% option defaults. The real input checks are in the gated section below,
% which can be skipped with FigNum=-1 or with the
% MATLABFLAG_ASTAR_FLAG_CHECK_INPUTS environment variable.
arguments
    startPoint
    finishPoint
    polytopes
    allPoints
    options.HeuristicWeight = 1 % 1 for A*, 0 for Dijkstra's method
    options.FigNum = []         % Figure to plot into; [] for no plot, -1 for fast mode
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
        % Check the allPoints input. An empty table is allowed: a map with
        % no obstacles
        if ~isnumeric(allPoints) || ~ismatrix(allPoints) || (~isempty(allPoints) && size(allPoints,2)~=5) || any(~isfinite(allPoints(:)))
            error('AStar:planPathAroundPolytopes:badPoints','allPoints must be a P x 5 matrix of finite numbers.');
        end
        if ~isempty(allPoints) && ~isequal(allPoints(:,3),(1:size(allPoints,1))')
            error('AStar:planPathAroundPolytopes:badPointIDs', ...
                'Column 3 of allPoints, the point ID, must be the row number, 1 to P. fcn_AStar_makePointsTable makes a table in this form.');
        end

        % Check the startPoint and finishPoint inputs
        if ~isnumeric(startPoint) || ~isequal(size(startPoint),[1 5]) || any(~isfinite(startPoint))
            error('AStar:planPathAroundPolytopes:badPoints','startPoint must be a 1 x 5 row of finite numbers.');
        end
        if ~isnumeric(finishPoint) || ~isequal(size(finishPoint),[1 5]) || any(~isfinite(finishPoint))
            error('AStar:planPathAroundPolytopes:badPoints','finishPoint must be a 1 x 5 row of finite numbers.');
        end
        if startPoint(3)~=size(allPoints,1)+1 || finishPoint(3)~=size(allPoints,1)+2
            error('AStar:planPathAroundPolytopes:badPointIDs', ...
                'The point IDs (column 3) of startPoint and finishPoint must be P+1 and P+2, where P is the number of rows of allPoints.');
        end

        % Check the polytopes input
        if ~isempty(polytopes) && (~isstruct(polytopes) || ~all(isfield(polytopes,{'xv','yv'})))
            error('AStar:planPathAroundPolytopes:badPolytopes', ...
                'polytopes must be a structure array with the fields xv and yv (see fcn_AStar_definePolytopes), or [].');
        end

        % Check the HeuristicWeight option
        if ~isnumeric(options.HeuristicWeight) || ~isscalar(options.HeuristicWeight) || ~(options.HeuristicWeight>=0 && options.HeuristicWeight<=1)
            error('AStar:planPathAroundPolytopes:badOption','The HeuristicWeight option must be one number from 0 to 1.');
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

% Every point in one table, so that a point's ID is its row number
numCorners = size(allPoints,1);
pointTable = [allPoints; startPoint; finishPoint];
startID = numCorners+1;
finishID = numCorners+2;

% The heuristic: the straight-line distance from each point to the finish.
% No route can be shorter, so it never overestimates; that is what makes
% the first route to reach the finish the shortest one
heuristicCosts = options.HeuristicWeight*sqrt(sum((pointTable(:,1:2) - finishPoint(1:2)).^2,2));

% What the search knows so far
costSoFar = inf(numCorners+2,1);   % shortest distance found from the start
parentIDs = zeros(numCorners+2,1); % the point before each one, on that way
isClosed = false(numCorners+2,1);  % already explored
openIDs = startID;                 % found, not yet explored, oldest first
costSoFar(startID) = 0;

% What is returned if the finish is never reached
cost = inf;
route = [];

flag_keep_history = nargout>2;
searchHistory = struct('CurrentID',{},'OpenIDs',{},'ClosedIDs',{},'CostSoFar',{},'ParentIDs',{});

while ~isempty(openIDs)

    % Explore the open point with the lowest estimated total: the distance
    % to it, plus the heuristic. On a tie, min returns the first one
    [~, lowIndex] = min(costSoFar(openIDs) + heuristicCosts(openIDs));
    currentID = openIDs(lowIndex);

    if flag_keep_history
        searchHistory(end+1) = struct('CurrentID',currentID,'OpenIDs',openIDs,'ClosedIDs',find(isClosed), ...
            'CostSoFar',costSoFar,'ParentIDs',parentIDs); %#ok<AGROW>
    end

    % Reached the finish: follow the parents back to the start
    if currentID == finishID
        cost = costSoFar(finishID);
        routeIDs = finishID;
        while routeIDs(1) ~= startID
            routeIDs = [parentIDs(routeIDs(1)); routeIDs]; %#ok<AGROW>
        end
        route = pointTable(routeIDs,:);
        break;
    end

    % Move the current point from open to closed
    openIDs(lowIndex) = [];
    isClosed(currentID) = true;

    % Which points can be reached from here in a straight line? If the
    % finish can, nothing else is worth trying from here: the straight line
    % to it is the shortest way
    candidateIDs = [find(~isClosed(1:numCorners)); finishID];
    isVisible = fcn_AStar_findVisiblePoints(pointTable(currentID,:), pointTable(candidateIDs,:), polytopes, FigNum=-1);
    if isVisible(end)
        neighborIDs = finishID;
    else
        neighborIDs = candidateIDs(isVisible);
    end

    % Keep the way through the current point wherever it is shorter than
    % any way found before
    costThroughCurrent = costSoFar(currentID) + ...
        sqrt(sum((pointTable(neighborIDs,1:2) - pointTable(currentID,1:2)).^2,2));
    isShorter = costThroughCurrent < costSoFar(neighborIDs);
    improvedIDs = neighborIDs(isShorter);
    costSoFar(improvedIDs) = costThroughCurrent(isShorter);
    parentIDs(improvedIDs) = currentID;

    % Points found for the first time join the end of the open list
    openIDs = [openIDs; improvedIDs(~ismember(improvedIDs,openIDs))]; %#ok<AGROW>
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
    exploredPoints = pointTable(isClosed,:);
    plot(axesHandle,exploredPoints(:,1),exploredPoints(:,2),'o','Color',[1 0.6 0],'LineWidth',1.5,'DisplayName','Explored points');
    if isempty(route)
        title(axesHandle,'No route from start to finish');
    else
        plot(axesHandle,route(:,1),route(:,2),'b.-','MarkerSize',20,'LineWidth',2,'DisplayName','Shortest route');
        title(axesHandle,sprintf('Shortest route: %.2f',cost));
    end
    plot(axesHandle,startPoint(1),startPoint(2),'go','MarkerFaceColor','g','MarkerSize',9,'DisplayName','Start');
    plot(axesHandle,finishPoint(1),finishPoint(2),'rs','MarkerFaceColor','r','MarkerSize',9,'DisplayName','Finish');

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
