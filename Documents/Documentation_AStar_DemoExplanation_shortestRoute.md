# Demo: find the shortest route around obstacles

*Script `DemoScripts/script_demo_AStar_shortestRoute.m`; it uses `fcn_AStar_definePolytopes`, `fcn_AStar_makePointsTable` and `fcn_AStar_planPathAroundPolytopes`. Menu option 1 of `script_demo_AStar`.*

## How to run it

After `script_demo_AStar` has run once (it sets the path), type:
```matlab
script_demo_AStar_shortestRoute
```
To open it at a panel, for example panel 4:
```matlab
demoStartPanel = 4; script_demo_AStar_shortestRoute
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: a start (green) and a finish (red) | Nothing is in the way yet |
| 2 of 6 | The setup: six obstacles | Each one is just a list of corners |
| 3 of 6 | All 24 corners, numbered | A shortest route only ever turns at a corner |
| 4 of 6 | The straight line, 20.00 m, blocked | It passes through three obstacles |
| 5 of 6 | The shortest route, one leg per step | Four legs; every turn is at a corner |
| 6 of 6 | The summary | 21.60 m, 8.0% longer than the straight line |

## The idea

Three calls: define the obstacles, number the points, plan.

```matlab
polytopes = fcn_AStar_definePolytopes({[4 -3; 8 -3; 8 6; 4 6]});
[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [0 0], [12 0]);
[cost, route] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints);
```

`cost` is the route's length (here 14), and `route` has one row per point, x and y first.

## The last panel

![The last panel of the demo: six grey obstacles, the blocked straight line as a thin red line, and the shortest route in blue, touching three corners](../Images/DemoExplanation_shortestRoute_lastPanel.png)

## Try this

- Change the finish to `[20 1]`: the route now goes under the obstacles, 21.65 m.
- Take out the second obstacle, `[9 4; 12 3; 13 7; 10 9]`: the route drops to 20.65 m, with two turns.

## Where it is tested

`Functions/script_test_fcn_AStar_planPathAroundPolytopes.m`.
