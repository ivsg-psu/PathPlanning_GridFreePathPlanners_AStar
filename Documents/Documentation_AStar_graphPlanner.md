# Design: planning on a ready-made graph

*How `fcn_AStar_planPath` and `fcn_AStar_generateCostGraph` work, which four functions of BoundedAStar they replace, and why. To read beside sections 4.2 and 5 of BoundedAStar's move plan (`Documents/Documentation_BoundedAStar_functionMoves.md` in that repo). Layout from `Documentation_AStar_template.md`.*

**Status:** BUILT, 2026-12-24, Sean Brennan (drafted with Claude). BoundedAStar's old names call them, on a branch there that waits for its merge (section 6).

## Review now

- Nothing waiting: T003 passed (2026-12-24; see the Change log).

## 1. What it is for

AStar's own planner, `fcn_AStar_planPathAroundPolytopes`, finds out what it can see as it goes. The functions in BoundedAStar are given a graph made beforehand: which points see each other, and what each leg costs. That is useful when many routes are planned on one map, when a leg's cost is not its length, or when obstacles move and time is a coordinate.

On one map, one route, AStar's planner is quicker: 3.9 ms, against 31.6 ms to make the whole graph and 0.1 ms to search it (the middle of 120 maps of 16 to 18 obstacles). So the two do not compete; each has its use.

## 2. The four functions, as they are

| Function (`fcn_BoundedAStar_…`) | What it does | Needs |
|---|---|---|
| `Astar` | shortest route on a graph, one finish, points of 5 columns | DebugTools (checks), MapGen (plot) |
| `Astar3d` | the same, for points with a time or height (4 columns), and several finishes | DebugTools (checks) |
| `generateCostGraph` | the cost of every leg, and the heuristic, from the points | nothing |
| `createPhantomGoal` | adds one made-up goal behind several real ones, so that a search for it passes the best of them; 4 columns only | DebugTools (checks) |

## 3. What running them showed

They were run from BoundedAStar's folder, in fast mode, on 2026-12-24.

**They agree with AStar's planner.** On 120 random maps (99 where the route turns), whenever there is a route, both planners give the same length within 1e-9.

**Faults found:**

| # | Function | Fault | Shown by |
|---|---|---|---|
| 1 | `Astar` | never ends when there is no route | all 19 maps without a route; stopped after 10,000 rounds in a copy |
| 2 | `Astar` | takes the cost of the last leg from the heuristic, not from the cost graph | with no heuristic, a route of length 10 is given a cost of 5 |
| 3 | `Astar`, `Astar3d` | stop as soon as any explored point sees a finish, so the route is not the cheapest if a leg can cost more than the heuristic says | one direct leg of cost 30, a way around of cost 10: both take the direct leg |
| 4 | `Astar3d` | with several finishes, may not reach the best one (known in BoundedAStar; the same cause as 3) | 185 of 800 random graphs with 3 finishes; at worst almost 4 times the best cost |
| 5 | `generateCostGraph` | stops with an error when asked for a plot | the plot code uses a variable that does not exist |

- Faults 2 and 3 do not show when the cost is the straight-line distance and there is one finish. That is how most scripts use them.
- With the phantom goal, fault 4 goes away: 0 of 800 wrong.
- The environment flags in all four are MapGen's (`MATLABFLAG_MAPGEN_…`), copied from another repo.

BoundedAStar has been told (request REQ_AStar_W014). It has repaired faults 1, 2 and 5 of this table (d2a6c0e on its main); running the examples again here on 2026-12-24 confirms it. Faults 3 and 4, the early stop, went away with its move to AStar's functions (section 6).

## 4. The design: one graph planner (Sean, Q016 A)

Faults 1 to 4 have one cure: **stop only when a finish is the best point waiting**, or when nothing waits. AStar's own planner already works that way. A search on a graph needs only point numbers, not coordinates, so the same function serves points with or without a time.

| Now | In AStar |
|---|---|
| `Astar` and `Astar3d` | one function, `fcn_AStar_planPath`: one or several finishes, any number of coordinates |
| `createPhantomGoal` | not needed: several finishes work directly |
| `generateCostGraph` | `fcn_AStar_generateCostGraph`, without the broken plot |

