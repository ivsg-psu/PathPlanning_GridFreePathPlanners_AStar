# Handoff — 2026-12-24 13:52 ET
Was doing: W010, done: obstacles whose own sides cross (B002) are now refused by fcn_AStar_definePolytopes. All 8 test scripts pass and all six demos play to the end.
Branch: claude/2026-12-24-test-gaps (3 commits after the release: release record, test gaps, B002). Not merged; keep adding to it.
Files touched (uncommitted): none once this commit is made
Running now: nothing
Next step: W011 and W012, two trials in scratch, on Sean's answer to Q015. When Sean says go for the move plan's step 3 (the A* functions), start W006, with W007 (the switch to VGraph) in the same batch (D006).
Merge requests (L001, Sean): send none unless a day has passed since the last merge (2026-12-24, about 3 AM), a release is about to happen, or at least 6 commits, better more than 10, are pending.
Open questions: Q015
Waiting on the user: the review of BoundedAStar's move plan (W006)
Gotchas found this session: run tests with run(testsuite(name)), not top to bottom (CLAUDE.md, Commands). The release check warns that fcn_Astar_path_plan lacks the _ASTAR_ flags: expected, it is an approved exception (style_exceptions.md). Hidden demo runs play in real time unless demoPanelsSessionSpeed is set.
Commit message ready: none
Context not carried over: the scripts that built and checked the demos are in Claude's work folder, scratch\ (claudeRun_*.m); the repo's own files are now the source, so do not rebuild from scratch\src. To play the demos without changing Images\, use claudeRun_playDemos, not claudeRun_demosA to C
