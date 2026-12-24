%% script_demo_AStar_readyGraph
% Make a graph of one map once, then plan on it twice: to the best of three
% finishes, and again after some of the ground becomes slow to cross.
%
% How to run: first run script_demo_AStar from the repo root (it puts this
% repo's folders on the path), then either choose this demo from its menu,
% or type:
%       script_demo_AStar_readyGraph
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 4; script_demo_AStar_readyGraph
%
% It shows its work as panels in one figure, played by
% fcn_AStar_demoPanels: the text at the top narrates each panel, and the
% buttons along the bottom go back and forward, pause, and change speed. It
% prints nothing to the Command Window. It ends when the reader presses
% Close (or q, or Escape) or closes the figure.
%
% This script was written on 2026_12_24 by S. Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v2.1 (2026-12-22)

% REVISION HISTORY:
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of the script

% TO-DO:
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


%% Settings for this demo
secondsPerStep = 3;      % how long each still step shows while playing
secondsPerExplore = 0.6; % how long each explored point shows
softGround = [8 7.5 13 11.5]; % the slow area: x and y of one corner, then of the opposite one
softGroundFactor = 3;    % a meter there costs this many times as much

%% Check that this repo is set up
% Demo scripts use the repo's functions, so the path must be set first.
if ~exist('fcn_AStar_planPath','file') || ~exist('fcn_AStar_demoPanels','file')
	error('Run script_demo_AStar first, from the repo root: it puts this repo''s folders on the path.');
end

%% The goal, and the panel to start at
% The menu sets demoMenuChoice just before it runs this script, so the
% figure carries the option's number. A reader (or an explanation file)
% may set demoStartPanel to open the demo at that panel.
if exist('demoMenuChoice','var')
	demoLabel = sprintf('Demo %s', demoMenuChoice);
	clear demoMenuChoice
else
	demoLabel = 'Demo';
end
goalText = sprintf('%s: one graph, several finishes', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
polytopes = fcn_AStar_definePolytopes({ ...
	[3 2; 6 1; 7 5; 4 7], [9 4; 12 3; 13 7; 10 9], [8 0; 11 0; 11 2; 8 1.5], ...
	[14.5 1; 17 2; 16.5 6; 14 4], [5 8.5; 8 8; 8.5 10; 5.5 10.5], [14.5 8; 17.5 7.5; 17 10; 15 10]});

% Every point in one list, one [x y] row each: the corners, the start, then
% the three finishes. A point's number is its row
points = [[polytopes.xv]' [polytopes.yv]'; 0 5; 19 0.5; 20 6.5; 12 11.3];
numPoints = size(points,1);
startID = numPoints-3;
finishIDs = numPoints-2:numPoints;
finishNames = {'A','B','C'};

% The graph: which points can be reached from which
visibilityGraph = false(numPoints);
for ith_point = 1:numPoints
	visibilityGraph(ith_point,:) = fcn_AStar_findVisiblePoints(points(ith_point,:), points, polytopes)';
end
numLegs = nnz(triu(visibilityGraph,1));

% The costs, and the route to the best finish
[costGraph, heuristicCosts] = fcn_AStar_generateCostGraph(points, finishIDs);
[costEven, routeEven, historyEven] = fcn_AStar_planPath(visibilityGraph, costGraph, heuristicCosts, startID, finishIDs);

% The same graph with new costs: legs through the soft ground cost more.
% The heuristic stays as it is, since no leg became cheaper
costGraphSoft = fcn_INTERNAL_raiseCosts(costGraph, points, softGround, softGroundFactor);
[costSoft, routeSoft, historySoft] = fcn_AStar_planPath(visibilityGraph, costGraphSoft, heuristicCosts, startID, finishIDs);

% For the narration: what each finish costs by itself
costsEach = zeros(2,3);
for ith_finish = 1:3
	costsEach(1,ith_finish) = fcn_AStar_planPath(visibilityGraph, costGraph, [], startID, finishIDs(ith_finish));
	costsEach(2,ith_finish) = fcn_AStar_planPath(visibilityGraph, costGraphSoft, [], startID, finishIDs(ith_finish));
end
nameEven = finishNames{finishIDs==routeEven(end)};
nameSoft = finishNames{finishIDs==routeSoft(end)};

% What the drawing function needs, in one structure
sceneData.Polytopes = polytopes;
sceneData.Points = points;
sceneData.StartID = startID;
sceneData.FinishIDs = finishIDs;
sceneData.FinishNames = finishNames;
sceneData.VisibilityGraph = visibilityGraph;
sceneData.SoftGround = softGround;

%% The panels: one per step of the story
% Each panel draws its whole scene from scratch, so any panel can be shown
% again. Panels 3 and 5 have one step per point explored.
drawMapOnly = @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, false, false, [], [], '');
drawGraph   = @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, true, false, [], [], '');
drawEven    = @(demoAxes, stepIndex) fcn_INTERNAL_drawSearch(demoAxes, sceneData, false, historyEven, routeEven, stepIndex);
drawSoft    = @(demoAxes, stepIndex) fcn_INTERNAL_drawSearch(demoAxes, sceneData, true, historySoft, routeSoft, stepIndex);
drawBoth    = @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, false, true, routeSoft, routeEven, ...
	sprintf('Before the ground was soft: to %s', nameEven));
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): reach the finish that costs least, A, B or C, and plan again when the costs change'}, ...
	1, secondsPerStep, drawMapOnly); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): the graph is made once: the %.0f straight lines between %.0f points that no obstacle blocks', numLegs, numPoints); ...
	'Each line is a leg a route can take, and its cost is its length'}, ...
	1, secondsPerStep, drawGraph); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 3: one search for all three finishes: %s is the best, for %.2f m (A costs %.2f and B %.2f)', nameEven, costEven, costsEach(1,1), costsEach(1,2))}, ...
	numel(historyEven), secondsPerExplore, drawEven); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 4: now the ground around C is soft: a meter there costs %.0f times as much', softGroundFactor); ...
	'The obstacles have not moved, so the graph is the same. Only the costs of some legs change'}, ...
	1, secondsPerStep, @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, true, true, [], [], '')); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 5: the search again, on the same graph: now %s is the best, for %.2f (C would cost %.2f)', nameSoft, costSoft, costsEach(2,3))}, ...
	numel(historySoft), secondsPerExplore, drawSoft); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 6 (summary): one graph, two searches: first to %s for %.2f, then to %s for %.2f.', nameEven, costEven, nameSoft, costSoft); ...
	'Notice: the finish nearest in a straight line is not always the cheapest to reach.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawBoth)];

