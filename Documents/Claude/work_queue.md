# Work queue: AStar   (updated 2026-12-24)
Next IDs: Q024 · S001 · W017 · D011 · T004 · B003 · L003 · R001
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
*As of: 2026-12-24 19:17*
*One card per open W- or T-item, ranked in the user's order (#1 first). Status is Now, Waiting, Paused, Blocked or Someday; Next by is the user's first name, Claude, or a repo. Fields and rules: skill session-handoff, cards.md.*

### #1 BoundedAStar uses AStar's functions instead of its own copies
*AStar's part is done: Sean published the release AStar_2026_12_24b on 2026-12-24, with two functions that replace BoundedAStar's four. BoundedAStar still uses its own, and was told in the request REQ_AStar_W006.*
- **Status:** Blocked
- **Goal:** G1
- **What:** BoundedAStar makes its old function names call AStar's new functions.
- **Why:** One home for A* code, so other repos do not keep their own copies.
- **How:** In BoundedAStar's own session, as step 3 of its move plan. The request holds the table of old and new calls.
- **Then:** Claude notes it in `Documents/Documentation_AStar_graphPlanner.md` and closes this card.
- **Next by:** Sean
- **Next:** In BoundedAStar's session, say go for step 3 of its move plan.
- **Sean's part:** Light: one go, there
- **Duration:** Sean 5 min
- **Can start:** now
- **Waits on:** Sean's go in BoundedAStar, then BoundedAStar's receipt
- **As of:** 2026-12-24 18:23
- **ID:** W006

### #2 AStar uses VGraph to find which points can see each other
*The switch is made on the work branch: `fcn_AStar_findVisiblePoints` asks the VGraph library now, and every test and demo passes against the VGraph copy on Sean's PC. Not checked yet: the first run on an empty folder, which downloads VGraph and its libraries.*
- **Status:** Blocked
- **Goal:** G2
- **What:** Check that the install works, then release.
- **Why:** One home for this code, so a fix is made once.
- **How:** In a fresh copy in a temporary folder, run `script_demo_AStar` as a new user would. It downloads from the lab's GitHub only.
- **Then:** Claude runs the release check and writes the notes; Sean merges and publishes.
- **Next by:** Sean
- **Next:** Answer Q023: may Claude do the downloads for this check?
- **Sean's part:** Light: one answer, then one merge and one release
- **Duration:** Claude 10 min, Sean 5 min
- **Can start:** now
- **Waits on:** Q023
- **As of:** 2026-12-24 19:15
- **ID:** W007

### #3 A demo shows planning with time, around something that moves
*Demo 8 is built on the work branch: a gate opens at a set time, and the route waits for it or goes around the wall. With it, every core capability has a demo.*
- **Status:** Now
- **Goal:** G1
- **What:** Get Sean's judgment on demo 8.
- **Why:** Goal G1 asks for a clear demonstration of each core capability.
- **How:** T003, in `Documents/Documentation_AStar_graphPlanner.md`, "Tests for the user".
- **Then:** Claude changes what Sean names, and it goes into the next release.
- **Next by:** Sean
- **Next:** Play demo 8 (T003).
- **Sean's part:** Light: play one demo
- **Duration:** Sean 2 min
- **Can start:** now
- **As of:** 2026-12-24 19:15
- **ID:** W016

### #4 BoundedAStar knows the faults found in the A* functions that will move here
*Running them on 2026-12-24 showed four faults, among them a search that never ends when there is no route. BoundedAStar confirmed three and repaired them on its own branch, on Sean's word, and brought its move plan up to date about AStar. The fourth, the early stop, waits for the move to AStar's functions.*
- **Status:** Waiting
- **Goal:** G1
- **What:** Hear that BoundedAStar's repairs are merged.
- **Why:** Its scripts can hang on a map without a route until then.
- **How:** BoundedAStar's session answers with a receipt in the shared requests folder.
- **Then:** Claude closes this card.
- **Next by:** Sean
- **Next:** Merge BoundedAStar's branch `claude/2026-12-23-b014-3d-demo`, when its session asks for it.
- **Sean's part:** Light: one merge, there
- **Duration:** Claude 1 min
- **Can start:** when BoundedAStar reports Done
- **Waits on:** the merge in BoundedAStar
- **As of:** 2026-12-24 19:17
- **ID:** W014

