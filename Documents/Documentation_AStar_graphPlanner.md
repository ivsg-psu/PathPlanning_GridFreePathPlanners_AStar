# Design: planning on a ready-made graph

*What the four A\* functions in BoundedAStar do when they are run, and how they should arrive in AStar. For Sean to read beside sections 4.2 and 5 of BoundedAStar's move plan (`Documents/Documentation_BoundedAStar_functionMoves.md` in that repo). Layout from `Documentation_AStar_template.md`.*

**Status:** DESIGN, 2026-12-24, Claude (W012). Nothing has moved, and no function was changed.

## Review now

1. Q016 (below): one graph planner, or the four functions as they are?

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

BoundedAStar has been told (request REQ_AStar_W014).

## 4. Proposal: one graph planner

Faults 1 to 4 have one cure: **stop only when a finish is the best point waiting**, or when nothing waits. AStar's own planner already works that way. A search on a graph needs only point numbers, not coordinates, so the same function serves points with or without a time.

| Now | In AStar |
|---|---|
| `Astar` and `Astar3d` | one function, `fcn_AStar_planPath`: one or several finishes, any number of coordinates |
| `createPhantomGoal` | not needed: several finishes work directly |
| `generateCostGraph` | `fcn_AStar_generateCostGraph`, without the broken plot |

**Checked with a prototype** (about 20 lines, in Claude's work folder): 3,000 random graphs with 1 to 4 finishes, a third with uneven costs and a third with no heuristic, against MATLAB's `distances`. No wrong cost, no bad route.

**The weakest point:** the answers change where faults 3 and 4 matter. BoundedAStar's move plan asks that a move change no answer, so its comparison of old and new outputs would show differences there. Each one has to be explained as a repair. Scripts written for the phantom goal must also change, or BoundedAStar keeps that function.

**What each piece needs when it comes:**
- `fcn_AStar_planPath`: tests for no route, one finish, several finishes, uneven costs and a time coordinate; one demo, "Many routes on one map", and one with a moving obstacle if Sean wants it.
- `fcn_AStar_generateCostGraph`: its three modes (distance with time, time only, distance only) and a test of each.
- No libraries: the input checks and plots use MATLAB only, as in the rest of the repo.
- BoundedAStar keeps the old names as short functions that call the new ones, as its plan says.

## 5. Plan

1. Sean answers Q016 and reviews the move plan.
2. BoundedAStar asks AStar to receive the functions (step 3 of its plan).
3. Claude writes them on the IVSG template, tests first, and compares old and new on the same graphs (W006), together with the switch to VGraph (W007).

## Tests for the user

(none yet)

## Open questions

### Question list

**Q016.** How should BoundedAStar's four A\* functions arrive in AStar?
- (A) *Recommended.* As two: one graph planner that takes one or several finishes, with or without time, and the cost-graph maker. The faults in section 3 are gone, and there is one search to maintain. Some answers change, for the better.
- (B) As the four they are, with faults 1, 2 and 5 repaired. Answers change least; two copies of the search stay, and several finishes still need the phantom goal.
- (C) As the four they are, unchanged. The faults come along, recorded as bugs.

## Change log

- 2026-12-24 14:02, Claude (W012; Sean, Q015 A): first draft, from running the four functions.

## Sources

- The four functions in BoundedAStar's `Functions/ToAstar/`, as on 2026-12-24.
- The runs, on Sean's PC in Claude's work folder: `scratch\claudeRun_w012.m` and `scratch\claudeRun_w012Prototype.m`.