%% Play the panels
fcn_AStar_demoPanels(panels, Goal=goalText, FigureTag='script_demo_AStar_readyGraph', StartPanel=startPanel);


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

%% fcn_INTERNAL_makePanel
function panel = fcn_INTERNAL_makePanel(lines, numSteps, secondsPerStep, drawFunction)
% One panel, with the fields fcn_AStar_demoPanels reads
panel.Lines = lines;
panel.Nsteps = numSteps;
panel.Seconds = secondsPerStep;
panel.DrawFcn = drawFunction;
end % Ends fcn_INTERNAL_makePanel

%% fcn_INTERNAL_raiseCosts
function costGraph = fcn_INTERNAL_raiseCosts(costGraph, points, softGround, softGroundFactor)
% Raises the cost of each leg by the part of it that is on soft ground,
% measured at 401 places spread evenly along the leg
fractions = linspace(0,1,401)';
for fromID = 1:size(points,1)
	for toID = 1:size(points,1)
		places = points(fromID,:) + fractions.*(points(toID,:) - points(fromID,:));
		isSoft = places(:,1)>softGround(1) & places(:,1)<softGround(3) & places(:,2)>softGround(2) & places(:,2)<softGround(4);
		costGraph(fromID,toID) = costGraph(fromID,toID)*(1 + (softGroundFactor-1)*mean(isSoft));
	end
end
end % Ends fcn_INTERNAL_raiseCosts

%% fcn_INTERNAL_drawSearch
function stepLines = fcn_INTERNAL_drawSearch(demoAxes, sceneData, flagSoft, searchHistory, routeIDs, stepIndex)
% Draws the points explored up to this step, numbered in order, and at the
% last step the route, into cleared axes
shownRoute = [];
if stepIndex == numel(searchHistory)
	shownRoute = routeIDs;
