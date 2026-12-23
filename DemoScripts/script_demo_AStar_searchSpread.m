%% script_demo_AStar_searchSpread
% Watch the A* search spread from the start to the finish: which point it
% explores next, and why.
%
% How to run: first run script_demo_AStar from the repo root (it puts this
% repo's folders on the path), then either choose this demo from its menu,
% or type:
%       script_demo_AStar_searchSpread
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_AStar_searchSpread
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
secondsPerExplore = 1.5; % how long each explored point shows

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
goalText = sprintf('%s: watch the search spread to the finish', demoLabel);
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
[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [0 5], [20 5]);

% The third output records every step of the search
[cost, route, searchHistory] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints);
numExplored = numel(searchHistory);

% What the drawing function needs, in one structure
sceneData.Polytopes = polytopes;
sceneData.PointTable = [allPoints; startPoint; finishPoint];
sceneData.StartPoint = startPoint;
sceneData.FinishPoint = finishPoint;
sceneData.Route = route;
sceneData.SearchHistory = searchHistory;

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene for that panel (its
% "stage"), from scratch, so any panel can be shown again. Panel 3 has one
% step per point the search explores.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): see how A* decides where to look next'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({'Panel 2 (setup): each point found gets an estimate: the distance to it, plus the straight line from it to the finish'; ...
	'The search always explores the waiting point with the lowest estimate'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 3: the search explores %.0f points, one per step', numExplored)}, ...
	numExplored, secondsPerExplore, drawStage(2)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 4: the finish has the lowest estimate, so no other route can be shorter: %.2f m', cost)}, ...
	1, secondsPerStep, drawStage(3)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 5 (summary): A* explored %.0f of the map''s %.0f points before it was sure of the shortest route.', numExplored, size(sceneData.PointTable,1)); ...
	'Notice: the estimate never goes down as the search spreads. When it reaches the finish, it is the route''s length.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(3))];

%% Play the panels
fcn_AStar_demoPanels(panels, Goal=goalText, FigureTag='script_demo_AStar_searchSpread', StartPanel=startPanel);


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
% Draws the scene for a stage (1 the map, 2 the search, one explored point
% per step, 3 the end of the search with the route) into cleared axes.
stepLines = {};
pointTable = sceneData.PointTable;
fcn_INTERNAL_drawMap(demoAxes, sceneData.Polytopes, sceneData.StartPoint, sceneData.FinishPoint, [-1 21 -1 12]);

if stage >= 2
	if 2 == stage
		thisStep = sceneData.SearchHistory(stepIndex);
	else
		thisStep = sceneData.SearchHistory(end);
	end

	% The shortest way found so far to each point: a line from its parent
	foundIDs = find(thisStep.ParentIDs>0);
	[linesX, linesY] = fcn_INTERNAL_linesToPlot(pointTable(thisStep.ParentIDs(foundIDs),1:2), pointTable(foundIDs,1:2));
	plot(demoAxes, linesX, linesY, '-', 'Color', [0.5 0.65 0.9], 'LineWidth', 1.25, 'DisplayName', 'Best way so far');

	% Points waiting and points done
	plot(demoAxes, pointTable(thisStep.OpenIDs,1), pointTable(thisStep.OpenIDs,2), 'o', 'MarkerSize', 7, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', 'b', 'LineWidth', 1.5, 'DisplayName', 'Waiting');
	if isempty(thisStep.ClosedIDs)
		closedXY = [nan nan]; % keeps the legend the same from the first step
	else
		closedXY = pointTable(thisStep.ClosedIDs,1:2);
	end
	plot(demoAxes, closedXY(:,1), closedXY(:,2), 'o', 'MarkerSize', 8, 'MarkerFaceColor', [1 0.6 0], 'MarkerEdgeColor', 'k', 'DisplayName', 'Explored');
end

% Stage 2: the point explored in this step, and its estimate
if 2 == stage
	currentID = thisStep.CurrentID;
	plot(demoAxes, pointTable(currentID,1), pointTable(currentID,2), 'p', 'MarkerSize', 18, 'MarkerFaceColor', [1 0.9 0], 'MarkerEdgeColor', 'k', 'DisplayName', 'Exploring now');
	distanceSoFar = thisStep.CostSoFar(currentID);
	distanceToGo = norm(pointTable(currentID,1:2) - sceneData.FinishPoint(1:2));
	stepLines = {sprintf('Exploring (%.1f, %.1f): %.2f m so far + %.2f m straight to the finish = %.2f m', ...
		pointTable(currentID,1), pointTable(currentID,2), distanceSoFar, distanceToGo, distanceSoFar+distanceToGo)};
end

% Stage 3: the route
if stage >= 3
	plot(demoAxes, sceneData.Route(:,1), sceneData.Route(:,2), 'b.-', 'LineWidth', 3, 'MarkerSize', 22, 'DisplayName', 'Shortest route');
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

%% fcn_INTERNAL_linesToPlot
function [linesX, linesY] = fcn_INTERNAL_linesToPlot(fromXY, toXY)
% Many separate lines as one x and one y vector for plot: both ends of each
% line, then a NaN to lift the pen
numLines = size(toXY,1);
fromXY = fromXY.*ones(numLines,1);
linesX = [reshape([fromXY(:,1) toXY(:,1) nan(numLines,1)]',[],1); nan];
linesY = [reshape([fromXY(:,2) toXY(:,2) nan(numLines,1)]',[],1); nan];
end % Ends fcn_INTERNAL_linesToPlot
