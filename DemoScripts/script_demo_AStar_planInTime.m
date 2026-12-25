%% script_demo_AStar_planInTime
% Plan with time as a coordinate: wait for a gate to open, or go around the
% wall, whichever reaches the finish first.
%
% How to run: first run script_demo_AStar from the repo root (it puts this
% repo's folders on the path), then either choose this demo from its menu,
% or type:
%       script_demo_AStar_planInTime
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 4; script_demo_AStar_planInTime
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
secondsPerStep = 3;     % how long each still step shows while playing
secondsPerMove = 0.5;   % how long each second of the trip shows
speed = 1;              % how fast the traveler goes, in m/s
gateOpensAt = [7 12];   % when the gate opens, in s: first plan, second plan
lastTime = 20;          % the plan looks this far ahead, in s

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
goalText = sprintf('%s: planning with time', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% A wall with a gate in it. Below the gate the wall goes on to the edge of
% the map, so the only way around is over its top corner, at (5,6)
walls = fcn_AStar_definePolytopes({[4.8 1; 5.2 1; 5.2 5.6; 5 6; 4.8 5.6], [4.8 -2; 5.2 -2; 5.2 -1; 4.8 -1]});
gate = fcn_AStar_definePolytopes({[4.8 -1; 5.2 -1; 5.2 1; 4.8 1]});

% The places a route can turn or wait at
placeNames = {'Start','By the gate','Wall top','Finish'};
places = [0 0; 4 0; 5 6; 10 0];

% Plan once for each time the gate may open at
sceneData = cell(1,2);
for ith_plan = 1:2
	sceneData{ith_plan} = fcn_INTERNAL_planInTime(places, walls, gate, gateOpensAt(ith_plan), speed, lastTime);
	sceneData{ith_plan}.Walls = walls;
	sceneData{ith_plan}.Gate = gate;
	sceneData{ith_plan}.Places = places;
	sceneData{ith_plan}.PlaceNames = placeNames;
end
planEarly = sceneData{1};
planLate = sceneData{2};

%% The panels: one per step of the story
% Each panel draws its whole scene from scratch, so any panel can be shown
% again. Panels 4 and 5 have one step per second of the trip.
drawStart = @(demoAxes, stepIndex) fcn_INTERNAL_drawMap(demoAxes, planEarly, 0, false);
drawPlaces = @(demoAxes, stepIndex) fcn_INTERNAL_drawMap(demoAxes, planEarly, 0, true);
drawChart = @(demoAxes, stepIndex) fcn_INTERNAL_drawTimeChart(demoAxes, planEarly);
drawTrip  = @(plan) @(demoAxes, stepIndex) fcn_INTERNAL_drawTrip(demoAxes, plan, stepIndex-1);
drawBoth  = @(demoAxes, stepIndex) fcn_INTERNAL_drawBoth(demoAxes, planEarly, planLate);
panels = [ ...
	fcn_INTERNAL_makePanel({sprintf('Panel 1 (goal): reach the finish as early as possible. The gate is closed, and opens after %.0f s', gateOpensAt(1))}, ...
	1, secondsPerStep, drawStart); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): there are %.0f places to be: the two ends, in front of the gate, and the top of the wall', size(places,1)); ...
	sprintf('Each place is listed once for every second from 0 to %.0f, so a point is a place at a time: %.0f points in all', lastTime, size(planEarly.Points,1))}, ...
	1, secondsPerStep, drawPlaces); ...
	fcn_INTERNAL_makePanel({'Panel 3: the graph, with time to the right. Every leg goes forward in time, and waiting is a leg too (the flat ones)'; ...
	sprintf('A leg through the gate exists only once it is open. The earliest arrival is at %.0f s', planEarly.Cost)}, ...
	1, 2*secondsPerStep, drawChart); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 4: the trip. It is quicker to wait for the gate: arrival at %.0f s', planEarly.Cost)}, ...
	planEarly.Cost+1, secondsPerMove, drawTrip(planEarly)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 5: if the gate opens only after %.0f s, it is quicker to go over the wall: arrival at %.0f s', gateOpensAt(2), planLate.Cost)}, ...
	planLate.Cost+1, secondsPerMove, drawTrip(planLate)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 6 (summary): the same map, two answers: wait and arrive at %.0f s, or go around and arrive at %.0f s.', planEarly.Cost, planLate.Cost); ...
	'Notice: the planner knows nothing about gates. It finds the cheapest way through points that have a time.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawBoth)];

%% Play the panels
fcn_AStar_demoPanels(panels, Goal=goalText, FigureTag='script_demo_AStar_planInTime', StartPanel=startPanel);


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

