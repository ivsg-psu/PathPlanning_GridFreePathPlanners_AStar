# Demo: see which corners can be reached in a straight line

*Script `DemoScripts/script_demo_AStar_visiblePoints.m`; it uses `fcn_AStar_findVisiblePoints`. Menu option 2 of `script_demo_AStar`.*

## How to run it

After `script_demo_AStar` has run once (it sets the path), type:
```matlab
script_demo_AStar_visiblePoints
```
To open it at a panel, for example panel 3:
```matlab
demoStartPanel = 3; script_demo_AStar_visiblePoints
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: which corners can be reached without going through an obstacle | This is what the planner asks at every point it explores |
| 2 of 6 | The setup: a line from the start to each of the 24 corners | Most of them pass through something |
| 3 of 6 | The same lines, clear (green) or blocked (red) | Only 4 are clear |
| 4 of 6 | The view from three corners, one per step | Along an obstacle's own sides is clear; across its inside is not |
| 5 of 6 | Every clear line between any two points | 101 of 325 pairs |
| 6 of 6 | The summary | A line ends at the first corner it touches; a route can go on from there |

## The idea

The VGraph library answers the question (`fcn_VGraph_clearAndBlockedPoints`). A line that crosses a side of an obstacle is blocked. A line that crosses none can still run inside an obstacle, from corner to corner; then its middle is inside, so testing the middle finds it.

```matlab
polytopes = fcn_AStar_definePolytopes({[2 -1; 4 -1; 4 1; 2 1], [6 -1; 8 -1; 8 1; 6 1]});
isVisible = fcn_AStar_findVisiblePoints([0 0], [2 1; 6 1; 5 5], polytopes);
```

`isVisible` has one true or false per point asked about (here true, false, true).

## The last panel

![The last panel of the demo: six grey obstacles and every clear line between two points in green](../Images/DemoExplanation_visiblePoints_lastPanel.png)

## Try this

- Look from other corners in panel 4: change `lookFromIDs = [3 8 15];`. The numbers are the ones panel 3 of the shortest-route demo shows.

## Where it is tested

`Functions/script_test_fcn_AStar_findVisiblePoints.m`.