### #5 The demo player's test does not fail just because the computer is busy
*One test of the demo player, which is a copy from the Templates repo, wants 3 pictures in 0.3 s. It failed in 1 of 2 release checks on 2026-12-24, and in 3 of 20 repeats, mostly right after MATLAB started. Templates has taken the request REQ_AStar_W015 (its W054). Template release v1.9, already out, only changes how the player draws color bars, which no demo here uses, so both changes can come here together.*
- **Status:** Waiting
- **Goal:** G2
- **What:** Hear what Templates decides about its test case 20017, then copy its new version here.
- **Why:** A test that sometimes fails for no fault hides real ones, and it can stop a release check.
- **How:** Templates' session answers with a receipt in the shared requests folder. The copy here is not changed by hand.
- **Then:** Claude copies the new version at the next template update.
- **Next by:** Templates
- **Next:** Release a change, or say why not.
- **Sean's part:** Unattended: nothing here
- **Duration:** Claude 5 min
- **Can start:** when Templates reports Done
- **Waits on:** Templates
- **As of:** 2026-12-24 18:23
- **ID:** W015

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q023** (2026-12-24) May Claude download VGraph and its libraries from the lab's GitHub (ivsg-psu) into a temporary copy of AStar, to check the first run as a new user sees it? (A) *Recommended.* Yes; the copy goes on the delete-ready list afterwards. (B) No; Sean runs `script_demo_AStar` on the work branch, which installs into this repo's own `Utilities/`, and reports what it prints.

### Tests to run
*T-step ranges and the design file they are in.*
- T003: play demo 8, "Planning with time" (`Documents/Documentation_AStar_graphPlanner.md`, "Tests for the user")

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- (none)

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- L001 (Sean, 2026-12-24 13:46) "Do not send merge requests unless one of the following conditions applies. Either it's been a day since a merge has occurred, or there's about to be a release, or there's a significant number of commits that are pending, where significant is at least 6, but generally more than 10." → proposed layer: skill (git-workflow §1, "Merge or just commit?"). In force in this repo now.
- L002 (Sean, 2026-12-24 14:35) "Avoid dotted lines in demos." → proposed layer: skill (matlab-ivsg-style) and the demo rules in the Templates repo. In force in this repo now (CLAUDE.md, Conventions); dashed lines are taken to be meant too.

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*
- **W001**: BoundedAStar and VGraph answered REQ_AStar_W001 on 2026-12-23. Newer versions of the four missing helpers exist there, with the same argument order. BoundedAStar also reported that its own planner returned a route through obstacles in a test on 2026-12-22, cause unknown; AStar's test case 20005 checks for exactly that, and passes.

## Finished (newest first)
- 2026-12-24 W013 VGraph corrected the line through a touching obstacle, in its release VGraph_v2026_12_24b. Checked here on the same 150 maps: 0 routes through an obstacle, where it was 27.
- 2026-12-24 Second release published by Sean: AStar_2026_12_24b, a full release on main (pull request 3, 9a5fe73), identical to the tested branch. W006's AStar part is done with it.
- 2026-12-24 T002 Sean on demo 7: "very clear and well done", with one change: no dotted lines. Done in demos 1, 2, 5 and 7 and one function's plot.
- 2026-12-24 W012 (Sean, Q015 A) The four functions planned to move here were run. They agree with AStar's planner wherever there is a route; five faults were found. Design and question Q016: `Documents/Documentation_AStar_graphPlanner.md`.
- 2026-12-24 W011 (Sean, Q015 A) The planner was tried with VGraph: the same lengths on 750 maps in concave mode, and faster. In convex mode, 27 routes went through touching obstacles. Results: `Documents/Documentation_AStar_planner.md`, section 8.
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
