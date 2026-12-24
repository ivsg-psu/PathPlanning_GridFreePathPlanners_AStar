function [cost, routeIDs, searchHistory] = fcn_AStar_planPath(visibilityGraph, costGraph, heuristicCosts, startID, finishIDs, options)
% fcn_AStar_planPath
% Finds the cheapest route from a start point to one of several finish
% points with the A* algorithm, on a graph made beforehand: which points can
% be reached from which, and what each leg costs. It knows the points only by
% their numbers, so they may have any coordinates, time included.
%
% Use it to plan many routes on one map, when a leg's cost is not its
% length, or when there are several finishes. For one route around obstacles,
% fcn_AStar_planPathAroundPolytopes is simpler and quicker: it needs no
% graph.
%
% FORMAT:
%
%       [cost, routeIDs, searchHistory] = fcn_AStar_planPath(...
%           visibilityGraph, costGraph, heuristicCosts, startID, finishIDs, ...
%           (Points=points), (FigNum=figNum))
%
%      Optional inputs are given as Name=Value pairs after the required
%      inputs, in any order. Any option not given takes its default.
%
% INPUTS:
%
%      visibilityGraph: an N x N matrix, with a 1 (or true) in row i, column
%      j if point j can be reached from point i in one leg, and 0 if not. It
%      need not be the same both ways (time only runs forward, for example).
%
%      costGraph: an N x N matrix; row i, column j is the cost of the leg
%      from point i to point j, 0 or more. Costs of legs that cannot be
%      taken are not read. fcn_AStar_generateCostGraph makes it from the
%      points' coordinates.
%
%      heuristicCosts: a vector of N numbers, 0 or more: for each point, a
%      cost that no route from there to a finish can be below.
%      fcn_AStar_generateCostGraph makes it too. If a number is too high,
%      the route found may not be the cheapest. Use [] for no heuristic,
%      which is Dijkstra's method.
%
%      startID: the number of the start point, from 1 to N
%
%      finishIDs: the numbers of the finish points, one or several. The
%      route goes to the one that costs least to reach.
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Points: the points' coordinates, one row per point, needed only to
%      plot. A matrix of 3 columns is plotted in 3D, any other by its first
%      two columns.
%
%      FigNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%
%      cost: the cost of the cheapest route. Inf if there is no route.
%
%      routeIDs: a 1 x M vector of the numbers of the points along the
%      route, from startID to a finish. [] if there is no route. The route's
%      coordinates are points(routeIDs,:).
%
%      searchHistory: a structure array with one entry per step of the
%      search, in order, for showing how the search went. Fields:
%          CurrentID: the point explored in this step
%          OpenIDs: the points found but not yet explored, as this step
%              begins (the current point is one of them)
%          ClosedIDs: the points already explored, as this step begins
%          CostSoFar: 1 x N vector, the lowest cost found so far from the
%              start to each point (Inf if not found yet)
%          ParentIDs: 1 x N vector, the point before each point on that
%              cheapest way (0 for the start, and for points not found yet)
%
%      If points tie for the lowest estimated total, the one with the lowest
%      number is explored first.
%
% DEPENDENCIES:
%
%      (none outside base MATLAB)
%
% EXAMPLES:
%
%       points = [0 0; 3 4; 3 -1; 6 0];
%       visibilityGraph = [1 1 1 0; 1 1 0 1; 1 0 1 1; 0 1 1 1];
%       [costGraph, heuristicCosts] = fcn_AStar_generateCostGraph(points, 4);
%       [cost, routeIDs] = fcn_AStar_planPath(visibilityGraph, costGraph, heuristicCosts, 1, 4, Points=points, FigNum=1);
%
%       See the script:
%       script_test_fcn_AStar_planPath for a full
%       test suite.
%
% This function was written in spring 2023 by Steve Harnett, as
% fcn_algorithm_Astar and fcn_algorithm_Astar3d, and rewritten on 2026_12_24
% by S. Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% As: fcn_algorithm_Astar and fcn_algorithm_Astar3d, then
% fcn_BoundedAStar_Astar and fcn_BoundedAStar_Astar3d (in BoundedAStar)
%
% 2023, spring and summer by Steve Harnett
% - wrote the code
%
% 2025_07_25 by K. Hayes, kxh1031@psu.edu
% - renamed, and formatted to the library's conventions
%
% As: fcn_AStar_planPath
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Rewritten for this repo. One function takes the place of the 2D and the
%   % 3D planner: points are known by number, so their coordinates do not
%   % matter
% - The search stops only when a finish is the best point waiting. The old
%   % ones stopped as soon as an explored point could reach a finish, so the
%   % route was not always the cheapest, nor the finish the best one. The
%   % "phantom goal" that worked around this is not needed
% - It ends when there is no route; the 2D planner never did
% - The last leg's cost comes from costGraph, not from the heuristic

