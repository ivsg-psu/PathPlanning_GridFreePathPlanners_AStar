# Work queue: AStar   (updated 2026-12-24)
Next IDs: Q016 · S001 · W013 · D007 · T002 · B003 · L002 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Claude drafts them marked (draft); the user confirms.*
- **G1 Anyone who downloads this repo can run the A* planner on an example.** Done when: a demo script runs start to finish on a fresh copy, with every function it needs found, and a clear demonstration of each core capability exists within the demo menu (Sean, 2026-12-23).
- **G2 The planner's answers can be trusted.** Done when: automated tests pass for a clear path, a blocked path, tied costs and no path.

## Names
*Names a cold reader (who knows the user's projects but not this session) would not know.*
- **the planner**: `fcn_AStar_planPathAroundPolytopes`, which finds the shortest route around polygon obstacles. Its name before 2026-12-23 was `fcn_Astar_path_plan`.
- **polytope**: one polygon obstacle.
- **BoundedAStar**: another path-planning repo, whose plain A* functions will move here.
- **VGraph**: another path-planning repo, the lab's home for "which points can see each other".

## Priorities
*As of: 2026-12-24 13:58*
*One card per open W- or T-item, ranked in the user's order (#1 first). Status is Now, Waiting, Paused, Blocked or Someday; Next by is the user's first name, Claude, or a repo. Fields and rules: skill session-handoff, cards.md.*

### #1 AStar holds the plain A* functions that now live in BoundedAStar
*Sean decided on 2026-12-23 that AStar becomes their home. The plan for which functions move is in BoundedAStar. Its first step, repairing broken calls there, is done. The table of what moves where waits for Sean's review. AStar has the template, tests and release it needed first.*
- **Status:** Blocked
- **Goal:** G1
- **What:** Receive the functions that the approved plan assigns to AStar, with their tests, and add each new core capability to the demo menu.
- **Why:** One home for A* code, so other repos do not keep their own copies.
- **How:** By the approved plan. The name `fcn_AStar_planPath` is free for the one that searches a ready-made graph.
- **Then:** Sean publishes AStar's next release, which also carries the check that refuses bow-tie obstacles. BoundedAStar then uses that release instead of its own copies.
- **Next by:** Sean
- **Next:** Review the move plan, sections 4.2 and 5 (`Documents/Documentation_BoundedAStar_functionMoves.md` in BoundedAStar), then say go for its step 3, the A* functions.
- **Sean's part:** Light: approve the plan, then review
- **Duration:** not estimated until the plan is approved
- **Can start:** when Sean approves the plan
- **Waits on:** Sean's approval of BoundedAStar's plan
- **As of:** 2026-12-24 13:58
- **ID:** W006

### #2 AStar uses VGraph to find which points can see each other
*AStar has its own small function for this now, so that it runs with no libraries. Sean wants it to use the VGraph library instead. VGraph released the fix this waited for on 2026-12-23. Sean then chose to make the switch together with card #1, so that users see one change, not two.*
- **Status:** Waiting
- **Goal:** G2
- **What:** Replace `fcn_AStar_findVisiblePoints` with the VGraph library.
- **Why:** One home for this code, so a fix is made once.
- **How:** List VGraph in `dependencies.json`, call it from the planner and demo 2, and check that the tests still pass. The two differ when a line only touches a corner (VGraph blocks it), so the points along a route may change, but not its length.
- **Then:** The first run of the demo installs VGraph and the libraries it lists (five others on 2026-12-23), so the README's "nothing to install" changes too.
- **Next by:** Claude
- **Next:** Make the switch in the same batch as card #1, on VGraph's newest release, and run the planner's tests, whose random maps cover concave, touching and overlapping obstacles.
- **Sean's part:** Light: review
- **Duration:** Claude 10 min, Sean 5 min
- **Can start:** when card #1 (W006) starts
- **Waits on:** W006
- **As of:** 2026-12-24 13:58
- **ID:** W007

### #3 What the switch to VGraph will change is known before it is made
*The switch (card #2) is decided, but nobody has run the planner with VGraph's function. Known so far, from reading: VGraph blocks a line that touches a corner. Not known: whether planning gets slower.*
- **Status:** Now
- **Goal:** G2
- **What:** Run the planner with VGraph's function in a scratch copy, on the same random maps, and compare route lengths, route points and planning times.
- **Why:** If it is much slower or gives a different length on some map, Sean should know before the switch, not after a release.
- **How:** In Claude's work folder, with the VGraph copy on this PC, read only. Nothing in the repo's code changes, and nothing is downloaded.
- **Then:** The results go into the planner's documentation. Sean decides on card #2 with numbers.
- **Next by:** Claude
- **Next:** Copy the planner to scratch, call `fcn_VGraph_clearAndBlockedPoints` from it, and run both on the same maps.
- **Sean's part:** Unattended: only the go-ahead (Q015)
- **Duration:** Claude 10 min
- **Can start:** now
- **As of:** 2026-12-24 13:58
- **ID:** W011

### #4 Sean can review the A* part of the move plan with facts from running the code
*BoundedAStar's plan sends four functions here: a planner for a ready-made graph, one for moving obstacles, one that makes the cost graph, and one for several goals. AStar has only read about them.*
- **Status:** Now
- **Goal:** G1
- **What:** Run the four in a scratch copy, compare the first with AStar's own planner on the same maps, and write one design file: names, inputs, what overlaps, which tests and demos each needs, and any fault found.
- **Why:** The plan says its weakest point is that nothing had been run. Two planners that disagree should not end up in one repo.
- **How:** BoundedAStar is only read. Faults found are sent to it as a request, not fixed here.
- **Then:** Sean reviews the design file together with the move plan (card #1).
- **Next by:** Claude
- **Next:** Read the four functions in BoundedAStar's `Functions/ToAstar/` and their tests.
- **Sean's part:** Unattended: only the go-ahead (Q015), then the review in card #1
- **Duration:** Claude 20 min
- **Can start:** now
- **As of:** 2026-12-24 13:58
- **ID:** W012

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q015** (2026-12-24) Which preparation should Claude do now, unattended? Neither changes published code. (A) *Recommended.* Both: the VGraph trial (W011) and the trial of the four functions planned to move here (W012). (B) Only the VGraph trial. (C) Neither: the cards wait.

### Tests to run
*T-step ranges and the design file they are in.*
- (none)

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- (none)

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- L001 (Sean, 2026-12-24 13:46) "Do not send merge requests unless one of the following conditions applies. Either it's been a day since a merge has occurred, or there's about to be a release, or there's a significant number of commits that are pending, where significant is at least 6, but generally more than 10." → proposed layer: skill (git-workflow §1, "Merge or just commit?"). In force in this repo now.

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*
- **W001**: BoundedAStar and VGraph answered REQ_AStar_W001 on 2026-12-23. Newer versions of the four missing helpers exist there, with the same argument order. BoundedAStar also reported that its own planner returned a route through obstacles in a test on 2026-12-22, cause unknown; AStar's test case 20005 checks for exactly that, and passes.

## Finished (newest first)
- 2026-12-24 W010, B002 Fixed: an obstacle whose own sides cross (a bow tie) was accepted with a wrong area and mean. `fcn_AStar_definePolytopes` now refuses it and names the two sides. Kept as its test case 90001, which failed before the fix.
- 2026-12-24 W009 The planner's test gaps are closed: 555 random maps with concave, touching, overlapping and many obstacles showed no error. Two test cases are kept (20008, 20009), and planning times are in the planner's documentation.
- 2026-12-24 W008 First release published by Sean: AStar_2026_12_24, a full release on main (pull request 2, 940f355). Other repos can now install AStar.
- 2026-12-24 T001 Sean on the six demos: "All clear". The branch is merged into main (pull request 1, 7511725). Goal G1 is reached for what the repo holds now.
- 2026-12-23 W003 The repo follows IVSG template release v1.8, with a menu of six demos, an explanation file for each, tests for every function, and a new README. A fresh copy ran the whole menu with nothing installed (commit: see git log).
- 2026-12-23 W004 The planner's header lists all seven obstacle fields (in `fcn_AStar_definePolytopes`), has an example, and states the point-numbering rule, which the code now also checks.
- 2026-12-23 W002, B001 Fixed: a tie between the finish and a corner found later stopped the 2018 planner with an index error. Reproduced with the original file first; kept as test case 90001.
- 2026-12-23 W001 The planner finds every function it needs: AStar has its own small helpers (Q006 A). Moving to VGraph later is W007.
- 2026-12-23 W005 Answered REQ_BoundedAStar_W005 (read-only check of a draft plan to move functions between repos): this repo held none of the functions asked about and called none of them; a receipt was sent.
- 2026-12-23 Project set up from Claude_BrennanStarterKit (core, matlab).
