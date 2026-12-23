%% script_demo_AStar_specialCases
% What the planner returns in three special cases: nothing in the way, a
% start with no way out, and a finish inside an obstacle.
%
% How to run: first run script_demo_AStar from the repo root (it puts this
% repo's folders on the path), then either choose this demo from its menu,
% or type:
%       script_demo_AStar_specialCases
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 4; script_demo_AStar_specialCases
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
secondsPerStep = 2; % how long each step shows while playing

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
goalText = sprintf('%s: what the planner returns in special cases', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% Case 1: the straight line is clear
clearMap = fcn_AStar_definePolytopes({[4 6; 9 7; 8 10; 5 10], [11 0; 15 1; 14 4]});
sceneClear = fcn_INTERNAL_planScene(clearMap, [0 5], [20 5]);

% Case 2: four walls around the start, with no gap, and a box inside
wallsMap = fcn_AStar_definePolytopes({[1 1; 9 1; 9 2; 1 2], [1 8; 9 8; 9 9; 1 9], [1 1; 2 1; 2 9; 1 9], [8 1; 9 1; 9 9; 8 9], [4 6; 6 6; 6 7; 4 7]});
sceneWalled = fcn_INTERNAL_planScene(wallsMap, [5 5], [18 5]);

% Case 3: the finish is inside an obstacle
insideMap = fcn_AStar_definePolytopes({[4 3; 8 3; 8 7; 4 7], [13 2; 19 2; 19 8; 13 8]});
sceneInside = fcn_INTERNAL_planScene(insideMap, [0 5], [16 5]);

%% The panels: one per step of the story
% Each case has its own map. Its first panel shows the map, its second
% shows what the planner returned.
drawCase = @(sceneData, showResult) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, showResult);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): know what comes back when there is nothing to plan around, or no route at all'}, ...
	1, secondsPerStep, drawCase(sceneClear,false)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 2: nothing in the way: cost = %.0f, and the route has just the start and the finish (%.0f rows)', sceneClear.Cost, size(sceneClear.Route,1))}, ...
	1, secondsPerStep, drawCase(sceneClear,true)); ...
	fcn_INTERNAL_makePanel({'Panel 3 (setup): now the start is in a room: four walls that overlap at the corners, with a box inside'}, ...
	1, secondsPerStep, drawCase(sceneWalled,false)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 4: no way out: cost = %.0f, and the route is empty (%.0f rows). It is not an error', sceneWalled.Cost, size(sceneWalled.Route,1)); ...
	sprintf('The search stopped after it explored the only %.0f points it could reach', sceneWalled.NumExplored)}, ...
	1, secondsPerStep, drawCase(sceneWalled,true)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 5: a finish inside an obstacle cannot be reached either: cost = %.0f, after exploring %.0f points', sceneInside.Cost, sceneInside.NumExplored)}, ...
	1, secondsPerStep, drawCase(sceneInside,true)); ...
	fcn_INTERNAL_makePanel({'Panel 6 (summary): "no route" comes back as cost = Inf and an empty route.'; ...
	'Notice: check isinf(cost) before using the route. "No route" takes longest to find, since every reachable point is tried.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawCase(sceneInside,true))];

%% Play the panels
fcn_AStar_demoPanels(panels, Goal=goalText, FigureTag='script_demo_AStar_specialCases', StartPanel=startPanel);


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

%% fcn_INTERNAL_planScene
function sceneData = fcn_INTERNAL_planScene(polytopes, startXY, finishXY)
% Plans one map, and keeps what the drawing function needs
[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, startXY, finishXY);
[cost, route, searchHistory] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints);
pointTable = [allPoints; startPoint; finishPoint];
sceneData.Polytopes = polytopes;
sceneData.StartPoint = startPoint;
sceneData.FinishPoint = finishPoint;
sceneData.Cost = cost;
sceneData.Route = route;
sceneData.NumExplored = numel(searchHistory);
sceneData.ExploredXY = pointTable([searchHistory.CurrentID],1:2);
end % Ends fcn_INTERNAL_planScene

%% fcn_INTERNAL_drawScene
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, showResult)
% Draws one case's map into cleared axes and, if asked, what the planner
% returned: the route, or the points it tried before it gave up.
stepLines = {};
fcn_INTERNAL_drawMap(demoAxes, sceneData.Polytopes, sceneData.StartPoint, sceneData.FinishPoint, [-1 21 -1 12]);
if showResult
	if isempty(sceneData.Route)
		plot(demoAxes, sceneData.ExploredXY(:,1), sceneData.ExploredXY(:,2), 'o', 'MarkerSize', 13, 'MarkerEdgeColor', [1 0.6 0], 'LineWidth', 2.5, ...
			'DisplayName', 'Explored, no way on');
	else
		plot(demoAxes, sceneData.Route(:,1), sceneData.Route(:,2), 'b.-', 'LineWidth', 3, 'MarkerSize', 22, 'DisplayName', 'Shortest route');
	end
end
legend(demoAxes); % fcn_AStar_demoPanels places it under the plot, centered
end % Ends fcn_INTERNAL_drawScene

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
