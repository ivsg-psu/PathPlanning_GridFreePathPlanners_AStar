# Demo: what the planner returns in special cases

*Script `DemoScripts/script_demo_AStar_specialCases.m`; it uses `fcn_AStar_planPathAroundPolytopes`. Menu option 4 of `script_demo_AStar`.*

## How to run it

After `script_demo_AStar` has run once (it sets the path), type:
```matlab
script_demo_AStar_specialCases
```
To open it at a panel, for example panel 4:
```matlab
demoStartPanel = 4; script_demo_AStar_specialCases
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal, on a map where nothing is in the way | |
| 2 of 6 | A clear line: cost = 20 | The route is just the start and the finish |
| 3 of 6 | A room: four walls with no gap, and a box inside | The walls overlap at the corners |
| 4 of 6 | No way out: cost = Inf, and an empty route | The planner tried the 5 points it could reach, then stopped |
| 5 of 6 | A finish inside an obstacle: cost = Inf | Every point outside was tried (9) |
| 6 of 6 | The summary | "No route" is an answer, not an error |

## The idea

If the search runs out of points to explore, there is no route. The planner says so with an infinite cost, so check the cost before using the route:

```matlab
walls = fcn_AStar_definePolytopes({[-3 -3; 3 -3; 3 -2; -3 -2], [-3 2; 3 2; 3 3; -3 3], [-3 -3; -2 -3; -2 3; -3 3], [2 -3; 3 -3; 3 3; 2 3]});
[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(walls, [0 0], [10 0]);
[cost, route] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, walls, allPoints);
if isinf(cost)
    disp('There is no route.');
end
```

**Walls must overlap to close a gap.** Touching a corner and moving along a side are allowed, so two obstacles that only touch leave a gap of zero width that a route can go through.

## The last panel

![The last panel of the demo: a finish inside an obstacle, and an orange ring around each of the nine points the planner tried](../Images/DemoExplanation_specialCases_lastPanel.png)

## Try this

- Open a door in the room: change the fourth wall, `[8 1; 9 1; 9 9; 8 9]`, to `[8 1; 9 1; 9 4; 8 4]`. The route is now a straight line of 13 m.

## Where it is tested

`Functions/script_test_fcn_AStar_planPathAroundPolytopes.m`, "A clear path is a straight line" and "No way out gives an infinite cost and an empty route".
