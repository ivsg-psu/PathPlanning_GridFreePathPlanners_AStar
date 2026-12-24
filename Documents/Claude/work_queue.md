# Work queue: AStar   (updated 2026-12-24)
Next IDs: Q013 · S001 · W009 · D006 · T002 · B002 · L001 · R001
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
*As of: 2026-12-24 03:05*
*One card per open W- or T-item, ranked in the user's order (#1 first). Status is Now, Waiting, Paused, Blocked or Someday; Next by is the user's first name, Claude, or a repo. Fields and rules: skill session-handoff, cards.md.*

### #1 Other repos can install AStar from its first release
*The repo is ready: the release notes are in the README, and the template's release check passes. Sean publishes the release on GitHub, because Claude never does.*
- **Status:** Now
- **Goal:** G1
- **What:** Merge the release branch, then publish the release AStar_2026_12_24.
- **Why:** The lab's installer fetches only GitHub releases, so no other repo can use AStar until there is one.
- **How:** Merge the pull request first, then GitHub's "Draft a new release" on main, with the notes Claude gave in the chat (the same text is in the README).
- **Then:** BoundedAStar can list AStar in its dependencies when functions move here.
- **Next by:** Sean
- **Next:** Merge, then publish.
- **Sean's part:** Light: one merge and one paste
- **Duration:** Sean 5 min
- **Can start:** now
- **As of:** 2026-12-24 03:05
- **ID:** W008

### #2 AStar holds the plain A* functions that now live in BoundedAStar
*Sean decided on 2026-12-23 that AStar becomes their home. The plan for which functions move is a draft in BoundedAStar, and Sean has its first step on hold. AStar now has the template and tests it needed first.*
- **Status:** Paused
- **Goal:** G1
- **What:** Receive the functions that the approved plan assigns to AStar, with their tests, and add each new core capability to the demo menu.
- **Why:** One home for A* code, so other repos do not keep their own copies.
- **How:** By the approved plan. The name `fcn_AStar_planPath` is free for the one that searches a ready-made graph.
- **Then:** BoundedAStar uses AStar's release instead of its own copies.
- **Next by:** Sean
- **Next:** Approve the move plan and take its first step off hold.
- **Sean's part:** Light: approve the plan, then review
- **Duration:** not estimated until the plan is approved
- **Can start:** when Sean approves the plan
- **Waits on:** Sean's approval of BoundedAStar's plan
- **As of:** 2026-12-24 02:56
- **ID:** W006

### #3 AStar uses VGraph to find which points can see each other
*AStar has its own small function for this now, so that it runs with no libraries. Sean wants it to use the VGraph library instead, when VGraph is ready.*
- **Status:** Blocked
- **Goal:** G2
- **What:** Replace `fcn_AStar_findVisiblePoints` with the VGraph library.
- **Why:** One home for this code, so a fix is made once.
- **How:** List VGraph in `dependencies.json`, call it from the planner and demo 2, and check that the tests still pass. The two differ when a line only touches a corner (VGraph blocks it), so the points along a route may change, but not its length.
- **Then:** The first run of the demo installs VGraph and the libraries it lists (five others on 2026-12-23), so the README's "nothing to install" changes too.
- **Next by:** VGraph
- **Next:** VGraph merges and releases its fix for start and finish blocking each other on a clear map.
- **Sean's part:** Light: say when VGraph is ready, then review
- **Duration:** Claude 10 min, Sean 5 min
- **Can start:** when Sean says VGraph is ready
- **Waits on:** a VGraph release with that fix
- **As of:** 2026-12-23 05:50
- **ID:** W007

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- (none)

### Tests to run
*T-step ranges and the design file they are in.*
- (none)

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- (none)

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- (none)

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*
- **W001**: BoundedAStar and VGraph answered REQ_AStar_W001 on 2026-12-23. Newer versions of the four missing helpers exist there, with the same argument order. BoundedAStar also reported that its own planner returned a route through obstacles in a test on 2026-12-22, cause unknown; AStar's test case 20005 checks for exactly that, and passes.

## Finished (newest first)
- 2026-12-24 T001 Sean on the six demos: "All clear". The branch is merged into main (pull request 1, 7511725). Goal G1 is reached for what the repo holds now.
- 2026-12-23 W003 The repo follows IVSG template release v1.8, with a menu of six demos, an explanation file for each, tests for every function, and a new README. A fresh copy ran the whole menu with nothing installed (commit: see git log).
- 2026-12-23 W004 The planner's header lists all seven obstacle fields (in `fcn_AStar_definePolytopes`), has an example, and states the point-numbering rule, which the code now also checks.
- 2026-12-23 W002, B001 Fixed: a tie between the finish and a corner found later stopped the 2018 planner with an index error. Reproduced with the original file first; kept as test case 90001.
- 2026-12-23 W001 The planner finds every function it needs: AStar has its own small helpers (Q006 A). Moving to VGraph later is W007.
- 2026-12-23 W005 Answered REQ_BoundedAStar_W005 (read-only check of a draft plan to move functions between repos): this repo held none of the functions asked about and called none of them; a receipt was sent.
- 2026-12-23 Project set up from Claude_BrennanStarterKit (core, matlab).