% TO-DO:
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)



% Declare the inputs. This block only names the inputs and sets the
% option defaults. The real input checks are in the gated section below,
% which can be skipped with FigNum=-1 or with the
% MATLABFLAG_ASTAR_FLAG_CHECK_INPUTS environment variable.
arguments
    visibilityGraph
    costGraph
    heuristicCosts
    startID
    finishIDs
    options.Points = [] % The points' coordinates, for the plot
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
        % Check the visibilityGraph and costGraph inputs
        numToCheck = size(visibilityGraph,1);
        if ~(isnumeric(visibilityGraph) || islogical(visibilityGraph)) || isempty(visibilityGraph) || ...
                ~isequal(size(visibilityGraph),[numToCheck numToCheck]) || any(isnan(visibilityGraph(:)))
            error('AStar:planPath:badGraph','visibilityGraph must be a square matrix of 0s and 1s.');
        end
        if ~isnumeric(costGraph) || ~isequal(size(costGraph),[numToCheck numToCheck])
            error('AStar:planPath:badGraph','costGraph must be a matrix of the same size as visibilityGraph.');
        end
        if ~all(costGraph(visibilityGraph~=0)>=0) % NaN fails this too
            error('AStar:planPath:badCosts','costGraph must hold a cost of 0 or more for every leg that visibilityGraph allows.');
        end

        % Check the heuristicCosts input
        if ~isempty(heuristicCosts) && (~isnumeric(heuristicCosts) || ~isvector(heuristicCosts) || ...
                numel(heuristicCosts)~=numToCheck || ~all(heuristicCosts>=0))
            error('AStar:planPath:badHeuristic','heuristicCosts must be a vector with one number, 0 or more, per point, or [].');
        end

        % Check the startID and finishIDs inputs
        if ~isnumeric(startID) || ~isscalar(startID) || ~ismember(startID,1:numToCheck)
            error('AStar:planPath:badPointIDs','startID must be the number of one point, from 1 to %.0f.',numToCheck);
        end
        if ~isnumeric(finishIDs) || isempty(finishIDs) || ~isvector(finishIDs) || ~all(ismember(finishIDs,1:numToCheck))
            error('AStar:planPath:badPointIDs','finishIDs must be the numbers of one or more points, from 1 to %.0f.',numToCheck);
        end

        % Check the Points option, which only a plot needs
        if ~isempty(options.FigNum) && (~isnumeric(options.Points) || size(options.Points,1)~=numToCheck || size(options.Points,2)<2)
            error('AStar:planPath:badPoints','To plot, give the Points option: one row of coordinates per point.');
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

numPoints = size(visibilityGraph,1);
if isempty(heuristicCosts)
    heuristicCosts = zeros(1,numPoints);
end
heuristicCosts = heuristicCosts(:)'; % a row, whichever way it was given

% What the search knows so far
costSoFar = inf(1,numPoints);   % lowest cost found from the start
parentIDs = zeros(1,numPoints); % the point before each one, on that way
isOpen = false(1,numPoints);    % found, waiting to be explored
isClosed = false(1,numPoints);  % already explored
costSoFar(startID) = 0;
isOpen(startID) = true;

% What is returned if no finish is ever reached
cost = inf;
routeIDs = [];

