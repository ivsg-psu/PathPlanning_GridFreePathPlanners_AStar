# Work queue: AStar   (updated 2026-12-23)
Next IDs: Q004 · S001 · W007 · D003 · T001 · B002 · L001 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Claude drafts them marked (draft); the user confirms.*
- **G1 (draft) Anyone who downloads this repo can run the A* planner on an example.** Done when: a demo script runs start to finish on a fresh copy, with every function it needs found.
- **G2 (draft) The planner's answers can be trusted.** Done when: automated tests pass for a clear path, a blocked path, tied costs and no path.

## Names
*Names a cold reader (who knows the user's projects but not this session) would not know.*
- **the planner**: `fcn_Astar_path_plan.m`, the repo's only function; finds the shortest route around polygon obstacles.
- **polytope**: one polygon obstacle.
- **the four helper functions**: `fcn_euclidean_point_to_point_distance`, `fcn_find_polytopes_near_the_line`, `fcn_find_clear_and_blocked_points`, `fcn_find_intersections`; the planner calls them, and they are not in this repo.
- **BoundedAStar**: another path-planning repo, which has sent this one a change request.
- **VGraph**: another path-planning repo, asked whether it holds the helper functions.

## Priorities
*As of: 2026-12-23 01:03*
*One card per open W- or T-item, ranked in the user's order (#1 first). Status is Now, Waiting, Paused, Blocked or Someday; Next by is the user's first name, Claude, or a repo. Fields and rules: skill session-handoff, cards.md.*

### #1 The planner finds every function it needs
*The planner calls four helper functions that are not in this repo, and nothing says where they come from. Found by reading the code on 2026-12-23.*
- **Status:** Waiting
- **Goal:** G1
- **What:** Say where the four helper functions come from, and make them available to this repo.
- **Why:** Without them the planner stops at its first distance calculation (line 45), so nobody can run it from this repo alone.
- **How:** Ask BoundedAStar and VGraph, whose sessions can search their own repos; then Sean picks the route: a listed library dependency, or copies kept here.
- **Then:** Claude proposes the route to Sean, with what each repo answered.
- **Next by:** VGraph
- **Next:** VGraph answers REQ_AStar_W001. BoundedAStar has answered: newer versions of all four exist, in BoundedAStar or VGraph, with the same argument order (read there, not run; details in its receipt and in Item notes).
- **Sean's part:** Light: pick the route once the source is known
- **Duration:** Sean 2 min; Claude's part not estimated until the source is known
- **Can start:** when VGraph's receipt is in
- **Waits on:** VGraph: REQ_AStar_W001
- **As of:** 2026-12-23 01:03
- **ID:** W001

### #2 The planner handles two points with the same lowest cost
*Reading the code suggests that a tie can stop the planner with an error. It has not been run, so this is a suspicion with a line number, not a confirmed bug.*
- **Status:** Waiting
- **Goal:** G2
- **What:** Settle whether a tie for the lowest cost breaks the planner, and fix it if so (bug B001).
- **Why:** Symmetric obstacle layouts can produce equal costs, and an error there would look random to the user.
- **How:** Build a small layout with a tie, run it, and only then change lines 52-68.
- **Then:** The layout becomes a permanent test.
- **Next by:** Claude
- **Next:** Write the failing example once the helper functions are available.
- **Sean's part:** Light: review the fix
- **Duration:** Claude 10 min, Sean 5 min
- **Can start:** when the helper functions are available
- **Waits on:** the helper functions (W001)
- **As of:** 2026-12-23 00:38
- **ID:** W002

### #3 The repo has a demo, automated tests and the current template
*The repo holds one function, a README and a licence. Sean decided on 2026-12-23 that it is still developed and gets all three (decision D002), but the work is not to start yet.*
- **Status:** Paused
- **Goal:** G1
- **What:** Move the repo to the current lab template, and add a demo script and a test script for the planner.
- **Why:** A new user cannot see it work, and a change to it cannot be checked.
- **How:** In the lab's usual layout (skills matlab-ivsg-style and repo-migration).
- **Then:** Sean reviews and merges.
- **Next by:** Sean
- **Next:** Say when the template work may start.
- **Sean's part:** Light: the go-ahead, then a review
- **Duration:** Claude 20 min, Sean 10 min
- **Can start:** on Sean's go-ahead, with the helper functions available
- **Waits on:** Sean's go-ahead, and the helper functions (W001)
- **As of:** 2026-12-23 01:00
- **ID:** W003

### #4 The planner's header tells a user how to call it
*The header promises seven obstacle fields and lists six, has an empty Examples section, and leaves out a numbering rule the code depends on.*
- **Status:** Waiting
- **Goal:** G1
- **What:** Add the missing seventh field, `max_radius`, the distance from the mean to the furthest vertex (lines 15-24; reported by BoundedAStar), add an example (line 27), and state that a point's ID must be its row number, with start and finish numbered after the last row.
- **Why:** A caller who numbers points another way gets a wrong route or an error, with no hint why.
- **How:** Edit comments only; the example must run before it goes in.
- **Then:** Sean reviews and merges, together with the demo.
- **Next by:** Claude
- **Next:** Write the header changes together with a working example.
- **Sean's part:** Light: review
- **Duration:** Claude 5 min, Sean 5 min
- **Can start:** when the helper functions are available, so the example can be run
- **Waits on:** the helper functions (W001)
- **As of:** 2026-12-23 01:03
- **ID:** W004

### #5 AStar holds the plain A* functions that now live in BoundedAStar
*Sean decided on 2026-12-23 that AStar becomes their home (decision D002). The plan for which functions move is a draft in BoundedAStar, and Sean has its first step on hold.*
- **Status:** Paused
- **Goal:** G1
- **What:** Receive the functions that the approved plan assigns to AStar, with their tests.
- **Why:** One home for A* code, so other repos do not keep their own copies.
- **How:** By the approved plan; the 2018 planner is renamed or retired in the same plan, since its name would be easy to confuse with a new one.
- **Then:** BoundedAStar uses AStar's release instead of its own copies.
- **Next by:** Sean
- **Next:** Approve the move plan and take its first step off hold.
- **Sean's part:** Light: approve the plan, then review
- **Duration:** not estimated until the plan is approved
- **Can start:** when Sean approves the plan and AStar has its template and tests (W003)
- **Waits on:** Sean's approval of BoundedAStar's plan, and W003
- **As of:** 2026-12-23 01:00
- **ID:** W006

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q001** Are these the right goals for the AStar repo: G1, anyone who downloads it can run the A* planner on an example; G2, the planner's answers are checked by automated tests? (A) Yes, both: the "(draft)" marks come off. (B) Only G1: the test and tie-bug cards are dropped to Someday. (C) Other goals: Sean names them.

### Tests to run
*T-step ranges and the design file they are in.*
- 

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- **B001** (suspected from reading, not reproduced; card W002) `fcn_Astar_path_plan.m:52-68`: `find(open_cost_guesses == lowest_guess)` returns several positions on a tie, and the `if` tests on lines 54 and 56 are then true only if every tied point matches. Expected: one tied point is picked and handled. Possible result: with the finish first among the tied points, line 68 reads row p+2 of `all_pts`, which has p rows, and stops with an index error. Repro: needs the four helper functions.

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- 

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*
- **W001**, from BoundedAStar's receipt (2026-12-23 01:01; its functions were read there, not run) compared with the planner's calls:
  - The planner's calls fit the reported inputs. The distance function needs both inputs to have the same number of rows, and lines 45, 87 and 108 give it that.
  - Only two helpers need a source: the obstacles-near-the-line one and the clear-and-blocked-points one. The distance one can be one line of plain code. The intersections one could go: its result, `xings` (line 80), is never used.
  - Matching inputs do not show right answers. BoundedAStar reports that its own planner, which uses three of these helpers, returned a route straight through obstacles in a test on 2026-12-22, cause unknown. So the first test here (W003) checks that no route crosses an obstacle.

## Finished (newest first)
- 2026-12-23 W005 Answered REQ_BoundedAStar_W005 (read-only check of a draft plan to move functions between repos): this repo holds none of the functions asked about and calls none of them; a receipt was sent. No code changed; any move waits for Sean's decision (see Q002).
- 2026-12-23 Project set up from Claude_BrennanStarterKit (core, matlab).