end
fcn_INTERNAL_drawScene(demoAxes, sceneData, false, flagSoft, shownRoute, [], '');
exploredXY = sceneData.Points([searchHistory(1:stepIndex).CurrentID],:);
plot(demoAxes, exploredXY(:,1), exploredXY(:,2), 'o', 'MarkerSize', 13, 'MarkerFaceColor', [1 0.6 0], 'MarkerEdgeColor', 'k', ...
	'DisplayName', 'Explored, in this order');
text(demoAxes, exploredXY(:,1), exploredXY(:,2), compose('%.0f',(1:stepIndex)'), 'HorizontalAlignment', 'center', 'FontSize', 8, 'FontWeight', 'bold');
stepLines = {sprintf('%.0f of %.0f points explored', stepIndex, numel(searchHistory))};
legend(demoAxes); % fcn_AStar_demoPanels places it under the plot, centered
end % Ends fcn_INTERNAL_drawSearch

%% fcn_INTERNAL_drawScene
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, flagGraph, flagSoft, routeIDs, otherRouteIDs, otherName)
% Draws the map into cleared axes and, if asked for, the soft ground, the
% graph, a route, and a second route to compare it with
stepLines = {};
grid(demoAxes,'on');
axis(demoAxes,'equal');
xlim(demoAxes,[-1 21.5]);
ylim(demoAxes,[-1 12.5]);
xlabel(demoAxes,'x (m)');
ylabel(demoAxes,'y (m)');
if flagSoft
	corner = sceneData.SoftGround;
	patch(demoAxes, corner([1 3 3 1]), corner([2 2 4 4]), [0.85 0.7 0.45], 'EdgeColor', 'none', 'FaceAlpha', 0.6, 'DisplayName', 'Soft ground');
end
if flagGraph
	% All the legs are one plotted object: both ends of each, then a NaN to
	% lift the pen
	[fromIDs, toIDs] = find(triu(sceneData.VisibilityGraph,1));
	points = sceneData.Points;
	legsX = [points(fromIDs,1) points(toIDs,1) nan(numel(fromIDs),1)]';
	legsY = [points(fromIDs,2) points(toIDs,2) nan(numel(fromIDs),1)]';
	plot(demoAxes, legsX(:), legsY(:), '-', 'Color', [0.2 0.6 0.8], 'LineWidth', 0.75, 'DisplayName', 'Graph: legs a route can take');
end
for ith_polytope = 1:numel(sceneData.Polytopes)
	obstacleHandle = patch(demoAxes, sceneData.Polytopes(ith_polytope).xv, sceneData.Polytopes(ith_polytope).yv, [0.75 0.75 0.75], ...
		'EdgeColor', [0.3 0.3 0.3], 'LineWidth', 1.5, 'DisplayName', 'Obstacles');
	if ith_polytope > 1
		set(obstacleHandle, 'HandleVisibility', 'off'); % one legend entry for all
	end
end
if ~isempty(otherRouteIDs)
	plot(demoAxes, sceneData.Points(otherRouteIDs,1), sceneData.Points(otherRouteIDs,2), '-', 'Color', [0.7 0.45 0.9], 'LineWidth', 1.5, 'DisplayName', otherName);
end
if ~isempty(routeIDs)
	plot(demoAxes, sceneData.Points(routeIDs,1), sceneData.Points(routeIDs,2), 'b.-', 'LineWidth', 3, 'MarkerSize', 22, 'DisplayName', 'Cheapest route');
end
startXY = sceneData.Points(sceneData.StartID,:);
finishXY = sceneData.Points(sceneData.FinishIDs,:);
plot(demoAxes, startXY(1), startXY(2), 'o', 'MarkerSize', 15, 'MarkerFaceColor', [0 0.7 0], 'MarkerEdgeColor', 'k', 'DisplayName', 'Start');
plot(demoAxes, finishXY(:,1), finishXY(:,2), 's', 'MarkerSize', 16, 'MarkerFaceColor', [0.85 0 0], 'MarkerEdgeColor', 'k', 'DisplayName', 'Finishes');
text(demoAxes, finishXY(:,1)+0.7, finishXY(:,2), sceneData.FinishNames, 'FontSize', 12, 'FontWeight', 'bold');
legend(demoAxes); % fcn_AStar_demoPanels places it under the plot, centered
end % Ends fcn_INTERNAL_drawScene
