# AStar   (project code ASTAR)
<!-- Kit v0.9 (DRAFT), roles per KIT-D029. Made from Claude_BrennanStarterKit profiles: core, matlab on 2026-12-23. Filled in from the repo by skill bc-setup, 2026-12-23. Keep under ~100 lines: this file loads in every session in this repo. -->

**Owner: Sean Brennan (sbrennan@psu.edu)**   <!-- The repo owner (KIT-D029): reviews and merges into main (in branch mode Claude makes its own claude/ branches, KIT-D053; in owner-commits mode the owner makes them), approves exceptions, deletions and copies between repos. Skills say "the repo owner" and mean this person. -->

**Session marker: ⭐ AStar**   <!-- One icon per project, from the list in the kit README; no two projects share one (KIT-D022). Every message starts with it, then the time. A second session on this project at the same time adds its role: ⭐ AStar·UI. -->

**This file and `Documents/Claude/` are this project's rules and record.** Nothing else holds project rules (no copies in a Claude app project, no stray how-we-work files). If another document disagrees with this one, say so to the user.

## Never open   <!-- KIT-D042. Files and folders Claude must never read, search, copy or check, even when asked indirectly. Each line here ALSO gets deny rules in .claude/settings.json, so Claude Code enforces it: "Read(/<path>)", "Edit(/<path>)" and "Bash(*<distinctive part of the name>*)" (a single leading / means "from the repo root"; use /<folder>/** for a whole folder). Never "//C:/...": with the colon it matches nothing (sandbox test 2026-12-07). The Read rule stops Claude's file tools and cat; only the Bash rule stops Windows type and Get-Content; the rule in the global CLAUDE.md covers everything else (scripts, MATLAB, wildcard names). Delete this section only if the repo has no such files. -->
- (none: Sean Brennan, 2026-12-23)

## Git
- GitHub: ivsg-psu/PathPlanning_GridFreePathPlanners_AStar
- **Git mode: branch mode**   <!-- "branch mode" (default: Claude commits and pushes only claude/… branches; the repo owner merges into main) or "owner commits" (opt-out: Claude never commits). The two modes differ in .claude/settings.json. To switch modes, the repo owner runs the kit's update_repo_kit.ps1 -GitMode branch (or owner): it changes this line and the settings together, keeping the repo's own rules. Details: skill git-workflow. -->
- File sizes: under 20 MB may be committed; over 20 MB goes to `LargeData/` (never committed) unless the repo owner approves an exception, recorded in `Documents/Claude/style_exceptions.md` (KIT-D030). (GitHub warns at 50 MB and refuses 100 MB.) `LargeData/` is backed up by the repo owner, by hand: no LargeData/ yet; Claude reminds them after major data changes and weekly.

## Purpose
Grid-free path planning with the A* algorithm, first started by Seth Tau in 2018. It finds the shortest route from a start point to a finish point around polygon obstacles ("polytopes"), from obstacle corner to obstacle corner instead of over a grid. It is still developed: AStar is the home for plain A* functions, including those that will move here from BoundedAStar (D002). How the planner works: `Documents/Documentation_AStar_planner.md`.

## Start here
- State: `Documents/Claude/handoff.md`, `work_queue.md`, `decisions.md` (the kit's start-up hook, installed on each computer, shows Claude the top of the handoff and the open work at session start).
- Paths on this computer (where this repo is, Claude's work folder `Project_AStar`, git, MATLAB version): `CLAUDE.local.md`, one per computer, not committed. If it is missing, ask the user and create it from the kit's template.
- Design and reference docs: `Documents/Documentation_AStar_<topic>.md`.
- Using the Claude app instead of Claude Code: paste `Documents/Claude/claude_app_project_instructions.md` into the app project's instructions.

## Commands
- Demo: `script_demo_AStar` in the repo root; it opens a menu of eight demos. Under `matlab -batch` the menu is skipped, unless `MATLABFLAG_ASTAR_DEMO_MENU_RESPONSES` holds answers, such as `1|2|q`.
- Test suite: every `Functions/script_test_fcn_*.m`, with `Functions/` and VGraph's `Functions/` on the path (the local VGraph copy will do), each run with `run(testsuite('<script name>'))`. That runs every section on its own, as the release check does; running a script top to bottom hides a section that uses another one's variables (found 2026-12-24). All 10 take about 90 s one after another, 45 s of it `demoPanels`: run that one on its own, beside the others. Its case 20017 is timed by the clock and may fail in a MATLAB that has just started or on a busy computer (W015): repeat it before looking for a fault. Before a release, run the release check with nothing beside it.
- Hidden demo runs play in real time. `setappdata(groot,'demoPanelsSessionSpeed',1000)` first draws every step with almost no pause.

## Layout (only what differs from the profile's standard)
- IVSG template release v1.8 (2026-12-23), with no differences. The one exception to its rules, the planner's old name, is in `Documents/Claude/style_exceptions.md`.

## Single sources ("one list in one place")
- The demos in the menu: `demoList` in `script_demo_AStar.m`, marked EDIT HERE.

## Conventions for this repo
- Units and coordinates: any length unit, the same one for every input; demos in meters, x to the right and y up (Q010).
- A point is one row of 5 numbers: x, y, point ID, obstacle ID (-1 for the start and finish), and 1 for an obstacle's first or last corner, else 0.
- Point IDs must be row numbers: corners 1 to P, the start P+1, the finish P+2. `fcn_AStar_makePointsTable` makes them; the planner checks them.
- No dotted or dashed lines in demos and plots (Sean, L002): tell lines apart by width and color, the main one thick, the others thin and pale.
- One library, VGraph (`dependencies.json`), called in one place: `fcn_AStar_findVisiblePoints`. Other new code uses MATLAB only.

## Related repos
- Change requests to any repo go to the shared folder `%USERPROFILE%\Desktop\Claude\Requests\<that repo>\`, never into that repo (skill `change-requests`, KIT-D052).   <!-- kit line: update_repo_kit.ps1 keeps it current -->
- BoundedAStar: `fcn_AStar_planPath` and `fcn_AStar_generateCostGraph` replace four of its functions; it does not call them yet (W006). Read only from here.
- VGraph: `fcn_AStar_findVisiblePoints` calls its `fcn_VGraph_clearAndBlockedPoints`, in concave mode. Read only from here.
- Templates (Errata_MATLAB_Templates): the layout, the demo menu, panels and icons, and the bootstrap come from it. Fix those there, not here. Read only from here.

## Glossary
- polytope: one polygon obstacle, a structure with fields `vertices`, `xv`, `yv`, `distances`, `mean`, `area`, `max_radius`.
- visible: reachable in a straight line that does not pass through the inside of an obstacle. It may run along a side and end at a corner, but not go on past a corner it touches.
- open / closed points: found and waiting to be explored / already explored.
- cost: the length of the shortest route; `Inf`, with an empty `route`, when there is none.

## Gotchas
- `fcn_Astar_...` (lower-case s) is only the planner's old name; everything else is `fcn_AStar_...`.
- Two obstacles that only touch leave a zero-width gap a route can use: let walls overlap.
- VGraph lets a line dip into an obstacle by up to 0.01% of its size, so a route can be a little shorter than the exact one (test case 20008 of `fcn_AStar_findVisiblePoints`).
- `script_demo_AStar` downloads libraries if `Utilities/` lacks them. In hidden runs, put the folders on the path instead of running it.
- Files changed by running: the main demo writes `Data/answersSoFar_AStar_demo.mat` and `Utilities/` (both git-ignored), and the installer may update itself in `Installer/`.
