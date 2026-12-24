%% script_demo_AStar_heuristicHelps
% Plan the same route with and without the heuristic (the straight-line
% distance to the finish), and count the points each search explores.
%
% How to run: first run script_demo_AStar from the repo root (it puts this
% repo's folders on the path), then either choose this demo from its menu,
% or type:
%       script_demo_AStar_heuristicHelps
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 4; script_demo_AStar_heuristicHelps
%
% It shows its work as panels in one figure, played by
% fcn_AStar_demoPanels: the text at the top narrates each panel, and the
% buttons along the bottom go back and forward, pause, and change speed. It
% prints nothing to the Command Window. It ends when the reader presses
% Close (or q, or Escape) or closes the figure.
%
% This script was written on 2026_12_23 by S. Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v2.1 (2026-12-22)

% REVISION HISTORY:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of the script

% TO-DO:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


%% Settings for this demo
secondsPerStep = 2;      % how long each still step shows while playing
secondsPerExplore = 0.5; % how long each explored point shows

%% Check that this repo is set up
% Demo scripts use the repo's functions, so the path must be set first.
if ~exist('fcn_AStar_planPathAroundPolytopes','file') || ~exist('fcn_AStar_demoPanels','file')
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
goalText = sprintf('%s: why the heuristic helps', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% The start is in the middle of the map, so a search can go the wrong way
polytopes = fcn_AStar_definePolytopes({ ...
	[3 2; 6 1; 7 5; 4 7], [9 4; 12 3; 13 7; 10 9], [8 0; 11 0; 11 2; 8 1.5], ...
	[14.5 1; 17 2; 16.5 6; 14 4], [5 8.5; 8 8; 8.5 10; 5.5 10.5], [14.5 8; 17.5 7.5; 17 10; 15 10]});
[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [8 5], [20 5]);

% Without the heuristic: Dijkstra's method
[costDijkstra, routeDijkstra, historyDijkstra] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints, HeuristicWeight=0);

% With the heuristic: A*, the default
[costAStar, routeAStar, historyAStar] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints);

numDijkstra = numel(historyDijkstra);
numAStar = numel(historyAStar);

% What the drawing function needs, in one structure per search
sceneDijkstra.Polytopes = polytopes;
sceneDijkstra.PointTable = [allPoints; startPoint; finishPoint];
sceneDijkstra.StartPoint = startPoint;
sceneDijkstra.FinishPoint = finishPoint;
sceneAStar = sceneDijkstra;
sceneDijkstra.ExploredIDs = [historyDijkstra.CurrentID];
sceneDijkstra.Route = routeDijkstra;
sceneDijkstra.Color = [0.6 0.3 0.8];
sceneDijkstra.Name = 'Without the heuristic';
sceneAStar.ExploredIDs = [historyAStar.CurrentID];
sceneAStar.Route = routeAStar;
sceneAStar.Color = [1 0.6 0];
sceneAStar.Name = 'With the heuristic';

%% The panels: one per step of the story
% Each panel draws its whole scene from scratch, so any panel can be shown
% again. Panels 3 and 4 have one step per point explored.
drawSearch = @(sceneData) @(demoAxes, stepIndex) fcn_INTERNAL_drawSearch(demoAxes, sceneData, stepIndex);
drawMapOnly = @(demoAxes, stepIndex) fcn_INTERNAL_drawSearch(demoAxes, sceneDijkstra, 0);
drawBoth = @(demoAxes, stepIndex) fcn_INTERNAL_drawBoth(demoAxes, sceneDijkstra, sceneAStar);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): see what the straight-line distance to the finish does for the search'}, ...
	1, secondsPerStep, drawMapOnly); ...
	fcn_INTERNAL_makePanel({'Panel 2 (setup): the start is in the middle of the map, and the finish is on the right'; ...
	'Two searches: one looks only at the distance so far (Dijkstra''s method), the other adds the straight line to go (A*)'}, ...
	1, secondsPerStep, drawMapOnly); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 3: without the heuristic, the search spreads in every direction: %.0f points explored', numDijkstra)}, ...
	numDijkstra, secondsPerExplore, drawSearch(sceneDijkstra)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 4: with the heuristic, it heads for the finish: %.0f points explored', numAStar)}, ...
	numAStar, secondsPerExplore, drawSearch(sceneAStar)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 5: both searches find a route of %.2f m', costAStar)}, ...
	1, secondsPerStep, drawBoth); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 6 (summary): the same length, %.2f m and %.2f m, with %.0f points explored instead of %.0f.', costDijkstra, costAStar, numAStar, numDijkstra); ...
	'Notice: the straight line is never longer than the real way, so the heuristic saves work without losing the shortest route.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawBoth)];

