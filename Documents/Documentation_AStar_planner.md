# Design: the planner

*How `fcn_AStar_planPathAroundPolytopes` and its three helpers work, why they are built this way, and how they were checked. Layout from `Documentation_AStar_template.md`.*

**Status:** BUILT, 2026-12-23, Sean Brennan (drafted with Claude), from the 2018 planner by Seth Tau.

## Review now

- Nothing waiting: T001 passed (2026-12-24; see the Change log).

## 1. What it is for

Finding the shortest route from a start to a finish around polygon obstacles ("polytopes"), without a grid. A shortest route around polygons only turns at their corners, so the planner looks at the corners and nothing else.

## 2. The four functions

| Function | What it does |
|---|---|
| `fcn_AStar_definePolytopes` | makes the obstacle structure from lists of corners |
| `fcn_AStar_makePointsTable` | numbers every corner, the start and the finish |
| `fcn_AStar_findVisiblePoints` | says which points can be reached from one point in a straight line, by asking the VGraph library |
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

The VGraph library decides, through `fcn_VGraph_clearAndBlockedPoints` in its concave mode:

- A line with a part **inside** an obstacle is blocked.
- A line may run along a side, and may end at a corner. If it touches a corner and goes on, it is blocked: a route stops at that corner and goes on from there, with the same length.
- So two obstacles that only touch leave a gap of zero width that a route can use. Let walls overlap to close it.
- A line may dip into an obstacle by up to 0.01% of the obstacle's size. VGraph counts that as rounding, since the corners of maps made by MapGen are rounded. On 1 of 150 random maps of star-like obstacles this gave a route 0.8% shorter than the exact one: it cut 0.07 mm deep through an obstacle about 3 m across.
- Obstacles may be concave (have corners that point inward), and may overlap. An obstacle's own sides may touch but not cross: the point where they cross is not a corner, so no route could turn there.
- A start or finish inside an obstacle has no route.
- The route touches the obstacles. The planner knows nothing about the size of a vehicle: make the obstacles bigger first if it must keep a distance.

## 5. Units

Any length unit works, if every input uses the same one. The demos use meters, with x to the right and y up.

## 6. What changed from the 2018 planner

