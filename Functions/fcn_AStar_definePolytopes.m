function polytopes = fcn_AStar_definePolytopes(verticesByObstacle, options)
% fcn_AStar_definePolytopes
% Makes the obstacle structure ("polytopes") that this repo's functions
% use, from a list of the corners of each obstacle.
%
% FORMAT:
%
%       polytopes = fcn_AStar_definePolytopes(verticesByObstacle, (FigNum=figNum))
%
%      Optional inputs are given as Name=Value pairs after the required
%      inputs, in any order. Any option not given takes its default.
%
% INPUTS:
%
%      verticesByObstacle: a cell array with one cell per obstacle. Each
%      cell holds an M x 2 matrix of the obstacle's corners, one [x y] row
%      per corner, in order around it (either way around), with M of at
%      least 3. The first corner may be repeated at the end, or not. The
%      sides may touch each other but not cross (no bow ties). Any length
%      unit works, if every input uses the same one.
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      FigNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%
%      polytopes: a 1 x P structure array, one per obstacle, with fields:
%          vertices: (M+1) x 2 matrix of corners, the first one repeated at
%              the end
%          xv: 1 x M vector of the corners' x-coordinates
%          yv: 1 x M vector of the corners' y-coordinates
%          distances: 1 x M vector of the length of each side, from corner
%              i to corner i+1
%          mean: 1 x 2 vector, the centroid of the obstacle's area
%          area: the obstacle's area
%          max_radius: the distance from the mean to the furthest corner
%
% DEPENDENCIES:
%
%      (none outside base MATLAB)
%
% EXAMPLES:
%
%       See the script:
%       script_test_fcn_AStar_definePolytopes for a full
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
% - wrote the code. The fields are the ones the 2018 planner's header
%   % lists, and max_radius, which that header left out (VGraph and
%   % BoundedAStar use the same seven)
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Fixed B002: an obstacle whose own sides cross (a bow tie) is now an
%   % error. It was accepted with a wrong area and mean, and a route could
%   % not turn where the sides cross, since that is not a corner

% TO-DO:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)



% Declare the inputs. This block only names the inputs and sets the
% option defaults. The real input checks are in the gated section below,
% which can be skipped with FigNum=-1 or with the
% MATLABFLAG_ASTAR_FLAG_CHECK_INPUTS environment variable.
arguments
    verticesByObstacle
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
        % Check the verticesByObstacle input: a cell per obstacle, each with
        % at least 3 corners that enclose an area
        if ~iscell(verticesByObstacle) || isempty(verticesByObstacle)
            error('AStar:definePolytopes:badVertices', ...
                'verticesByObstacle must be a cell array with one cell per obstacle.');
        end
        for ith_polytope = 1:numel(verticesByObstacle)
            theseVertices = verticesByObstacle{ith_polytope};
            if ~isnumeric(theseVertices) || ~ismatrix(theseVertices) || size(theseVertices,2)~=2 || any(~isfinite(theseVertices(:)))
                error('AStar:definePolytopes:badVertices', ...
                    'Obstacle %.0f must be an M x 2 matrix of finite numbers, one [x y] row per corner.', ith_polytope);
            end
            if size(unique(theseVertices,'rows'),1)<3
                error('AStar:definePolytopes:badVertices', ...
                    'Obstacle %.0f needs at least 3 different corners.', ith_polytope);
            end
            sidesThatCross = fcn_INTERNAL_findCrossingSides(theseVertices);
            if ~isempty(sidesThatCross)
                error('AStar:definePolytopes:sidesCross', ...
                    ['Obstacle %.0f crosses itself: its sides %.0f and %.0f cross (side i goes from corner i to the next corner). ' ...
                    'List the corners in order around the obstacle, or split it into two obstacles.'], ...
                    ith_polytope, sidesThatCross(1), sidesThatCross(2));
            end
            if polyarea(theseVertices(:,1),theseVertices(:,2)) <= 0
                error('AStar:definePolytopes:badVertices', ...
                    'Obstacle %.0f has no area: its corners are on one line.', ith_polytope);
            end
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

numPolytopes = numel(verticesByObstacle);
polytopes = struct('vertices',cell(1,numPolytopes),'xv',[],'yv',[],'distances',[],'mean',[],'area',[],'max_radius',[]);