%% fcn_INTERNAL_planInTime
function plan = fcn_INTERNAL_planInTime(places, walls, gate, gateOpensAt, speed, lastTime)
% Makes the graph of places at times, and plans the earliest arrival
numPlaces = size(places,1);
times = (0:lastTime)';
numTimes = numel(times);

% The points: every place at every second. Rows 1 to numTimes are place 1,
% and so on
points = [repelem(places,numTimes,1) repmat(times,numPlaces,1)];
pointID = @(placeID, timeIndex) (placeID-1)*numTimes + timeIndex;

% The legs
visibilityGraph = false(numPlaces*numTimes);
for fromPlace = 1:numPlaces
	isClearOfWalls = fcn_AStar_findVisiblePoints(places(fromPlace,:), places, walls);
	isClearOfGate = fcn_AStar_findVisiblePoints(places(fromPlace,:), places, gate);
	for toPlace = 1:numPlaces
		% How many whole seconds the leg takes. Waiting takes one
		numSeconds = max(1, ceil(norm(places(toPlace,:)-places(fromPlace,:))/speed));
		for timeIndex = 1:numTimes-numSeconds
			% A leg through the gate needs it open from the leg's start on
			isGateOpen = times(timeIndex) >= gateOpensAt;
			if isClearOfWalls(toPlace) && (isClearOfGate(toPlace) || isGateOpen)
				visibilityGraph(pointID(fromPlace,timeIndex), pointID(toPlace,timeIndex+numSeconds)) = true;
			end
		end
	end
end

% The costs: how long each leg takes. The finish at any time will do
startID = pointID(1,1);
finishIDs = pointID(numPlaces,1:numTimes);
costGraph = fcn_AStar_generateCostGraph(points, finishIDs, CostMode="time");

% The heuristic: no trip is quicker than a straight line at full speed
heuristicCosts = sqrt(sum((points(:,1:2) - places(numPlaces,:)).^2,2))'/speed;