- **A bug is fixed (B001).** When the finish and a corner tied for the lowest estimate, and the corner had been found later, the planner stopped with "Index in position 1 exceeds array bounds". Reproduced with the original file on 2026-12-23; kept as test case 90001.
- **Every function it needs is found.** It called four functions that were never here. `fcn_AStar_findVisiblePoints` replaces two of them (with its own calculation until 2026-12-24, with VGraph's since), one line of MATLAB replaces the third, and the result of the fourth was never used.
- **Less memory.** Costs and parents are one column each, where they were square tables with only the first column in use.
- **New:** the `HeuristicWeight` and `FigNum` options, the `searchHistory` output, and input checks, including the point numbering the 2018 code relied on without saying so.
- **Same:** the first four inputs, the first two outputs, and the answers (section 7).

## 7. How it was checked

The checks marked "run once" were made with this repo's own visibility calculation, before the switch to VGraph (section 8). The kept test cases all pass with VGraph too.

| Check | Result (2026-12-23; the last four rows 2026-12-24) | Where |
|---|---|---|
| Route length against MATLAB's own `shortestpath`, on a graph made by sampling with `inpolygon` | 25 random maps, all equal within 1e-9 | kept: test case 20005 |
| No route enters an obstacle, by sampling with `inpolygon` | the same 25 maps | kept: test case 20005 |
| Route length against the original 2018 file, with VGraph's visibility function | 200 random maps, no difference | run once, not kept |
| Visibility against VGraph's function (its local branch, not yet released) | 353,938 answers, none different | run once, not kept |
| Route length against `shortestpath`, on a graph made with MATLAB's `polyshape`: concave, touching, overlapping and convex obstacles, up to 36 a map and 216 corners | 555 random maps, none different; on 526 the route turns, on 19 there is none | 45 maps kept: test case 20008; larger maps: test case 20009 |
| 100 touching obstacles: A* against Dijkstra's method, and every leg of the route clear by `polyshape` | the same length, all clear | kept: test case 20009 |
| Three deliberate mistakes put into `fcn_AStar_findVisiblePoints`, one at a time | the planner's tests caught all three | run once, not kept |
| Obstacles whose own sides cross (a bow tie, a five-pointed star) | refused, with the two sides named (B002); shapes that only touch themselves, and 300 random shapes that do not cross, are accepted | kept: test case 90001 of `fcn_AStar_definePolytopes` |

Not checked: an obstacle whose outline crosses itself exactly at one of its own corners. It is accepted, and its area and mean may be wrong. The planner uses neither, and a route can turn at that corner.

**How long it takes.** The middle of 5 random maps of convex obstacles, on Sean's PC in MATLAB R2025b, with start and finish on opposite sides:

| Obstacles | Corners (about) | A* | Dijkstra's method |
|---|---|---|---|
| 9 | 40 | under 0.01 s | under 0.01 s |
| 25 | 120 | under 0.01 s | 0.03 s |
| 49 | 220 | under 0.01 s | 0.08 s |
| 100 | 450 | 0.02 s | 0.7 s |
| 196 | 860 | 0.06 s | 5 s |

A* is this quick when the way to the finish is fairly direct. When there is no route, it must explore every point it can reach, so it takes about as long as Dijkstra's method.

## 8. The switch to VGraph

On 2026-12-24 `fcn_AStar_findVisiblePoints` was changed to ask the VGraph library (W007; Sean, Q021 A). It keeps its name, inputs and outputs, so nothing that calls it changed. All the test scripts and all eight demos pass with it, and no route in the demos changed its length. Two demos show fewer lines, since lines past a corner no longer count: 101 of 325 pairs in demo 2 (it was 105), and 118 legs in demo 7 (it was 121).

**The first run was checked too** (2026-12-24; Sean, Q023 A), in a fresh copy with no `Utilities/` folder. `script_demo_AStar` downloaded seven libraries in under half a minute: DebugTools, VGraph (VGraph_v2026_12_24b), and the five they need in turn (MapGenClass, PathClass, PlotRoad, GeometryClass, GPSClass). Its menu then played all eight demos. A second start found everything installed and took 7 s. All 224 test sections passed in that copy. Checked on Sean's PC only, in MATLAB R2025b, without windows.

**The trial before it.** A copy of the planner was run with VGraph's `fcn_VGraph_clearAndBlockedPoints` in place of `fcn_AStar_findVisiblePoints` (W011), on 750 random maps: 150 of each kind. VGraph's function has two modes.

| Obstacles | VGraph's concave mode | VGraph's convex mode (its default) |
|---|---|---|
| convex, with gaps | same length, same points | same length, same points |
| concave | same length, same points | not for these maps |
| overlapping | same length, same points | not tried |
| whole-number boxes, corners in line | same length; more points on 72 routes | the same as concave mode |
| touching | same length; more points on 86 routes | **27 routes go through an obstacle** |

- **Use concave mode.** In convex mode a line can cross an obstacle from corner to corner, if the far corner is listed as a neighbor's that touches there. Confirmed with `polyshape`, and with two squares that share one corner. VGraph corrected this in its release VGraph_v2026_12_24b; on the same 150 maps no route goes through an obstacle now. Concave mode is still the one to use, since it is right for every shape.
- **The extra points** are corners the route only touches: VGraph blocks a line that touches a corner, so the route stops there and goes on. Its length is the same.
- **It is faster.** With VGraph's concave mode, planning 9 to 196 obstacles took between a third and three quarters of the time (52 ms against 140 ms with 196 obstacles; the middle of 5 maps).
- **A map with no obstacles** given as `[]` stopped VGraph's function with an error. That is corrected in the same release.

## 9. Plan

1. Release, once Sean has judged demo 8 (T003, in `Documentation_AStar_graphPlanner.md`).

Planning on a graph made beforehand is a separate function, `fcn_AStar_planPath`: see `Documentation_AStar_graphPlanner.md`.

## Tests for the user

(none open: T001 passed 2026-12-24; see the Change log)

## Open questions

### Question list

(none)

## Change log

- 2026-12-23, Sean Brennan (answers Q006, Q007, Q009, Q010; decision D004): own small helper functions for now, VGraph later; the planner renamed with the old name kept; all three problems fixed; any unit, examples in meters. Built by Claude, unattended, the same morning.
- 2026-12-24 02:56, Sean Brennan, T001 (play the six demos from the menu; judge pacing, clarity, colors, and whether each shows its idea), passed: "All clear".
- 2026-12-24 03:16, Claude (W009, unattended; Sean, Q014 A): the test gaps of section 7 closed, with test cases 20008 and 20009. No planner error was found, so no function changed. Planning times added.
- 2026-12-24 13:52, Claude (W010): the last gap of section 7, obstacles whose own sides cross, was a fault (B002): a bow tie of area 10 was accepted with area 6. `fcn_AStar_definePolytopes` now refuses such an obstacle.
- 2026-12-24 14:02, Claude (W011; Sean, Q015 A): section 8 added, the trial with VGraph; the Plan is section 9 now.
- 2026-12-24 19:15, Claude (W007; Sean, Q021 A, "Switch now"): visibility comes from VGraph. Sections 2, 4, 6, 7 and 8 follow, with new planning times.
- 2026-12-24 20:41, Claude (W007; Sean, Q023 A, "Yes, download"): the first run, with its downloads, checked in a fresh copy (section 8).

## Sources

- `fcn_Astar_path_plan.m`, Seth Tau, 2018_06_13 (in git history before 2026-12-23).
- P. E. Hart, N. J. Nilsson, B. Raphael, "A Formal Basis for the Heuristic Determination of Minimum Cost Paths", IEEE Transactions on Systems Science and Cybernetics, 1968 (the A* algorithm; cited from memory, not checked).
