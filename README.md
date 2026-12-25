# PathPlanning_GridFreePathPlanners_AStar

<!--
The following template is based on:
Best-README-Template
Search for this, and you will find!
-->
<!-- PROJECT LOGO -->
<br />
<p align="center">

  <h2 align="center"> PathPlanning_GridFreePathPlanners_AStar
  </h2>

  <p align="center">
    The repo for grid-free path planning using the A-star algorithm, first started by Seth Tau (2018+)
    <br />
    <br />
    <a href="https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_AStar/tree/main/Documents">View Documents</a>
    ·
    <a href="https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_AStar/issues">Report Bug</a>
    ·
    <a href="https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_AStar/issues">Request Feature</a>
  </p>
</p>

IVSG template: README v1.1 (2026-12-12)

***

<!-- TABLE OF CONTENTS -->
<details open="open">
  <summary><h2 style="display: inline-block">Table of Contents</h2></summary>
  <ol>
    <li><a href="#about-the-project">About the Project</a></li>
    <li>
      <a href="#getting-started">Getting Started</a>
      <ul>
        <li><a href="#installation">Installation</a></li>
        <li><a href="#directories">Top-Level Directories</a></li>
        <li><a href="#dependencies">Dependencies</a></li>
      </ul>
    </li>
    <li><a href="#functions">Functions</a></li>
    <li><a href="#demos">Demos</a></li>
    <li>
      <a href="#usage">Usage</a>
      <ul>
        <li><a href="#general-usage">General Usage</a></li>
        <li><a href="#calling-convention">Calling Convention</a></li>
      </ul>
    </li>
    <li><a href="#license">License</a></li>
    <li><a href="#release-notes">Release notes</a></li>
    <li><a href="#contact">Contact</a></li>
  </ol>
</details>

***

<!-- ABOUT THE PROJECT -->
## About The Project

This repo finds the shortest route from a start point to a finish point around polygon obstacles, with the A* (A-star) algorithm. It is grid-free: the route goes in straight lines from obstacle corner to obstacle corner, not from cell to cell of a grid.

![Six grey obstacles, with the shortest route around them in blue and the points the search explored circled in orange](Images/fcn_AStar_planPathAroundPolytopes.png)

* It finds the shortest route, or says that there is none.
* It uses the lab's VGraph library to find what can be seen from where. The main script installs it on the first run, which needs the internet once.
* Any length unit works, if every input uses the same one. The demos use meters.
* The route touches the obstacles' corners. To keep a distance from them, make the obstacles bigger first.

How it works, and how it was checked: [Documents/Documentation_AStar_planner.md](Documents/Documentation_AStar_planner.md).

<a href="#pathplanning_gridfreepathplanners_astar">Back to top</a>

***

<!-- GETTING STARTED -->
## Getting Started

To get a local copy up and running follow these simple steps.

### Installation

1. Make sure to run MATLAB R2025b or later. The code requires at least R2021a, because the functions use arguments blocks with Name=Value optional inputs. It has been tested on R2025b only.

2. Clone the repo

   ```sh
   git clone https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_AStar
   ```

3. Run the main script in the root of the folder, script_demo_AStar.m. On the first run it downloads the libraries it needs from GitHub into a Utilities folder. It puts them and this repo's folders on the MATLAB path, for this session.

4. Confirm it works! If the code works, script_demo_AStar starts without errors, then opens a menu of demos in its own window. Click a demo (or type its number) to watch it: it plays as panels, with buttons along the bottom to step back and forward, pause, change speed, and close. Press Enter in the menu to run the next demo not yet shown; close the menu with its cross button or q.

<a href="#pathplanning_gridfreepathplanners_astar">Back to top</a>

***

<!-- STRUCTURE OF THE REPO -->
### Directories