flag_keep_history = nargout>2;
searchHistory = struct('CurrentID',{},'OpenIDs',{},'ClosedIDs',{},'CostSoFar',{},'ParentIDs',{});

while any(isOpen)

    % Explore the open point with the lowest estimated total: the cost to
    % it, plus the heuristic. On a tie, min returns the first one
    openIDs = find(isOpen);
    [~, lowIndex] = min(costSoFar(openIDs) + heuristicCosts(openIDs));
    currentID = openIDs(lowIndex);

    if flag_keep_history
        searchHistory(end+1) = struct('CurrentID',currentID,'OpenIDs',openIDs,'ClosedIDs',find(isClosed), ...
            'CostSoFar',costSoFar,'ParentIDs',parentIDs); %#ok<AGROW>
    end

    % A finish is the best point waiting, so no other way can be cheaper.
    % (Stopping earlier, when a finish is first found, is not safe: a
    % cheaper way to it, or to another finish, may still be waiting.)
    % Follow the parents back to the start
    if any(currentID==finishIDs)
        cost = costSoFar(currentID);
        routeIDs = currentID;
        while routeIDs(1) ~= startID
            routeIDs = [parentIDs(routeIDs(1)) routeIDs]; %#ok<AGROW>
        end
        break;
    end

    % Move the current point from open to closed
    isOpen(currentID) = false;
    isClosed(currentID) = true;

    % Keep the way through the current point wherever it is cheaper than any
    % way found before. A closed point may be opened again by this: it can
    % happen if the heuristic drops by more than a leg's cost
    neighborIDs = find(visibilityGraph(currentID,:));
    costThroughCurrent = costSoFar(currentID) + costGraph(currentID,neighborIDs);
    isCheaper = costThroughCurrent < costSoFar(neighborIDs);
    improvedIDs = neighborIDs(isCheaper);
    costSoFar(improvedIDs) = costThroughCurrent(isCheaper);
    parentIDs(improvedIDs) = currentID;
    isOpen(improvedIDs) = true;
    isClosed(improvedIDs) = false;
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

    % Three columns are plotted in 3D; otherwise the height is 0 and the
    % view is from above
    XYZ = [options.Points(:,1:2) zeros(numPoints,1)];
    if size(options.Points,2)==3
        XYZ(:,3) = options.Points(:,3);
        view(axesHandle,3);
        zlabel(axesHandle,'Time, or Z');
    else
        axis(axesHandle,'equal');
    end

    % All the legs are one plotted object: both ends of each, then a NaN to
    % lift the pen
    [fromIDs, toIDs] = find(visibilityGraph);
    legsX = [XYZ(fromIDs,1) XYZ(toIDs,1) nan(numel(fromIDs),1)]';
    legsY = [XYZ(fromIDs,2) XYZ(toIDs,2) nan(numel(fromIDs),1)]';
    legsZ = [XYZ(fromIDs,3) XYZ(toIDs,3) nan(numel(fromIDs),1)]';
    plot3(axesHandle,legsX(:),legsY(:),legsZ(:),'-','Color',[0.8 0.8 0.8],'DisplayName','Legs that can be taken');
    plot3(axesHandle,XYZ(isClosed,1),XYZ(isClosed,2),XYZ(isClosed,3),'o','Color',[1 0.6 0],'LineWidth',1.5,'DisplayName','Explored points');
    if isempty(routeIDs)
        title(axesHandle,'No route from start to finish');
    else
        plot3(axesHandle,XYZ(routeIDs,1),XYZ(routeIDs,2),XYZ(routeIDs,3),'b.-','MarkerSize',20,'LineWidth',2,'DisplayName','Cheapest route');
        title(axesHandle,sprintf('Cheapest route: cost %.2f',cost));
    end
    plot3(axesHandle,XYZ(startID,1),XYZ(startID,2),XYZ(startID,3),'go','MarkerFaceColor','g','MarkerSize',9,'DisplayName','Start');
    plot3(axesHandle,XYZ(finishIDs,1),XYZ(finishIDs,2),XYZ(finishIDs,3),'rs','MarkerFaceColor','r','MarkerSize',9,'DisplayName','Finishes');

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