**Checked with a prototype** (about 20 lines, in Claude's work folder): 3,000 random graphs with 1 to 4 finishes, a third with uneven costs and a third with no heuristic, against MATLAB's `distances`. No wrong cost, no bad route.

**The weakest point:** the answers change where faults 3 and 4 matter. BoundedAStar's move plan asks that a move change no answer, so its comparison of old and new outputs would show differences there. Each one has to be explained as a repair. Scripts written for the phantom goal must also change, or BoundedAStar keeps that function.

**How it is called.** The inputs are the graph, the costs, the heuristic, and the numbers of the start and the finishes; the route comes back as point numbers. A point's number is its row in the caller's own list, so the list may hold anything.

**What BoundedAStar needs, to keep its old names** as short functions that call the new ones:

| Old | New |
|---|---|
| point tables with a number column (3rd in 2D, 4th in 3D) | the numbers alone: `startID`, `finishIDs` |
| `route`, rows of the point table | `points(routeIDs,:)` |
| cost mode `"xy spatial only"`, `"xyz or xyt"`, `"time or z only"` | `"distance"`, `"distanceAndTime"`, `"time"` |

## 5. How it was checked

| Check | Result (2026-12-24) | Where |
|---|---|---|
| Cost against MATLAB's own `distances`, on random graphs with 1 to 4 finishes: distances, uneven costs, no heuristic | 300 graphs, none different | kept: test case 20005 |
| Cost against `fcn_AStar_planPathAroundPolytopes`, on random maps | 10 maps, all equal | kept: test case 20006 |
| No route, a dear direct leg, the start as a finish, time as a coordinate | as worked out by hand | kept: test cases 20001 to 20004, 20007 |
| The old cost graphs against the new, in all three modes | 900, none different | run once, not kept |
| The old 2D and 3D planners against the new, one finish, distances | 2,000 graphs, the same cost and the same points | run once, not kept |
| The old 3D planner against the new, three finishes | 1,000 graphs: 818 the same; on 182 the new one is cheaper, on none dearer | run once, not kept |

Not checked: large graphs. The two graphs are full N x N matrices, so memory grows with the square of the number of points.

## 6. Plan

1. BoundedAStar's old names `Astar`, `Astar3d` and `generateCostGraph` call the two functions (its commit 1245e9f, on Sean's go there; request REQ_AStar_W006). `createPhantomGoal` stays there, marked as not needed. Checked here on 2026-12-24 against MATLAB's own `distances`, through the old names: 1,000 random graphs with uneven costs, half of them with three finishes, no wrong cost and no bad route. What is left is the merge into BoundedAStar's main.

## Tests for the user

(none open: T002 and T003 passed 2026-12-24; see the Change log)

## Open questions

### Question list

(none)

## Change log

- 2026-12-24 14:02, Claude (W012; Sean, Q015 A): first draft, from running the four functions.
- 2026-12-24 14:07, Sean Brennan, Q016 (how should the four functions arrive in AStar?), answered (A), "merge into two": one graph planner that takes one or several finishes, with or without time, and the cost-graph maker. Not chosen: (B) the four as they are, with faults 1, 2 and 5 repaired; (C) the four unchanged. Decision D007.
- 2026-12-24 14:22, Claude (W006; Sean, Q017 A, "Yes, those two"): built, with tests and demo 7. Sections 4 to 6 rewritten from a plan to what is there.
- 2026-12-24 14:35, Sean Brennan, T002 (play demo 7, "One graph, several finishes"; judge the pace, the colors, the graph panel and the story), passed with one change: "Avoid dotted lines in demos. Otherwise, the demo was very clear and well done". Claude made the dotted and dashed lines solid in demos 1, 2, 5 and 7 and in the plot of `fcn_AStar_findVisiblePoints`.
- 2026-12-24 19:15, Claude (W016; Sean, Q022 A, "Yes, build it"): demo 8 shows planning with time. The functions were released in AStar_2026_12_24b.
- 2026-12-24 20:55, Sean Brennan, T003 (play demo 8, "Planning with time"; judge the pace, the chart in panel 3 and the story), passed: "All clear".
- 2026-12-24 22:40, Claude (W006): BoundedAStar reports that its old names call the two functions; checked here (section 6).

## Sources

- The four functions in BoundedAStar's `Functions/ToAstar/`, as on 2026-12-24.
- The runs, on Sean's PC in Claude's work folder: `scratch\claudeRun_w012.m`, `scratch\claudeRun_w012Prototype.m`, `scratch\claudeRun_oldVersusNew.m` and `scratch\claudeRun_w006Done.m`.
