# Decisions: AStar
<!-- Kit v0.9. Append-only: add entries at the bottom; never edit an old one. To change a decision, add a new entry that says "supersedes D###". Decisions in the words of the person who made them. -->

## Entry format

```
## D### · YYYY-MM-DD HH:MM ET · <who decided>
<What was decided.>  ← <Q-ID or S-ID it answers, if any>
Why: <reason>
Affects: <W-IDs, files, skills>
```

---

## D001 · 2026-12-23 · Sean Brennan (sbrennan@psu.edu)
Set up this repo from Claude_BrennanStarterKit with profiles core, matlab.
Why: uniform behavior across projects.
Affects: CLAUDE.md, .claude/, Documents/Claude/.

## D002 · 2026-12-23 about 00:43 ET · Sean Brennan
"Still developed" (option A): AStar becomes the home for plain A* functions that move out of BoundedAStar, and gets a demo, tests and the current template.  ← Q002 (asked by the Kit as its Q301)
Source: relayed by the Kit's session at 00:59; Sean clicked the answer in the Kit's chat, not here. The quoted words are the option's label; the rest is the Kit's wording.
Limits, from the same message: no template work and no functions received yet; BoundedAStar's move plan is a draft, and Sean has its first step on hold. The goals (Q001) are not confirmed.
Why: not stated.
Affects: W003, W006, CLAUDE.md (Purpose, Related repos).

## D003 · 2026-12-23 05:08 ET · Sean Brennan
"Please use unattended mode prepare demo menu, demo items, documentation, README updates, and card updates. As well, please make sure repo format is matched to latest template".
This is the go-ahead for W003. It also confirms D002 in this repo's own chat.
Affects: W001-W004, the whole repo.

## D004 · 2026-12-23, between 05:09 and 05:19 ET · Sean Brennan
Answers to Claude's questions before the unattended work:
- Goals: "For G1, add condition that it is done when a clear demonstration of each core capability exists within the demo menu."  ← Q001 (G2 was shown with it and not objected to)
- Reading Templates, VGraph and BoundedAStar, read only: yes.  ← Q004 A
- Downloads: "All the repos are already local. Just ask for folders of the ones you need now."  ← Q005 (so: no downloads)
- The missing helper functions: "A for now, but add W item to move to B when VGraph is ready": small functions of AStar's own now, VGraph as a library later.  ← Q006
- The planner becomes `fcn_AStar_planPathAroundPolytopes`; the old name stays as a short function that calls it and says it is deprecated.  ← Q007 A
- Demos: the basic one, the search spreading, special cases, two equal routes, why the heuristic helps.  ← Q008
- The planner's logic: fix all three problems found (ties, the unused result, the oversized table).  ← Q009 A
- Units: any length unit, the same one throughout; examples in meters.  ← Q010 A
- Branch: the kit's branch, one merge.  ← Q011 A
- Finish: commit, push, and prepare a merge request; nothing goes onto main.  ← Q012 A
Affects: W001-W004, W007, CLAUDE.md, README.md, `style_exceptions.md` (the old name).

## D005 · 2026-12-24 02:57 ET · Sean Brennan
"Prepare release": AStar gets its first release now, AStar_2026_12_24, before the functions from BoundedAStar move in. Reading the local DebugTools, read only, was granted for the release check.
Affects: W008, README.md ("Release notes"), script_demo_AStar.m.

## D006 · 2026-12-24, about 03:09 ET · Sean Brennan
- The switch to the VGraph library waits for W006, so that users see one change, not two.  ← Q013 A
- Claude closes the planner's test gaps now, unattended.  ← Q014 A
Affects: W007, W009.

## D007 · 2026-12-24 14:07 ET · Sean Brennan
"A: merge into two": BoundedAStar's four A* functions arrive in AStar as two. One graph planner, `fcn_AStar_planPath`, takes one or several finishes, with or without time; the other makes the cost graph, `fcn_AStar_generateCostGraph`. The phantom goal does not come.  ← Q016 A
Accepted with it: some answers change where the old functions missed the cheapest route.
This settles the design only. It does not approve BoundedAStar's move plan.
Affects: W006, `Documents/Documentation_AStar_graphPlanner.md`.

## D008 · 2026-12-24, between 14:08 and 14:22 ET · Sean Brennan
"Yes, those two (Recommended)": Claude builds `fcn_AStar_planPath` and `fcn_AStar_generateCostGraph` in AStar now, with tests and a demo, before Sean has reviewed BoundedAStar's whole move plan.  ← Q017 A
As the option said, the switch to VGraph (W007) stays a separate step. This supersedes the first line of D006, that the two are done together.
Affects: W006, W007.

## D009 · 2026-12-24 14:53 ET · Sean Brennan
"Prepare release": the second release, AStar_2026_12_24b, with the planner for ready-made graphs, demo 7, the check on obstacles whose sides cross, and solid lines in the demos.  ← Q020
Affects: W006, README.md ("Release notes"), script_demo_AStar.m.

## D010 · 2026-12-24, about 18:23 ET · Sean Brennan
- "Switch now (Recommended)": AStar uses the VGraph library for visibility now. Known when chosen: a user's first run then downloads VGraph and the libraries it lists, and VGraph lets a line dip into an obstacle by up to 0.01% of its size.  ← Q021 A
- "Yes, build it (Recommended)": a demo that plans with time.  ← Q022 A
Affects: W007, W016.

## D011 · 2026-12-24 20:35 ET · Sean Brennan
"Yes, download": Claude may download VGraph and its libraries from the lab's GitHub (ivsg-psu) into a temporary copy of AStar, to check the first run. For that check only; other downloads still need an OK.  ← Q023 A
Affects: W007.
