function [cost,route] = fcn_Astar_path_plan(start,finish,polytopes,all_pts)
% FCN_ASTAR_PATH_PLAN performs basic Astar path planning algorithm from
% start to finish around polytopes using all_pts
%
% [COST,ROUTE]=FCN_ASTAR_PATH_PLAN(START,FINISH,POLYTOPES,ALL_PTS)
% returns:
% COST: distance along the shortest path
% ROUTE: m-by-5 matrix of route points with information for each point
% [x-coordinate, y-coordinate, point id, obstace id, 
%       begginning or end of an obstacle set (1 or 0)]
%
% with inputs:
% START: 1-by-5 vector with the same info as route for the starting point
% FINISH: same as start for the finish point
% POLYTOPES: a 1-by-n seven field structure of shrunken polytopes, 
% where n <= number of polytopes with fields:
%   vertices: a m+1-by-2 matrix of xy points with row1 = rowm+1, where m is
%     the number of the individual polytope vertices
%   xv: a 1-by-m vector of vertice x-coordinates
%   yv: a 1-by-m vector of vertice y-coordinates
%   distances: a 1-by-m vector of perimeter distances from one point to the
%     next point, distances(i) = distance from vertices(i) to vertices(i+1)
%   mean: centroid xy coordinate of the polytope
%   area: area of the polytope
% ALL_PTS: p-by-5 matrix of all the points except start and finish
%
% Examples:
%
%
% This function was written on 2018_06_13 by Seth Tau
% Questions or comments? sat5340@psu.edu 
%

% starting variable values
cost = inf;
route = [];

closed_set = []; % no completed points
open_set = start(3); % point id
parent = ones(size(all_pts,1)+2)*NaN; % no known parents
parent(start(3)) = 0; % set start point with 0 as parent
cost_in = parent*Inf; % cost to reach point from start, all start at infinity
cost_in(start(3)) = 0; % cost from start to start is zero
% find straight line cost from each point to finish
heuristic_costs = fcn_euclidean_point_to_point_distance([all_pts(:,1:2); start(1:2); finish(1:2)],ones(size(all_pts,1)+2,1)*finish(1:2));
cost_tot = cost_in; % total cost, heuristic_cost is used as cost out until real cost found, start all at infinity
cost_tot(start(3)) = cost_in(start(3))+heuristic_costs(start(3)); % guess of cost to reach finish

while ~isempty(open_set) % continue until open set is empty
    open_cost_guesses = cost_tot(open_set); % find the costs guesses for the open set
    lowest_guess = min(open_cost_guesses); % find the lowest guess
    low_index = find(open_cost_guesses == lowest_guess); % find the index of the guess with the lowest cost
    % make the lowest cost point the current point
    if open_set(low_index) == start(3)
        cur_pt = start;
    elseif open_set(low_index) == finish(3)
        cur_pt = finish;
        cost = cost_tot(finish(3));
        route = finish;
        ind = parent(finish(3));
        while ind ~= start(3)
            route = [all_pts(ind,:); route];
            ind = parent(all_pts(ind,3));
        end
        route = [start; route];
        break
    else
        cur_pt = all_pts(open_set(low_index(1)),:);
    end
   
    open_set(low_index(1)) = []; % remove cur_pt from open set
    closed_set = [closed_set; cur_pt(3)]; % add cur_pt to closed set
    
    % find polytopes that could be intersected
    close_polytopes  = fcn_find_polytopes_near_the_line(cur_pt,finish,polytopes);
    
    % find if finish is blocked and any intersection data
    if ~isempty(close_polytopes) % if there's close obstacles
        [~,blocked_pts,D,di,~,num_int,xiP,yiP,xiQ,yiQ,xjP,yjP] = fcn_find_clear_and_blocked_points(close_polytopes,cur_pt,finish);
        xings = fcn_find_intersections(xiP,yiP,xiQ,yiQ,xjP,yjP,D,di,num_int,close_polytopes);
    else % no close obstacles
        blocked_pts = []; % no blocked points
    end

    % Check which case this is (intersection or not)
    if isempty(blocked_pts) % CASE 1: No intersections
        tentative_cost = cost_in(cur_pt(3)) + fcn_euclidean_point_to_point_distance(cur_pt(1:2),finish(1:2)); % cost to reach current + cost to reach finish
        % go directly to finish
        if isempty(find(open_set==finish(3),1)) % not already in open set
            open_set = [open_set; finish(3)];
            parent(finish(3)) = cur_pt(3);
            cost_in(finish(3)) = tentative_cost;
            cost_tot(finish(3)) = tentative_cost+heuristic_costs(finish(3));
        elseif tentative_cost < cost_in(finish(3))
            parent(finish(3)) = cur_pt(3);
            cost_in(finish(3)) = tentative_cost;
            cost_tot(finish(3)) = tentative_cost+heuristic_costs(finish(3));
        end
         
    else % CASE 2: Intersections occur
        
        % find neighboring visible points
        neighbor_pts = fcn_find_clear_and_blocked_points(polytopes,cur_pt,[all_pts; finish]);
        
        if ~isempty(neighbor_pts) % visible points from this point exist
            for neighbor = neighbor_pts(:,3)' % check each neighbor
                if isempty(find(closed_set==neighbor,1)) % not already in the closed set
                    tentative_cost = cost_in(cur_pt(3)) + fcn_euclidean_point_to_point_distance(cur_pt(1:2),all_pts(neighbor,1:2)); % cost to reach current + cost to reach neighbor
                    % check if already found or not
                    if isempty(find(open_set==neighbor,1)) % not already in the open set
                        open_set = [open_set; neighbor]; % put into open set
                        parent(neighbor) = cur_pt(3); % put cur_pt as parent
                        cost_in(neighbor) = tentative_cost; % use tentative_cost as the cost in
                        cost_tot(neighbor) = tentative_cost+heuristic_costs(neighbor); % add heuristic to cost_in
                    elseif tentative_cost < cost_in(neighbor) % in open set but this cost is lower
                        parent(neighbor) = cur_pt(3);
                        cost_in(neighbor) = tentative_cost;
                        cost_tot(neighbor) = tentative_cost+heuristic_costs(neighbor);
                    end
                end
            end
        end  
    end
end