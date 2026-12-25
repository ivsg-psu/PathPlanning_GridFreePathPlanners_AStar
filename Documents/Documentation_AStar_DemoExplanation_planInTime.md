# Demo: planning with time

*Script `DemoScripts/script_demo_AStar_planInTime.m`; it uses `fcn_AStar_planPath`, `fcn_AStar_generateCostGraph` and `fcn_AStar_findVisiblePoints`. Menu option 8 of `script_demo_AStar`.*

## How to run it

After `script_demo_AStar` has run once (it sets the path), type:
```matlab
script_demo_AStar_planInTime
```
To open it at a panel, for example panel 4:
```matlab
demoStartPanel = 4; script_demo_AStar_planInTime
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: reach the finish as early as possible | The gate in the wall is closed, and opens after 7 s |
| 2 of 6 | The four places a route can turn or wait at | Each is listed once for every second: 84 points |
| 3 of 6 | The graph, with time to the right and one row per place | Waiting is a flat leg; legs through the gate start only once it is open |
| 4 of 6 | The trip, second by second | It waits at the gate, and arrives at 13 s |
| 5 of 6 | The trip if the gate opens only after 12 s | It goes over the top of the wall, and arrives at 16 s |
| 6 of 6 | The summary, with both routes | The same map, two answers |

## The idea

A point can be more than a place: here it is a place at a time. The same spot at 3 s and at 4 s is two points, and a leg between them is one second of waiting. Something that moves or opens only changes which legs exist at which times. After that it is an ordinary search: `fcn_AStar_planPath` finds the cheapest way through the graph, with time as the cost.

All the points of the finish, one for each second, are given as finishes. The search goes to the one that costs least, which is the earliest arrival.

## The last panel

![The last panel of the demo: a wall with an open gate, the route through the gate as a thick blue line, and the route over the top of the wall as a thin purple line](../Images/DemoExplanation_planInTime_lastPanel.png)

## Try this

- Change `gateOpensAt = [7 12]` in the script to `[7 10]`: with the gate open after 10 s, waiting and going around both arrive at 16 s.

## Where it is tested

`Functions/script_test_fcn_AStar_planPath.m`, "With time as a coordinate, waiting for a gate to open".
