%% script_demo_AStar_equalRoutes
% What the planner does when two routes are equally short: it returns one of
% them, the same one every time, and the order of the corners decides which.
%
% How to run: first run script_demo_AStar from the repo root (it puts this
% repo's folders on the path), then either choose this demo from its menu,
% or type:
%       script_demo_AStar_equalRoutes
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 5; script_demo_AStar_equalRoutes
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
% - The way not taken is a thin solid line, not dashed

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
goalText = sprintf('%s: two equal routes, and which one is chosen', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% A diamond on the straight line from start to finish. Over the top and
% under the bottom are both 5 + 5
cornersTopFirst = [4 3; 3 0; 4 -3; 5 0];
sceneTop = fcn_INTERNAL_planScene(cornersTopFirst);

% The same diamond, with its corners listed from the bottom one
cornersBottomFirst = [4 -3; 5 0; 4 3; 3 0];
sceneBottom = fcn_INTERNAL_planScene(cornersBottomFirst);

% No longer a tie: the top corner is 0.5 higher. Still listed top first
cornersUneven = [4 3.5; 3 0; 4 -3; 5 0];
sceneUneven = fcn_INTERNAL_planScene(cornersUneven);

% The two ways around the even diamond
overTheTop = [0 0; 4 3; 8 0];
underTheBottom = [0 0; 4 -3; 8 0];
lengthTop = sum(sqrt(sum(diff(overTheTop).^2,2)));
lengthBottom = sum(sqrt(sum(diff(underTheBottom).^2,2)));

%% The panels: one per step of the story
% Each panel draws its whole scene from scratch, so any panel can be shown
% again.
drawWith = @(sceneData, otherWays, showRoute) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, otherWays, showRoute);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): find out what happens when two routes are exactly as short'}, ...
	1, secondsPerStep, drawWith(sceneTop,{},false)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): over the top is %.0f m, and under the bottom is %.0f m', lengthTop, lengthBottom)}, ...
	1, secondsPerStep, drawWith(sceneTop,{overTheTop,underTheBottom},false)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 3: the planner returns one of them, %.0f m, over the top', sceneTop.Cost); ...
	'The top corner was listed first (number 1), so it was found first and explored first'}, ...
	1, secondsPerStep, drawWith(sceneTop,{underTheBottom},true)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 4: list the same corners from the bottom one, and the route goes under: still %.0f m', sceneBottom.Cost)}, ...
	1, secondsPerStep, drawWith(sceneBottom,{overTheTop},true)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 5: move the top corner up 0.5 m and there is no tie: the planner goes under, %.0f m, though top is listed first', sceneUneven.Cost)}, ...
	1, secondsPerStep, drawWith(sceneUneven,{[0 0; 4 3.5; 8 0]},true)); ...
	fcn_INTERNAL_makePanel({'Panel 6 (summary): with a tie, the point found first wins. The same map always gives the same route.'; ...
	'Notice: the order of the corners only ever breaks a tie. It never makes the route longer.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawWith(sceneTop,{underTheBottom},true))];

%% Play the panels
fcn_AStar_demoPanels(panels, Goal=goalText, FigureTag='script_demo_AStar_equalRoutes', StartPanel=startPanel);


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
function sceneData = fcn_INTERNAL_planScene(corners)
% Plans the map with one obstacle, from (0,0) to (8,0), and keeps what the
% drawing function needs
polytopes = fcn_AStar_definePolytopes({corners});
[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [0 0], [8 0]);
[cost, route] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints);
sceneData.Polytopes = polytopes;
sceneData.AllPoints = allPoints;
sceneData.StartPoint = startPoint;
sceneData.FinishPoint = finishPoint;
sceneData.Cost = cost;
sceneData.Route = route;
end % Ends fcn_INTERNAL_planScene

%% fcn_INTERNAL_drawScene
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, otherWays, showRoute)
% Draws the map with its corners numbered, the ways not taken, and, if
% asked, the route the planner returned, into cleared axes.
stepLines = {};
fcn_INTERNAL_drawMap(demoAxes, sceneData.Polytopes, sceneData.StartPoint, sceneData.FinishPoint, [-1 9 -4.5 4.5]);

% Each corner's number, inside the obstacle next to the corner
allPoints = sceneData.AllPoints;
for ith_point = 1:size(allPoints,1)
	towardMiddle = sceneData.Polytopes(1).mean - allPoints(ith_point,1:2);
	labelXY = allPoints(ith_point,1:2) + 0.25*towardMiddle;
	text(demoAxes, labelXY(1), labelXY(2), sprintf('%.0f', allPoints(ith_point,3)), 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
end

for ith_way = 1:numel(otherWays)
	wayHandle = plot(demoAxes, otherWays{ith_way}(:,1), otherWays{ith_way}(:,2), '-', 'Color', [0.4 0.75 0.4], 'LineWidth', 1.5, 'DisplayName', 'Another way');
	if ith_way > 1
		set(wayHandle, 'HandleVisibility', 'off'); % one legend entry for both
	end
end
if showRoute
	plot(demoAxes, sceneData.Route(:,1), sceneData.Route(:,2), 'b.-', 'LineWidth', 3, 'MarkerSize', 22, 'DisplayName', 'The planner''s route');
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
