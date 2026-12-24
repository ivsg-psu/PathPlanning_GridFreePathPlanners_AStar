# Style exceptions (approved by the repo owner; see matlab-ivsg-style §5)

| Rule | Path | Reason | Approved by | Date |
|---|---|---|---|---|
| MUST 1 names, MUST 3 function layout | Functions/fcn_Astar_path_plan.m and its test script | The planner's old name, kept so that older code still runs (Q007 A). It only calls the new function, so it has no options or fast mode of its own. Remove both files once nothing calls the old name | Sean Brennan | 2026-12-23 |
