# Design: the planner

*How `fcn_AStar_planPathAroundPolytopes` and its three helpers work, why they are built this way, and how they were checked. Layout from `Documentation_AStar_template.md`.*

**Status:** BUILT, 2026-12-23, Sean Brennan (drafted with Claude), from the 2018 planner by Seth Tau.

## Review now

- T001, below: play the demos and judge them.

## 1. What it is for

Finding the shortest route from a start to a finish around polygon obstacles ("polytopes"), without a grid. A shortest route around polygons only turns at their corners, so the planner looks at the corners and nothing else.

## 2. The four functions

| Function | What it does |
|---|---|
| `fcn_AStar_definePolytopes` | makes the obstacle structure from lists of corners |
| `fcn_AStar_makePointsTable` | numbers every corner, the start and the finish |
| `fcn_AStar_findVisiblePoints` | says which points can be reached from one point in a straight line |
| `fcn_AStar_planPathAroundPolytopes` | finds the shortest route |

`fcn_Astar_path_plan`, the planner's old name, only calls the new one.

## 3. How the search works

1. Each point found has a **distance so far** (the shortest way found to it from the start) and an **estimate**: the distance so far, plus the straight line from the point to the finish.
2. The planner takes the waiting point with the lowest estimate. On a tie, it takes the one found first.
3. If that point is the finish, the route is done.
4. Otherwise it asks which points can be reached from there in a straight line. If the finish can, only the finish is considered, since nothing beats a straight line. If it cannot, every visible corner not yet explored is.
5. Each of those points is given its new distance if that is shorter than the one it had.
6. If no point is waiting, there is no route: `cost` is `Inf` and `route` is empty.

The straight line is never longer than the real way, so an estimate is never too high. That is why the first route to reach step 3 is the shortest one, and why `HeuristicWeight` may not be above 1.

## 4. What counts as blocked

- A line is blocked only if part of it is **inside** an obstacle.
- Touching a corner, or running along a side, is clear. So two obstacles that only touch leave a gap of zero width that a route can use. Let walls overlap to close it.
- Obstacles may be concave (have corners that point inward), and may overlap.
- A start or finish inside an obstacle has no route.
- The route touches the obstacles. The planner knows nothing about the size of a vehicle: make the obstacles bigger first if it must keep a distance.

VGraph's `fcn_VGraph_clearAndBlockedPoints` differs in one way: there, a line that only touches a corner is blocked. The shortest length is the same, because the route can stop at that corner and go on.

## 5. Units

Any length unit works, if every input uses the same one. The demos use meters, with x to the right and y up.

## 6. What changed from the 2018 planner

- **A bug is fixed (B001).** When the finish and a corner tied for the lowest estimate, and the corner had been found later, the planner stopped with "Index in position 1 exceeds array bounds". Reproduced with the original file on 2026-12-23; kept as test case 90001.
- **It runs from this repo alone.** It called four functions that were never here. `fcn_AStar_findVisiblePoints` replaces two of them, one line of MATLAB replaces the third, and the result of the fourth was never used.
- **Less memory.** Costs and parents are one column each, where they were square tables with only the first column in use.
- **New:** the `HeuristicWeight` and `FigNum` options, the `searchHistory` output, and input checks, including the point numbering the 2018 code relied on without saying so.
- **Same:** the first four inputs, the first two outputs, and the answers (section 7).

## 7. How it was checked

| Check | Result (2026-12-23) | Where |
|---|---|---|
| Route length against MATLAB's own `shortestpath`, on a graph made by sampling with `inpolygon` | 25 random maps, all equal within 1e-9 | kept: test case 20005 |
| No route enters an obstacle, by sampling with `inpolygon` | the same 25 maps | kept: test case 20005 |
| Route length against the original 2018 file, with VGraph's visibility function | 200 random maps, no difference | run once, not kept |
| Visibility against VGraph's function (its local branch, not yet released) | 353,938 answers, none different | run once, not kept |

Not checked: maps much larger than the test maps (9 obstacles), and obstacles whose sides cross each other. The random maps hold only convex obstacles that do not touch; concave ones are checked by hand-made cases.

## 8. Plan

1. Use the VGraph library for visibility, in place of `fcn_AStar_findVisiblePoints`, when VGraph is ready (W007).
2. Receive the plain A* functions that now live in BoundedAStar (W006).

## Tests for the user

**T001.** Play the demos from the menu, and judge what code cannot: pacing, clarity, colors, and whether each demo shows its idea.
```matlab
close all; clear functions; clc
cd('<where this repo is>')
script_demo_AStar
```
- (A) All six are clear, at a comfortable pace.
- (B) Something should change: say which demo and panel.

## Open questions

### Question list

(none)

## Change log

- 2026-12-23, Sean Brennan (answers Q006, Q007, Q009, Q010; decision D004): own small helper functions for now, VGraph later; the planner renamed with the old name kept; all three problems fixed; any unit, examples in meters. Built by Claude, unattended, the same morning.

## Sources

- `fcn_Astar_path_plan.m`, Seth Tau, 2018_06_13 (in git history before 2026-12-23).
- P. E. Hart, N. J. Nilsson, B. Raphael, "A Formal Basis for the Heuristic Determination of Minimum Cost Paths", IEEE Transactions on Systems Science and Cybernetics, 1968 (the A* algorithm; cited from memory, not checked).
