# Handoff — 2026-12-24 22:40 ET
Was doing: W015, the update from IVSG template release v1.8 to v1.10 (Templates_2026_12_24b). Done: the demo player and its test script are copied again, all 228 test sections pass, all eight demos play. The last release is AStar_2026_12_24c (ada1e23).
Branch: claude/2026-12-24-after-third-release, pushed. Not merged; keep adding to it.
Files touched (uncommitted): none once this commit is made
Running now: nothing
Next step: nothing Claude can start here. BoundedAStar reported Done for W006 and it is checked and noted; when Sean has merged its branch claude/2026-12-24-astar-release there, close the card and take "waits for its merge" out of Documents/Documentation_AStar_graphPlanner.md (Status line and section 6). The template update goes out with the next release; its notes are in progress in script_demo_AStar.m.
Requests: REQ_AStar_W006 is done in BoundedAStar (its W022), waiting for the merge there; REQ_AStar_W015 (Templates) is done and closed
Merge requests (L001, Sean): send none unless a day has passed since the last merge (2026-12-24, about 9:10 PM), a release is about to happen, or at least 6 commits, better more than 10, are pending.
Open questions: none
Waiting on the user: the merge in BoundedAStar (W006)
Gotchas found this session: script_demo_AStar downloads libraries if Utilities/ lacks them, so hidden runs in the repo put the folders on the path instead; the release check without downloads is scratch\claudeRun_releaseCheckC.m. The next template update can start from scratch\claudeRun_updateTemplate.m, which also lists what differs from the template. gh works only for read-only checks of this repo, without --repo (kit rule W113). Test copies go in the work folder's scratch\, never in the Windows temp folder: what the Claude app makes there, only the app sees, so Sean cannot delete it.
Commit message ready: none
Context not carried over: the repo's own files are the source, so do not rebuild from scratch\src