%% Play the panels
fcn_AStar_demoPanels(panels, Goal=goalText, FigureTag='script_demo_AStar_heuristicHelps', StartPanel=startPanel);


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

%% fcn_INTERNAL_drawSearch
function stepLines = fcn_INTERNAL_drawSearch(demoAxes, sceneData, numShown)
% Draws the map and the first numShown points one search explored, numbered
% in order, into cleared axes. 0 shows only the map.
stepLines = {};
fcn_INTERNAL_drawMap(demoAxes, sceneData.Polytopes, sceneData.StartPoint, sceneData.FinishPoint, [-1 21 -1 12]);
if numShown > 0
	exploredXY = sceneData.PointTable(sceneData.ExploredIDs(1:numShown),1:2);
	plot(demoAxes, exploredXY(:,1), exploredXY(:,2), 'o', 'MarkerSize', 13, 'MarkerFaceColor', sceneData.Color, 'MarkerEdgeColor', 'k', ...
		'DisplayName', [sceneData.Name ': explored, in this order']);
	text(demoAxes, exploredXY(:,1), exploredXY(:,2), compose('%.0f',(1:numShown)'), 'HorizontalAlignment', 'center', 'FontSize', 8, 'FontWeight', 'bold');
	stepLines = {sprintf('%s: %.0f of %.0f points explored', sceneData.Name, numShown, numel(sceneData.ExploredIDs))};
end
legend(demoAxes); % fcn_AStar_demoPanels places it under the plot, centered
end % Ends fcn_INTERNAL_drawSearch

%% fcn_INTERNAL_drawBoth
function stepLines = fcn_INTERNAL_drawBoth(demoAxes, sceneDijkstra, sceneAStar)
% Draws the points both searches explored, and the route, into cleared axes
stepLines = {};
fcn_INTERNAL_drawMap(demoAxes, sceneAStar.Polytopes, sceneAStar.StartPoint, sceneAStar.FinishPoint, [-1 21 -1 12]);
plot(demoAxes, sceneAStar.Route(:,1), sceneAStar.Route(:,2), 'b.-', 'LineWidth', 3, 'MarkerSize', 22, 'DisplayName', 'Shortest route');
for sceneCell = {sceneDijkstra, sceneAStar}
	sceneData = sceneCell{1};
	if strcmp(sceneData.Name, sceneAStar.Name)
		markerSize = 9;
	else
		markerSize = 16; % the larger ring stays visible around the smaller one
	end
	exploredXY = sceneData.PointTable(sceneData.ExploredIDs,1:2);
	plot(demoAxes, exploredXY(:,1), exploredXY(:,2), 'o', 'MarkerSize', markerSize, 'MarkerEdgeColor', sceneData.Color, 'LineWidth', 2.5, ...
		'DisplayName', sprintf('%s: %.0f explored', sceneData.Name, size(exploredXY,1)));
end
legend(demoAxes); % fcn_AStar_demoPanels places it under the plot, centered
end % Ends fcn_INTERNAL_drawBoth

%% fcn_INTERNAL_drawMap
function fcn_INTERNAL_drawMap(demoAxes, polytopes, startPoint, finishPoint, mapLimits)
% The obstacles, the start and the finish, in axes of a fixed size
grid(demoAxes,'on');
axis(demoAxes,'equal');
xlim(demoAxes,mapLimits(1:2));
ylim(demoAxes,mapLimits(3:4));
xlabel(demoAxes,'x (m)');
ylabel(demoAxes,'y (m)');
for ith_polytope = 1:numel(polytopes)
	obstacleHandle = patch(demoAxes, polytopes(ith_polytope).xv, polytopes(ith_polytope).yv, [0.75 0.75 0.75], ...
		'EdgeColor', [0.3 0.3 0.3], 'LineWidth', 1.5, 'DisplayName', 'Obstacles');
	if ith_polytope > 1
		set(obstacleHandle, 'HandleVisibility', 'off'); % one legend entry for all
	end
end
plot(demoAxes, startPoint(1), startPoint(2), 'o', 'MarkerSize', 15, 'MarkerFaceColor', [0 0.7 0], 'MarkerEdgeColor', 'k', 'DisplayName', 'Start');
plot(demoAxes, finishPoint(1), finishPoint(2), 's', 'MarkerSize', 16, 'MarkerFaceColor', [0.85 0 0], 'MarkerEdgeColor', 'k', 'DisplayName', 'Finish');
end % Ends fcn_INTERNAL_drawMap
