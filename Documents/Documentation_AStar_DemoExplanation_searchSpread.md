# Demo: watch the search spread to the finish

*Script `DemoScripts/script_demo_AStar_searchSpread.m`; it uses the third output of `fcn_AStar_planPathAroundPolytopes`, `searchHistory`. Menu option 3 of `script_demo_AStar`.*

## How to run it

After `script_demo_AStar` has run once (it sets the path), type:
```matlab
script_demo_AStar_searchSpread
```
To open it at a panel, for example panel 3:
```matlab
demoStartPanel = 3; script_demo_AStar_searchSpread
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 5 | The goal: how A* decides where to look next | |
| 2 of 5 | The setup: each point's estimate is the distance to it, plus the straight line from it to the finish | The lowest estimate is explored next |
| 3 of 5 | The search, one explored point per step (9 steps) | Waiting points are white, explored ones orange, the current one a star. The estimate is written out at each step |
| 4 of 5 | The end: the finish has the lowest estimate | No other route can be shorter than 21.60 m |
| 5 of 5 | The summary | 9 of the 26 points were enough |

## The idea

The straight line to the finish is never longer than the real way. So a point's estimate is never more than the true length of the best route through it. When the finish itself has the lowest estimate, every other route is already known to be at least as long, and the search can stop.

```matlab
polytopes = fcn_AStar_definePolytopes({[4 -3; 8 -3; 8 6; 4 6]});
[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [0 0], [12 0]);
[cost, route, searchHistory] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints);
exploredIDs = [searchHistory.CurrentID];
```

`exploredIDs` lists the points in the order they were explored.

## The last panel

![The last panel of the demo: explored points in orange, waiting points in white, the best ways found so far in light blue, and the shortest route in dark blue](../Images/DemoExplanation_searchSpread_lastPanel.png)

## Try this

- In the script, add `HeuristicWeight=0` to the call to the planner: it now explores all 26 points for the same route. Demo 6 shows why.

## Where it is tested

`Functions/script_test_fcn_AStar_planPathAroundPolytopes.m`, "The search history tells the story of the search".
