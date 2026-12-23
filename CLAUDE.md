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
Grid-free path planning with the A* algorithm, first started by Seth Tau in 2018 (from README.md). It holds one MATLAB function, `fcn_Astar_path_plan`, which finds the shortest route from a start point to a finish point around polygon obstacles ("polytopes"), using the obstacles' corner points instead of a grid (from fcn_Astar_path_plan.m:1-25). Who uses it, and whether it is still developed here: waiting on Sean (Q002).

## Start here
- State: `Documents/Claude/handoff.md`, `work_queue.md`, `decisions.md` (the kit's start-up hook, installed on each computer, shows Claude the top of the handoff and the open work at session start).
- Paths on this computer (where this repo is, Claude's work folder `Project_AStar`, git, MATLAB version): `CLAUDE.local.md`, one per computer, not committed. If it is missing, ask the user and create it from the kit's template.
- Design and reference docs: `Documents/Documentation_AStar_<topic>.md`.
- Using the Claude app instead of Claude Code: paste `Documents/Claude/claude_app_project_instructions.md` into the app project's instructions.

## Commands
- Demo: none in the repo (from `git ls-files`, 2026-12-23; W003).
- Test suite: none in the repo (from `git ls-files`, 2026-12-23; W003).
- Main call: `[cost,route] = fcn_Astar_path_plan(start,finish,polytopes,all_pts)` (from fcn_Astar_path_plan.m:1). It cannot run from this repo alone: four functions it calls are missing (W001).

## Layout (only what differs from the profile's standard)
- Repo root: the one function file, `fcn_Astar_path_plan.m`; there is no `Functions/` folder, demo script, test script or installer (from `git ls-files`, 2026-12-23).

## Conventions for this repo
- Units and coordinates: UNCONFIRMED. The code uses plain 2D x and y with straight-line distance and names no unit (from fcn_Astar_path_plan.m:9, :45).
- A point is one row of 5 numbers: x, y, point ID, obstacle ID, and 1 or 0 for the beginning or end of an obstacle (from fcn_Astar_path_plan.m:8-10).
- Point IDs must be row numbers: a point's ID is its row in `all_pts` (p rows), `start` has ID p+1 and `finish` p+2. The code relies on this; its header does not say so (from fcn_Astar_path_plan.m:45, :62, :68).

## Related repos
- Change requests to any repo go to the shared folder `%USERPROFILE%\Desktop\Claude\Requests\<that repo>\`, never into that repo (skill `change-requests`, KIT-D052).   <!-- kit line: update_repo_kit.ps1 keeps it current -->
- The repo that holds the four missing functions (listed under Gotchas): waiting on Sean (Q003).
- BoundedAStar: has sent this repo a change request (from the start-up hook's list, 2026-12-23; the request is not read yet). How the two repos divide the work: waiting on Sean (Q002).

## Glossary
- polytope: one polygon obstacle, a structure with fields `vertices`, `xv`, `yv`, `distances`, `mean`, `area` (from fcn_Astar_path_plan.m:15-24).
- shrunken polytopes: the form of obstacles the function expects; how they are shrunk is not in this repo (from fcn_Astar_path_plan.m:15).
- open set / closed set: point IDs still to be explored / already explored (from fcn_Astar_path_plan.m:38-39).
- cost: distance along the shortest path; `inf`, with an empty `route`, when no path is found (from fcn_Astar_path_plan.m:7, :35-36).

## Gotchas
- W001: four functions are called but not in this repo: `fcn_euclidean_point_to_point_distance`, `fcn_find_polytopes_near_the_line`, `fcn_find_clear_and_blocked_points`, `fcn_find_intersections` (from fcn_Astar_path_plan.m:45, :75, :79, :80). Not read.
- B001: a tie for the lowest cost may cause an index error or skip the finish check (from fcn_Astar_path_plan.m:52-68; read, not run).
- Files changed by running: no file-writing call in `fcn_Astar_path_plan.m`; the four missing functions are not read.
