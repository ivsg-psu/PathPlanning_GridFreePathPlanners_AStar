%% script_demo_AStar_visiblePoints
% See which corners can be reached from a point in a straight line. This is
% the question the planner asks at every point it explores.
%
% How to run: first run script_demo_AStar from the repo root (it puts this
% repo's folders on the path), then either choose this demo from its menu,
% or type:
%       script_demo_AStar_visiblePoints
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_AStar_visiblePoints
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
% - Blocked lines are thin, pale solid lines, not dotted
% - The last panel says what the VGraph library counts as clear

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
goalText = sprintf('%s: see which corners can be reached in a straight line', demoLabel);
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
pointTable = [allPoints; startPoint; finishPoint];
numPoints = size(pointTable,1);

% From the start: which points are visible?
isVisibleFromStart = fcn_AStar_findVisiblePoints(startPoint, allPoints, polytopes);

% From every point: which others are visible? Each clear line is kept once
lineEnds = zeros(0,2);
for ith_point = 1:numPoints-1
	otherIDs = (ith_point+1:numPoints)';
	isVisible = fcn_AStar_findVisiblePoints(pointTable(ith_point,:), pointTable(otherIDs,:), polytopes);
	lineEnds = [lineEnds; ith_point*ones(sum(isVisible),1), otherIDs(isVisible)]; %#ok<AGROW>
end
numPairs = numPoints*(numPoints-1)/2;

% Three points to look from, one after another: corners 3, 8 and 15
lookFromIDs = [3 8 15];

% What the drawing function needs, in one structure
sceneData.Polytopes = polytopes;
sceneData.PointTable = pointTable;
sceneData.StartPoint = startPoint;
sceneData.FinishPoint = finishPoint;
sceneData.LineEnds = lineEnds;
sceneData.LookFromIDs = lookFromIDs;

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene for that panel (its
% "stage"), from scratch, so any panel can be shown again. Panel 4 has one
% step per point to look from.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): find which corners can be reached from a point without going through an obstacle'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): from the start, a line to each of the %.0f corners', size(allPoints,1))}, ...
	1, secondsPerStep, drawStage(2)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 3: fcn_AStar_findVisiblePoints says %.0f of them are clear; the rest pass through an obstacle', sum(isVisibleFromStart))}, ...
	1, secondsPerStep, drawStage(3)); ...
	fcn_INTERNAL_makePanel({'Panel 4: from a corner, the way along its own obstacle''s sides is clear, but not across the inside'}, ...
	numel(lookFromIDs), secondsPerStep, drawStage(4)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 5: all clear lines between any two points: %.0f of %.0f pairs. Every shortest route is made of these', size(lineEnds,1), numPairs)}, ...
	1, secondsPerStep, drawStage(5)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 6 (summary): of %.0f possible lines, only %.0f are clear, so the planner has few to choose from.', numPairs, size(lineEnds,1)); ...
	'Notice: a line may run along a side, and it ends at the first corner it touches. A route can go on from there.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(5))];

%% Play the panels
fcn_AStar_demoPanels(panels, Goal=goalText, FigureTag='script_demo_AStar_visiblePoints', StartPanel=startPanel);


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
% Draws the scene for a stage (1 the map, 2 lines from the start to every
% corner, 3 the same lines, clear or blocked, 4 the lines from a few
% corners, one per step, 5 every clear line) into cleared axes.
stepLines = {};
pointTable = sceneData.PointTable;
numCorners = size(pointTable,1) - 2;
fcn_INTERNAL_drawMap(demoAxes, sceneData.Polytopes, sceneData.StartPoint, sceneData.FinishPoint, [-1 21 -1 12]);

% Stage 2: lines from the start, not yet sorted
if 2 == stage
	[linesX, linesY] = fcn_INTERNAL_linesToPlot(sceneData.StartPoint(1:2), pointTable(1:numCorners,1:2));
	plot(demoAxes, linesX, linesY, '-', 'Color', [0.4 0.4 0.8], 'LineWidth', 1, 'DisplayName', 'Clear, or not?');
end

% Stages 3 and 4: lines from one point, sorted into clear and blocked
if 3 == stage || 4 == stage
	if 3 == stage
		lookFromID = sceneData.StartPoint(3);
	else
		lookFromID = sceneData.LookFromIDs(stepIndex);
	end
	otherIDs = setdiff(1:numCorners, lookFromID)';
	isVisible = fcn_AStar_findVisiblePoints(pointTable(lookFromID,:), pointTable(otherIDs,:), sceneData.Polytopes);
	[linesX, linesY] = fcn_INTERNAL_linesToPlot(pointTable(lookFromID,1:2), pointTable(otherIDs(~isVisible),1:2));
	plot(demoAxes, linesX, linesY, '-', 'Color', [0.95 0.6 0.6], 'LineWidth', 0.75, 'DisplayName', 'Blocked');
	[linesX, linesY] = fcn_INTERNAL_linesToPlot(pointTable(lookFromID,1:2), pointTable(otherIDs(isVisible),1:2));
	plot(demoAxes, linesX, linesY, '-', 'Color', [0 0.6 0], 'LineWidth', 2, 'DisplayName', 'Clear');
	plot(demoAxes, pointTable(otherIDs(isVisible),1), pointTable(otherIDs(isVisible),2), '.', 'Color', [0 0.6 0], 'MarkerSize', 20, 'HandleVisibility', 'off');
	if 4 == stage
		plot(demoAxes, pointTable(lookFromID,1), pointTable(lookFromID,2), 'p', 'MarkerSize', 16, 'MarkerFaceColor', [1 0.8 0], 'MarkerEdgeColor', 'k', 'DisplayName', 'Looking from here');
		stepLines = {sprintf('From corner %.0f, at (%.1f, %.1f): %.0f of the other %.0f corners are visible', lookFromID, pointTable(lookFromID,1), pointTable(lookFromID,2), sum(isVisible), numel(otherIDs))};
	end
end

% Stage 5: every clear line between two points
if stage >= 5
	lineEnds = sceneData.LineEnds;
	[linesX, linesY] = fcn_INTERNAL_linesToPlot(pointTable(lineEnds(:,1),1:2), pointTable(lineEnds(:,2),1:2));
	plot(demoAxes, linesX, linesY, '-', 'Color', [0 0.6 0], 'LineWidth', 0.75, 'DisplayName', 'Clear lines');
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