for ith_polytope = 1:numPolytopes
    corners = verticesByObstacle{ith_polytope};

    % Leave out a repeated first corner, then add it back in "vertices", so
    % both ways of listing the corners give the same result
    if isequal(corners(1,:),corners(end,:))
        corners = corners(1:end-1,:);
    end
    closedCorners = [corners; corners(1,:)];

    polytopes(ith_polytope).vertices = closedCorners;
    polytopes(ith_polytope).xv = corners(:,1)';
    polytopes(ith_polytope).yv = corners(:,2)';
    polytopes(ith_polytope).distances = sqrt(sum(diff(closedCorners,1,1).^2,2))';

    [centroidXY, area] = fcn_INTERNAL_calculateCentroid(closedCorners);
    polytopes(ith_polytope).mean = centroidXY;
    polytopes(ith_polytope).area = area;
    polytopes(ith_polytope).max_radius = max(sqrt(sum((corners - centroidXY).^2,2)));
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

    for ith_polytope = 1:numPolytopes
        patch(axesHandle, polytopes(ith_polytope).xv, polytopes(ith_polytope).yv, [0.75 0.75 0.75], ...
            'EdgeColor','k','LineWidth',1.5);
        text(axesHandle, polytopes(ith_polytope).mean(1), polytopes(ith_polytope).mean(2), ...
            sprintf('%.0f',ith_polytope),'HorizontalAlignment','center');
    end

    title(axesHandle,sprintf('Obstacles: %.0f',numPolytopes));
    xlabel(axesHandle,'X');
    ylabel(axesHandle,'Y');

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

%% fcn_INTERNAL_findCrossingSides
function sidesThatCross = fcn_INTERNAL_findCrossingSides(corners)
% The numbers [i j] of the first two sides that cross each other, or [] if
% none do. Sides that only touch, share a corner, or lie along each other
% do not count.
%
% Side i starts at corner i and ends at the next one. Where two sides meet
% is a fraction along each of them; they cross if both fractions are
% between 0 and 1. The matrices hold every pair: side i in the rows, side j
% in the columns.
sidesThatCross = [];
x = corners(:,1) - corners(1,1); % measured from the first corner, so that
y = corners(:,2) - corners(1,2); % an obstacle far away loses no accuracy
nextX = x([2:end 1]);
nextY = y([2:end 1]);
sideX = nextX - x;
sideY = nextY - y;
gapX = x' - x; % from the start of side i to the start of side j
gapY = y' - y;
denominator = sideX.*sideY' - sideY.*sideX';
alongI = (gapX.*sideY' - gapY.*sideX')./denominator;
alongJ = (gapX.*sideY  - gapY.*sideX )./denominator;

% Fractions this close to 0 or 1 count as touching, and sides this close to
% parallel as never meeting
tolerance = 1e-9;
sideLength = sqrt(sideX.^2 + sideY.^2);
isParallel = abs(denominator) <= tolerance*(sideLength.*sideLength');
isSharingCorner = (x==x' & y==y') | (x==nextX' & y==nextY') | (nextX==x' & nextY==y') | (nextX==nextX' & nextY==nextY');
isCrossing = ~isParallel & ~isSharingCorner & ...
    alongI>tolerance & alongI<1-tolerance & alongJ>tolerance & alongJ<1-tolerance;

[sideI, sideJ] = find(isCrossing,1);
if ~isempty(sideI)
    sidesThatCross = sort([sideI sideJ]);
end
end % Ends fcn_INTERNAL_findCrossingSides

%% fcn_INTERNAL_calculateCentroid
function [centroidXY, area] = fcn_INTERNAL_calculateCentroid(closedCorners)
% The centroid and the area of a polygon, by the "shoelace" formula. The
% sums are taken about the first corner, so a small obstacle far from the
% origin loses no accuracy.
origin = closedCorners(1,:);
x = closedCorners(:,1) - origin(1);
y = closedCorners(:,2) - origin(2);
crossTerms = x(1:end-1).*y(2:end) - x(2:end).*y(1:end-1);
signedArea = sum(crossTerms)/2;
centroidXY = origin + [sum((x(1:end-1)+x(2:end)).*crossTerms), sum((y(1:end-1)+y(2:end)).*crossTerms)]/(6*signedArea);
area = abs(signedArea);
end % Ends fcn_INTERNAL_calculateCentroid