The following are the top level directories within the repository:
<ul>
 <li>/DemoScripts folder: Demo scripts, named script_demo_AStar_&lt;topic&gt;, that show the functions at work, each as panels a reader can step through. The menu of script_demo_AStar runs them. Each has an explanation file, Documents/Documentation_AStar_DemoExplanation_&lt;topic&gt;.md.</li>
 <li>/Data folder: Holds no data the code needs, only README_DATA.md, and the demo menu's memory of which demos were shown (not part of the repo).</li>
 <li>/Documents folder: How the planner works, and an explanation of each demo.</li>
 <li>/Functions folder: All functions of the library, each named fcn_AStar_&lt;verbNoun&gt; and each with a test script named script_test_fcn_AStar_&lt;verbNoun&gt;. (One exception: fcn_Astar_path_plan, the planner's old name.)</li>
 <li>/Images folder: The images this README and the documents use. Rules: Images/README_IMAGES.md.</li>
 <li>/Installer folder: The IVSG installer function, which script_demo_AStar uses to install the libraries in dependencies.json.</li>
 <li>/Utilities folder: Made by the first run. It holds the installed libraries, and is not part of the repo.</li>
</ul>

<a href="#pathplanning_gridfreepathplanners_astar">Back to top</a>

***

### Dependencies

This repo uses one library directly, listed in dependencies.json. script_demo_AStar installs it, with the libraries it needs in turn and DebugTools, which holds the installer.

* [PathPlanning_GridFreePathPlanners_VGraph](https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_VGraph) - finds which points can see each other. fcn_AStar_findVisiblePoints calls it, and it is needed for every plan around obstacles. Release VGraph_v2026_12_24b or later.

<a href="#pathplanning_gridfreepathplanners_astar">Back to top</a>

***

<!-- FUNCTION DEFINITIONS -->
## Functions

Planning takes three calls: define the obstacles, number the points, plan.

```matlab
polytopes = fcn_AStar_definePolytopes({[4 -3; 8 -3; 8 6; 4 6]});
[allPoints, startPoint, finishPoint] = fcn_AStar_makePointsTable(polytopes, [0 0], [12 0]);
[cost, route] = fcn_AStar_planPathAroundPolytopes(startPoint, finishPoint, polytopes, allPoints, FigNum=1);
```

Here `cost` is 14, and the first two columns of `route` are the points (0,0), (4,-3), (8,-3) and (12,0).

#### fcn_AStar_definePolytopes

Makes the obstacle structure ("polytopes") from a list of the corners of each obstacle. An obstacle's own sides may touch but not cross.

#### fcn_AStar_makePointsTable

Numbers every obstacle corner, then the start and the finish, in the form the planner needs.

#### fcn_AStar_planPathAroundPolytopes

The planner. Returns the length of the shortest route and its points, or `Inf` and an empty route if there is none. HeuristicWeight=0 turns it into Dijkstra's method. A third output, searchHistory, records every step of the search.

#### fcn_AStar_findVisiblePoints

Finds which points can be reached from one point in a straight line without passing through an obstacle. The planner uses it at every step. The VGraph library does the calculation.

#### fcn_AStar_planPath

Plans on a graph made beforehand: which points can be reached from which, and what each leg costs. Use it for many routes on one map, for several finishes (it goes to the cheapest one), when a leg's cost is not its length, or when time is a coordinate. For one route around obstacles, fcn_AStar_planPathAroundPolytopes is simpler.

```matlab
points = [0 0; 3 4; 3 -1; 6 0];
visibilityGraph = [1 1 1 0; 1 1 0 1; 1 0 1 1; 0 1 1 1];
[costGraph, heuristicCosts] = fcn_AStar_generateCostGraph(points, 4);
[cost, routeIDs] = fcn_AStar_planPath(visibilityGraph, costGraph, heuristicCosts, 1, 4, Points=points, FigNum=1);
```

Here `routeIDs` is `[1 3 4]`: from point 1 to point 4, through point 3.

#### fcn_AStar_generateCostGraph

Makes the costs that fcn_AStar_planPath needs from the points' coordinates: by distance, by distance and time, or by time alone.

#### fcn_Astar_path_plan

The planner's name before 2026-12-23, deprecated. It still works: it calls fcn_AStar_planPathAroundPolytopes, and says once per MATLAB session that the name is old.

#### fcn_AStar_demoMenu, fcn_AStar_demoPanels, fcn_AStar_demoIcon

The demo menu, the player that steps through a demo's panels, and the icons on their buttons. Copied from the IVSG template.

<a href="#pathplanning_gridfreepathplanners_astar">Back to top</a>

***

## Demos

The menu of script_demo_AStar has eight demos. Each link explains one, panel by panel.

1. [Find the shortest route around obstacles](Documents/Documentation_AStar_DemoExplanation_shortestRoute.md)
2. [See which corners can be reached in a straight line](Documents/Documentation_AStar_DemoExplanation_visiblePoints.md)
3. [Watch the search spread to the finish](Documents/Documentation_AStar_DemoExplanation_searchSpread.md)
4. [Special cases: a clear line, and no way out](Documents/Documentation_AStar_DemoExplanation_specialCases.md)
5. [Two equal routes: which one is chosen](Documents/Documentation_AStar_DemoExplanation_equalRoutes.md)
6. [Why the heuristic helps: fewer points to explore](Documents/Documentation_AStar_DemoExplanation_heuristicHelps.md)
7. [One graph, several finishes: plan again as costs change](Documents/Documentation_AStar_DemoExplanation_readyGraph.md)
8. [Planning with time: wait for a gate, or go around](Documents/Documentation_AStar_DemoExplanation_planInTime.md)

<a href="#pathplanning_gridfreepathplanners_astar">Back to top</a>

***

## Usage

### General Usage

Each of the functions has an associated test script, using the convention

```matlab
script_test_fcn_fcnname
```

where fcnname is the function name as listed above. As well, each of the functions includes a well-documented header that explains inputs and outputs. These are supported by MATLAB's help style so that one can type:

```matlab
help fcn_fcnname
```

for any function to view function details.

<a href="#pathplanning_gridfreepathplanners_astar">Back to top</a>

***

### Calling Convention

Required inputs are given in order. Optional inputs are given as Name=Value pairs after the required inputs, in any order.

FigNum is always the last option: a figure number plots the result there. FigNum=-1 runs a function in fast mode: input checks, debugging, and plotting are skipped. Input checks can also be turned off for every function by setting two environment variables. script_demo_AStar sets the first one to "1" when it starts, so set these after running it:

```matlab
setenv("MATLABFLAG_ASTAR_FLAG_CHECK_INPUTS","0");
setenv("MATLABFLAG_ASTAR_FLAG_DO_DEBUG","0");
```

<a href="#pathplanning_gridfreepathplanners_astar">Back to top</a>

***

## License

Distributed under the MIT License. See `LICENSE` for more information.

<a href="#pathplanning_gridfreepathplanners_astar">Back to top</a>

***

## Release notes

Releases are listed newest first.

### AStar_2026_12_24c: Planning with time, and the VGraph library

A new demo shows planning around something that moves. What can be seen from where now comes from the lab's VGraph library, which the main script installs.

**What's new**

* **An eighth demo.** "Planning with time" has a gate that opens at a set time. `fcn_AStar_planPath` either waits for it or goes around the wall, whichever arrives first.

**Changed**

* **`fcn_AStar_findVisiblePoints` uses VGraph.** Its name, inputs and outputs are the same, and planning is faster.
* **A line stops at a corner it touches.** A point behind that corner, on the same line, does not count as visible any more. Shortest routes keep their length, but may list such a corner as one more point.

**How to update**

* Run `script_demo_AStar` once, with the internet on. It downloads VGraph and the libraries VGraph needs into the Utilities folder, in about half a minute.

**What may break**

* **The planner needs the VGraph library.** Without it on the MATLAB path, the planner stops with an error that says so. If another repo uses AStar, its installer adds VGraph by itself, from AStar's dependencies.json.
* **A route may cut a corner very slightly.** VGraph lets a line dip into an obstacle by up to 0.01% of the obstacle's size, so a route can be a little shorter than the exact one.

This release follows IVSG template release v1.8.

### AStar_2026_12_24b: Several finishes, and any costs

Plan on a graph made beforehand: to the best of several finishes, with any cost for each leg. There is still nothing to install.

**What's new**

* **A second planner, for ready-made graphs.** `fcn_AStar_planPath` takes which points can be reached from which, and what each leg costs. Use it for many routes on one map, for several finishes (it goes to the cheapest one), when a leg's cost is not its length, or when time is a coordinate.
* **The costs, made for you.** `fcn_AStar_generateCostGraph` makes them from the points' coordinates: by distance, by distance and time, or by time alone.
* **A seventh demo.** "One graph, several finishes" plans on one graph twice, before and after some of the ground becomes slow to cross.
* **More tests.** The first planner is now also tested on concave, touching, overlapping and larger maps. The new one is checked against MATLAB's own search on random graphs.

**Fixed**

* An obstacle whose own sides cross, like a bow tie, was accepted with a wrong area and center, and no route could turn where its sides cross. `fcn_AStar_definePolytopes` now stops with an error that names the two sides.

**Changed**

* The demos, and the plot of `fcn_AStar_findVisiblePoints`, use solid lines only.

**What may break**

* **Maps with a bow-tie obstacle now stop with an error.** List the obstacle's corners in order around it, or split it into two obstacles. Sides that only touch are still fine.

This release follows IVSG template release v1.8.

### AStar_2026_12_24: First release

The first release of the A* path planner: the shortest route around polygon obstacles, with nothing to install.

**What's new**

* **A planner that runs on its own.** The 2018 planner needed four functions that were never in this repo. It now needs only this repo and MATLAB.
* **Three calls to a route.** `fcn_AStar_definePolytopes` makes the obstacles from their corners, `fcn_AStar_makePointsTable` numbers the points, and `fcn_AStar_planPathAroundPolytopes` finds the shortest route.
* **What can be seen from here?** `fcn_AStar_findVisiblePoints` finds which points can be reached in a straight line.
* **Six demos.** `script_demo_AStar` opens a menu of them. Each plays as panels you can step through, and has an explanation in Documents.
* **See the search, or change it.** The planner's third output, `searchHistory`, records every step. `HeuristicWeight=0` turns A* into Dijkstra's method.
* **Tests for every function.** Route lengths are checked against MATLAB's own `shortestpath` on random maps.

**Fixed**

* The planner could stop with "Index in position 1 exceeds array bounds" when the finish and an obstacle corner tied for the lowest cost.

**What may break**

* **The planner has a new name.** `fcn_Astar_path_plan` is now `fcn_AStar_planPathAroundPolytopes`, with the same first four inputs. The old name still works, and says once per MATLAB session that it is deprecated.
* **Point numbers are now checked.** Each point's ID must be its row number, with the start and finish numbered after the last corner. The old planner relied on this without saying so. `fcn_AStar_makePointsTable` does it for you.

This repo follows IVSG template release v1.8.

<a href="#pathplanning_gridfreepathplanners_astar">Back to top</a>

***

<!-- CONTACT -->
## Contact

Sean Brennan - [sbrennan@psu.edu](mailto:sbrennan@psu.edu)

Project Link: [https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_AStar](https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_AStar)

<a href="#pathplanning_gridfreepathplanners_astar">Back to top</a>

***