[cost, routeIDs] = fcn_AStar_planPath(visibilityGraph, costGraph, heuristicCosts, startID, finishIDs);
plan.Cost = cost;
plan.Route = points(routeIDs,:);
plan.RoutePlaces = ceil(routeIDs/numTimes);
plan.Points = points;
plan.PointPlaces = repelem((1:numPlaces)',numTimes,1);
plan.VisibilityGraph = visibilityGraph;
plan.GateOpensAt = gateOpensAt;
end % Ends fcn_INTERNAL_planInTime

%% fcn_INTERNAL_drawTrip
function stepLines = fcn_INTERNAL_drawTrip(demoAxes, plan, timeNow)
% Draws where the traveler is at one time, and the way so far
fcn_INTERNAL_drawMap(demoAxes, plan, timeNow, false);
positionNow = interp1(plan.Route(:,3), plan.Route(:,1:2), timeNow);
wayXY = [plan.Route(plan.Route(:,3)<=timeNow,1:2); positionNow];
plot(demoAxes, wayXY(:,1), wayXY(:,2), 'b-', 'LineWidth', 3, 'DisplayName', 'The way so far');
plot(demoAxes, positionNow(1), positionNow(2), 'd', 'MarkerSize', 14, 'MarkerFaceColor', [0.2 0.5 1], 'MarkerEdgeColor', 'k', 'DisplayName', 'Traveler');

% Is the traveler standing still?
if timeNow >= plan.Cost
	stateText = 'at the finish';
else
	positionNext = interp1(plan.Route(:,3), plan.Route(:,1:2), timeNow+1);
	if isequal(positionNow, positionNext)
		stateText = 'waiting';
	else
		stateText = 'moving';
	end
end
if timeNow >= plan.GateOpensAt
	gateText = 'open';
else
	gateText = 'closed';
end
stepLines = {sprintf('Time %.0f s: the gate is %s, the traveler is %s', timeNow, gateText, stateText)};
legend(demoAxes); % fcn_AStar_demoPanels places it under the plot, centered
end % Ends fcn_INTERNAL_drawTrip

%% fcn_INTERNAL_drawBoth
function stepLines = fcn_INTERNAL_drawBoth(demoAxes, planEarly, planLate)
% Draws both routes on the map
stepLines = {};
fcn_INTERNAL_drawMap(demoAxes, planEarly, planEarly.GateOpensAt, false);
plot(demoAxes, planEarly.Route(:,1), planEarly.Route(:,2), 'b.-', 'LineWidth', 3, 'MarkerSize', 22, ...
	'DisplayName', sprintf('Gate opens at %.0f s: wait, arrive at %.0f s', planEarly.GateOpensAt, planEarly.Cost));
plot(demoAxes, planLate.Route(:,1), planLate.Route(:,2), '-', 'Color', [0.7 0.45 0.9], 'LineWidth', 1.5, ...
	'DisplayName', sprintf('Gate opens at %.0f s: go around, arrive at %.0f s', planLate.GateOpensAt, planLate.Cost));
legend(demoAxes); % fcn_AStar_demoPanels places it under the plot, centered
end % Ends fcn_INTERNAL_drawBoth

%% fcn_INTERNAL_drawTimeChart
function stepLines = fcn_INTERNAL_drawTimeChart(demoAxes, plan)
% Draws the graph with time to the right and one row per place, with the
% route on it. (On the map, a place at different times is one spot.)
stepLines = {};
grid(demoAxes,'on');
numPlaces = size(plan.Places,1);
time = plan.Points(:,3);
row = plan.PointPlaces;

% All the legs are one plotted object: both ends of each, then a NaN to lift
% the pen
[fromIDs, toIDs] = find(plan.VisibilityGraph);
legsX = [time(fromIDs) time(toIDs) nan(numel(fromIDs),1)]';
legsY = [row(fromIDs) row(toIDs) nan(numel(fromIDs),1)]';
plot(demoAxes, legsX(:), legsY(:), '-', 'Color', [0.65 0.8 0.9], 'LineWidth', 0.75, 'DisplayName', 'Legs a route can take');
plot(demoAxes, time, row, '.', 'Color', [0.4 0.4 0.4], 'MarkerSize', 10, 'DisplayName', 'A place at a time');
plot(demoAxes, plan.GateOpensAt*[1 1], [0.5 numPlaces+0.5], '-', 'Color', [0.95 0.6 0.1], 'LineWidth', 2, 'DisplayName', 'The gate opens');
plot(demoAxes, plan.Route(:,3), plan.RoutePlaces, 'b.-', 'LineWidth', 3, 'MarkerSize', 22, 'DisplayName', 'The route');
xlim(demoAxes, [-0.5 max(time)+0.5]);
ylim(demoAxes, [0.5 numPlaces+0.5]);
set(demoAxes, 'YTick', 1:numPlaces, 'YTickLabel', plan.PlaceNames);
xlabel(demoAxes, 'time (s)');
legend(demoAxes); % fcn_AStar_demoPanels places it under the plot, centered
end % Ends fcn_INTERNAL_drawTimeChart

%% fcn_INTERNAL_drawMap
function stepLines = fcn_INTERNAL_drawMap(demoAxes, plan, timeNow, flagPlaces)
% The wall, the gate if it is closed at this time, the start and the finish,
% in axes of a fixed size, and the names of the places if asked for
stepLines = {};
grid(demoAxes,'on');
axis(demoAxes,'equal');
xlim(demoAxes,[-1 11.5]);
ylim(demoAxes,[-2 7]);
xlabel(demoAxes,'x (m)');
ylabel(demoAxes,'y (m)');
for ith_wall = 1:numel(plan.Walls)
	wallHandle = patch(demoAxes, plan.Walls(ith_wall).xv, plan.Walls(ith_wall).yv, [0.75 0.75 0.75], ...
		'EdgeColor', [0.3 0.3 0.3], 'LineWidth', 1.5, 'DisplayName', 'Wall');
	if ith_wall > 1
		set(wallHandle, 'HandleVisibility', 'off'); % one legend entry for both
	end
end
if timeNow < plan.GateOpensAt
	patch(demoAxes, plan.Gate.xv, plan.Gate.yv, [0.95 0.6 0.1], 'EdgeColor', [0.3 0.3 0.3], 'LineWidth', 1.5, 'DisplayName', 'Gate, closed');
end
places = plan.Places;
plot(demoAxes, places(1,1), places(1,2), 'o', 'MarkerSize', 15, 'MarkerFaceColor', [0 0.7 0], 'MarkerEdgeColor', 'k', 'DisplayName', 'Start');
plot(demoAxes, places(end,1), places(end,2), 's', 'MarkerSize', 16, 'MarkerFaceColor', [0.85 0 0], 'MarkerEdgeColor', 'k', 'DisplayName', 'Finish');
if flagPlaces
	plot(demoAxes, places(2:end-1,1), places(2:end-1,2), 'k.', 'MarkerSize', 24, 'DisplayName', 'Places to turn or wait');
	labelsX = places(:,1) + [0; -0.6; 0; 0]; % the second one keeps clear of the gate
	text(demoAxes, labelsX, places(:,2)+0.7, plan.PlaceNames, 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
end
legend(demoAxes); % fcn_AStar_demoPanels places it under the plot, centered
end % Ends fcn_INTERNAL_drawMap
