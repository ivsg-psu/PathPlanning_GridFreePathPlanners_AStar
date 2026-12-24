function [cost, route] = fcn_Astar_path_plan(start, finish, polytopes, all_pts)
% fcn_Astar_path_plan
% DEPRECATED: use fcn_AStar_planPathAroundPolytopes. This is the planner's
% old name, kept so that code written before 2026_12_23 still runs. It
% calls the new function with the same four inputs, and says once per
% MATLAB session that the name is old.
%
% FORMAT:
%
%       [cost, route] = fcn_Astar_path_plan(start, finish, polytopes, all_pts)
%
% INPUTS:
%
%      start, finish, polytopes, all_pts: the first four inputs of
%      fcn_AStar_planPathAroundPolytopes, in the same order
%
% OUTPUTS:
%
%      cost, route: the first two outputs of
%      fcn_AStar_planPathAroundPolytopes
%
% DEPENDENCIES:
%
%      fcn_AStar_planPathAroundPolytopes (this repo)
%
% EXAMPLES:
%
%       See the script:
%       script_test_fcn_Astar_path_plan for a full
%       test suite.
%
% This function was written on 2018_06_13 by Seth Tau. Since 2026_12_23 it
% only calls the new function (S. Brennan, drafted with Claude)
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16). It keeps its old name and old
% positional form on purpose (Documents/Claude/style_exceptions.md), so it
% has no options, no fast mode and no plot of its own.

% REVISION HISTORY:
%
% 2018_06_13 by Seth Tau
% - wrote the code
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - The planner is now fcn_AStar_planPathAroundPolytopes, where its history
%   % continues. This file only calls it, and warns that the name is old

% TO-DO:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Remove this file once nothing calls the old name

% Say it once per session, so a loop is not slowed or flooded
persistent flag_has_warned
if isempty(flag_has_warned)
    warning('AStar:path_plan:deprecated', ...
        'fcn_Astar_path_plan is deprecated. Please call fcn_AStar_planPathAroundPolytopes, with the same four inputs.');
    flag_has_warned = true;
end

[cost, route] = fcn_AStar_planPathAroundPolytopes(start, finish, polytopes, all_pts);

end % Ends main function
