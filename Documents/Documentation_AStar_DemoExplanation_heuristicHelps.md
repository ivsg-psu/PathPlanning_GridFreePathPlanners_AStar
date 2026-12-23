# Demo: why the heuristic helps

*Script `DemoScripts/script_demo_AStar_heuristicHelps.m`; it uses the `HeuristicWeight` option of `fcn_AStar_planPathAroundPolytopes`. Menu option 6 of `script_demo_AStar`.*

## How to run it

After `script_demo_AStar` has run once (it sets the path), type:
```matlab
script_demo_AStar_heuristicHelps
```
To open it at a panel, for example panel 4:
```matlab
demoStartPanel = 4; script_demo_AStar_heuristicHelps
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: what the straight-line distance to the finish does for the search | |
| 2 of 6 | The setup: the start is in the middle of the map | A search can go the wrong way |
| 3 of 6 | The search without the heuristic, one point per step | It spreads in every direction: 25 points |
| 4 of 6 | The search with the heuristic | It heads for the finish: 6 points |
| 5 of 6 | Both searches and the route | The same route, 13.62 m |
| 6 of 6 | The summary | Less work, and still the shortest route |

## The idea

The heuristic is the straight-line distance from a point to the finish. Adding it to the distance so far makes points on the far side of the start look expensive, so they wait. Without it, A* becomes Dijkstra's method.

```matlab
polytopes = fcn_AStar_definePolytopes({[4 -3; 8 -3; 8 6; 4 6]});
[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [0 0], [12 0]);
[cost, route, searchHistory] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints, HeuristicWeight=0);
```

A weight above 1 is an error: the search could then stop at a route that is not the shortest.

## The last panel

![The last panel of the demo: the route in blue, a purple ring around each of the 25 points explored without the heuristic, and a smaller orange ring around the 6 explored with it](../Images/DemoExplanation_heuristicHelps_lastPanel.png)

## Try this

- Change `HeuristicWeight=0` in the script to a value in between. On this map, 0.5 explores 22 points and 0.75 explores 13, always for the same 13.62 m.

## Where it is tested

`Functions/script_test_fcn_AStar_planPathAroundPolytopes.m`, "Dijkstra's method, by turning the heuristic off" and the random maps.
