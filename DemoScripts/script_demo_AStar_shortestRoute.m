%% script_demo_AStar_shortestRoute
% Find the shortest route from a start to a finish around obstacles, in the
% three calls it takes: define the obstacles, number the points, plan.
%
% How to run: first run script_demo_AStar from the repo root (it puts this
% repo's folders on the path), then either choose this demo from its menu,
% or type:
%       script_demo_AStar_shortestRoute
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 4; script_demo_AStar_shortestRoute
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
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - The blocked straight line is a thin solid line, not dotted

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
goalText = sprintf('%s: find the shortest route around obstacles', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% 1. Define the obstacles, by their corners
polytopes = fcn_AStar_definePolytopes({ ...
	[3 2; 6 1; 7 5; 4 7], [9 4; 12 3; 13 7; 10 9], [8 0; 11 0; 11 2; 8 1.5], ...
	[14.5 1; 17 2; 16.5 6; 14 4], [5 8.5; 8 8; 8.5 10; 5.5 10.5], [14.5 8; 17.5 7.5; 17 10; 15 10]});

% 2. Number every corner, the start and the finish
[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [0 5], [20 5]);

% 3. Plan
[cost, route] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints);

% To compare with: the straight line, which the obstacles block
straightDistance = norm(finishPoint(1:2) - startPoint(1:2));
numLegs = size(route,1) - 1;

% What the drawing function needs, in one structure
sceneData.Polytopes = polytopes;
sceneData.AllPoints = allPoints;
sceneData.StartPoint = startPoint;
sceneData.FinishPoint = finishPoint;
sceneData.Route = route;
sceneData.StraightDistance = straightDistance;

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene up to that panel
% (its "stage"), from scratch, so any panel can be shown again. Panel 5 has
% one step per leg of the route.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): get from the green start to the red finish by the shortest route'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): %.0f obstacles are in the way. fcn_AStar_definePolytopes makes them from their corners', numel(polytopes))}, ...
	1, secondsPerStep, drawStage(2)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 3: fcn_AStar_makePointsTable numbers all %.0f corners; a shortest route only ever turns at a corner', size(allPoints,1))}, ...
	1, secondsPerStep, drawStage(3)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 4: the straight line would be %.2f m, but obstacles block it', straightDistance)}, ...
	1, secondsPerStep, drawStage(4)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 5: fcn_AStar_planPathAroundPolytopes finds the shortest route, in %.0f straight legs', numLegs)}, ...
	numLegs, secondsPerStep, drawStage(5)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 6 (summary): the shortest route is %.2f m, only %.1f%% longer than the blocked straight line.', cost, 100*(cost/straightDistance-1)); ...
	'Notice: the route touches the obstacles at their corners. To keep a distance, make the obstacles bigger first.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(6))];

%% Play the panels
fcn_AStar_demoPanels(panels, Goal=goalText, FigureTag='script_demo_AStar_shortestRoute', StartPanel=startPanel);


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

%% fcn_INTERNAL_drawScene
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex)
% Draws the scene up to a stage (1 the two ends, 2 the obstacles, 3 the
% numbered corners, 4 the blocked straight line, 5 the route leg by leg, 6
% all of it) into cleared axes. At stage 5, stepIndex is the leg.
stepLines = {};
startPoint = sceneData.StartPoint;
finishPoint = sceneData.FinishPoint;
allPoints = sceneData.AllPoints;
route = sceneData.Route;
if stage >= 2
	polytopes = sceneData.Polytopes;
else
	polytopes = [];
end
fcn_INTERNAL_drawMap(demoAxes, polytopes, startPoint, finishPoint, [-1 21 -1 12]);

% Stage 3: every corner, with its number just outside the obstacle
if stage >= 3
	plot(demoAxes, allPoints(:,1), allPoints(:,2), 'k.', 'MarkerSize', 14, 'DisplayName', 'Corners');
end
if 3 == stage
	for ith_point = 1:size(allPoints,1)
		awayDirection = allPoints(ith_point,1:2) - polytopes(allPoints(ith_point,4)).mean;
		labelXY = allPoints(ith_point,1:2) + 0.55*awayDirection/norm(awayDirection);
		text(demoAxes, labelXY(1), labelXY(2), sprintf('%.0f', allPoints(ith_point,3)), 'HorizontalAlignment', 'center', 'FontSize', 8);
	end
end

% Stage 4: the straight line
if stage >= 4
	plot(demoAxes, [startPoint(1) finishPoint(1)], [startPoint(2) finishPoint(2)], 'r-', 'LineWidth', 1, ...
		'DisplayName', sprintf('Straight line, blocked: %.2f m', sceneData.StraightDistance));
end

% Stage 5: the route, up to the leg this step shows, then all of it
if stage >= 5
	if 5 == stage
		legsShown = stepIndex;
		legLength = norm(route(stepIndex+1,1:2) - route(stepIndex,1:2));
		stepLines = {sprintf('Leg %.0f of %.0f: to (%.1f, %.1f), %.2f m', stepIndex, size(route,1)-1, route(stepIndex+1,1), route(stepIndex+1,2), legLength)};
	else
		legsShown = size(route,1) - 1;
	end
	plot(demoAxes, route(1:legsShown+1,1), route(1:legsShown+1,2), 'b.-', 'LineWidth', 3, 'MarkerSize', 22, 'DisplayName', 'Shortest route');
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
