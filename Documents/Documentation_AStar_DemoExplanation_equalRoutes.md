# Demo: two equal routes, and which one is chosen

*Script `DemoScripts/script_demo_AStar_equalRoutes.m`; it uses `fcn_AStar_planPathAroundPolytopes`. Menu option 5 of `script_demo_AStar`.*

## How to run it

After `script_demo_AStar` has run once (it sets the path), type:
```matlab
script_demo_AStar_equalRoutes
```
To open it at a panel, for example panel 5:
```matlab
demoStartPanel = 5; script_demo_AStar_equalRoutes
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: a diamond exactly between the start and the finish | Its corners are numbered in the order they are listed |
| 2 of 6 | The two ways around it | Both are 10 m |
| 3 of 6 | The planner's route: over the top | The top corner is number 1 |
| 4 of 6 | The same diamond, listed from the bottom corner | Now the route goes under, still 10 m |
| 5 of 6 | The top corner moved up 0.5 m | No tie any more: the shorter way wins, whatever the order |
| 6 of 6 | The summary | The same map always gives the same route |

## The idea

When several points tie for the lowest estimate, the planner explores the one it found first. Points are found in the order of their numbers, which is the order in which the corners are listed.

```matlab
polytopes = fcn_AStar_definePolytopes({[4 3; 3 0; 4 -3; 5 0]});
[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [0 0], [8 0]);
[cost, route] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints);
```

Ties are where the 2018 planner had a bug: if the finish tied with a corner found after it, the planner stopped with an index error. That is fixed.

## The last panel

![The last panel of the demo: a grey diamond with its corners numbered 1 to 4, the planner's route over the top in blue, and the equal way under it as a thin green line](../Images/DemoExplanation_equalRoutes_lastPanel.png)

## Try this

- In `cornersUneven`, change `4 3.5` to `4 2.5`: the top is now the shorter way, and panel 5's route goes over it, 9.43 m. (The panel's words still describe the 0.5 m move up.)

## Where it is tested

`Functions/script_test_fcn_AStar_planPathAroundPolytopes.m`, "Two equal routes give one of them, the same one every time" and the BUG case.
