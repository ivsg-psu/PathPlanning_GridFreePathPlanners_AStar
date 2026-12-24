# Demo: one graph, several finishes

*Script `DemoScripts/script_demo_AStar_readyGraph.m`; it uses `fcn_AStar_planPath` and `fcn_AStar_generateCostGraph`. Menu option 7 of `script_demo_AStar`.*

## How to run it

After `script_demo_AStar` has run once (it sets the path), type:
```matlab
script_demo_AStar_readyGraph
```
To open it at a panel, for example panel 4:
```matlab
demoStartPanel = 4; script_demo_AStar_readyGraph
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: reach the finish that costs least, A, B or C | |
| 2 of 6 | The graph: 121 straight lines between 28 points | It is made once |
| 3 of 6 | One search for all three finishes, one point per step | C is the best, for 13.78 m |
| 4 of 6 | Soft ground around C: a meter there costs 3 times as much | The graph is the same; only costs change |
| 5 of 6 | The search again | A is the best now, for 20.64 |
| 6 of 6 | The summary, with both routes | The finish nearest in a straight line is not always the cheapest |

## The idea

`fcn_AStar_planPathAroundPolytopes` looks around as it goes, for one route. Here the looking is done first and kept as a graph: which points can be reached from which. After that, each search is quick, and it can answer more: which of several finishes is best, and what changes when some legs cost more than their length.

```matlab
points = [0 0; 3 4; 3 -1; 6 0];
visibilityGraph = [1 1 1 0; 1 1 0 1; 1 0 1 1; 0 1 1 1];
[costGraph, heuristicCosts] = fcn_AStar_generateCostGraph(points, 4);
[cost, routeIDs] = fcn_AStar_planPath(visibilityGraph, costGraph, heuristicCosts, 1, 4);
```

Costs may be raised freely. The heuristic must never be more than the real cost, so if some legs are made cheaper than their length, give `[]` in its place.

## The last panel

![The last panel of the demo: the route to finish A along the bottom of the map in blue, and the earlier route to finish C, now through soft ground, as a dashed purple line](../Images/DemoExplanation_readyGraph_lastPanel.png)

## Try this

- Change `softGroundFactor = 3` in the script to 1.2: the ground is hardly soft, and C stays the best.

## Where it is tested

`Functions/script_test_fcn_AStar_planPath.m`: "The best of several finishes", "A direct leg that costs more than the way around is not taken", and the random graphs. The same script also plans with time as a coordinate, which this demo does not show.
