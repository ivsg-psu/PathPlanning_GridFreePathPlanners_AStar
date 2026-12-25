# Handoff — 2026-12-24 22:46 ET
Was doing: nothing in progress. There are no open cards. The last work was W015 (update to IVSG template release v1.10; 228 test sections pass, all eight demos play) and W006 (BoundedAStar's old names call AStar's graph planner), both closed.
Last release: AStar_2026_12_24c, on main as ada1e23
Branch: claude/2026-12-24-after-third-release, pushed, 6 commits after that release, not merged. Keep adding to it. If it has been merged since, start a new one from origin/main.
Files touched (uncommitted): none once this commit is made
Running now: nothing
Next step: ask Sean what comes next. Ready whenever Sean wants it: a release with the template update. For it, move the "(new release, in progress)" entry of script_demo_AStar.m into README.md, run scratch\claudeRun_releaseCheckC.m with nothing beside it, then give the merge box (next number MRG6) and the release notes.
Requests: none open, sent or received
Merge requests (L001, Sean): send none unless a day has passed since the last merge (2026-12-24, about 9:10 PM), a release is about to happen, or at least 6 commits, better more than 10, are pending.
Open questions: none
Waiting on the user: nothing
Gotchas found this session:
- A card here is not held open for another repo's merge once its change is confirmed here (L003).
- script_demo_AStar downloads libraries if Utilities/ lacks them, and downloads need Sean's OK. Hidden runs put the folders on the path instead: scratch\claudeRun_testAllCore.m (nine test scripts), claudeRun_testOthersC.m (the demo player's) and claudeRun_playDemos.m.
- The next template update can start from scratch\claudeRun_updateTemplate.m, which also lists what differs from the template.
- gh works only for read-only checks of this repo, without --repo (kit rule W113).
- Test copies go in the work folder's scratch\, never in the Windows temp folder: what the Claude app makes there, only the app sees, so Sean cannot delete it.
Commit message ready: none
Context not carried over: none. The repo's own files are the source, so do not rebuild from scratch\src. "scratch\" is in Claude's work folder, named in CLAUDE.local.md.
