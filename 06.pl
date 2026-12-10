:- use_module(dcgs/dutils).
:- use_module(library(dcgs)).
:- use_module(library(iso_ext)).
:- use_module(library(lists)).
:- use_module(library(pio)).
:- use_module(library(ordsets)).
:- use_module(library(debug)).
:- use_module(library(ugraphs)).
:- use_module(library(format)).

numbers([]) --> "\n"; eos; "\r\n".
numbers(Ns) -->
    ",",
    numbers(Ns).
numbers([N|Ns]) -->
    number(N),
    numbers(Ns).

parse([]) --> eos.
parse([Orig-Dest|Rest]) -->
    number(Orig),
    "-",
    numbers(Dest0),
    { sort(Dest0, Dest) },
    parse(Rest).

% ----------------------------------------------------------------

has_n_edges(Graph, N, V) :-
    member(V-E, Graph),
    length(E, N).

solve1([V-[]], V).
solve1(Graph0, Sol) :-
    findall(V, has_n_edges(Graph0, 3, V), Sides),
    findall(V, has_n_edges(Graph0, 2, V), Corners),
    del_vertices(Graph0, Sides, Graph1),
    del_vertices(Graph1, Corners, Graph2),
    solve1(Graph2, Sol).

part1(F, Sol) :-
    phrase_from_file(parse(Graph0), F),
    sort(Graph0, Graph1),
    transpose_ugraph(Graph1, Graph2),
    ugraph_union(Graph1, Graph2, Graph),
    solve1(Graph, Sol).

% ----------------------------------------------------------------

distance(X, G, I, N) :-
    distance(X, G, I, 0, N).
distance(I, _, I, N, N).
distance(X, G, I, N, M) :-
    neighbours(X, G, [Y]),
    N1 #= N + 1,
    distance(Y, G, I, N1, M).

intersection(DimA-DimB, A, B, Intersection) :-
    reachable(A, DimA, ReachableA),
    reachable(B, DimB, ReachableB),
    ord_intersect(ReachableA, ReachableB, [Intersection]).

% orient DimA and DimB such that they are pointing to the Intersection
orient_to_intersect(DimA-DimB, A, B, Intersection, DimA1-DimB1, F) :-
    intersection(DimA-DimB, A, B, Intersection),
    DimA1 = DimA,
    DimB1 = DimB,
    F = (+)-(+);
    transpose_ugraph(DimA, DimA1),
    intersection(DimA1-DimB, A, B, Intersection),
    DimB1 = DimB,
    F = (-)-(+);
    transpose_ugraph(DimB, DimB1),
    intersection(DimA-DimB1, A, B, Intersection),
    DimA1 = DimA,
    F = (+)-(-);
    transpose_ugraph(DimA, DimA1),
    transpose_ugraph(DimB, DimB1),
    intersection(DimA1-DimB1, A, B, Intersection),
    F = (-)-(-).

identify_dimensions(DimA-DimB, Dx, A, Intersection, DimX-DimY) :-
    distance(A, DimA, Intersection, Dx) ->
    % Correct order of graphs, DimA is the first coordinate
    DimX = DimA,
    DimY = DimB;
    % Inverse order of graphs, DimA is the second coordinate
    DimX = DimB,
    DimY = DimA.

% Knowing whether going from A or B we are decreasing or increasing,
% we can know if the graph is increasing or decreasing
orient_graph(Dim, Xa-Xb, A, B, Sign) :-
    distance(A, Dim, B, N),
    (
        N #= Xb - Xa, Sign = (+);
        N #= Xa - Xb, Sign = (-)
    ).

solve2(DimA-DimB, [A-Xa-Ya, B-Xb-Yb|_], Target, Sol) :-
    % First orient DimA and DimB to point to OrientingIntersection
    orient_to_intersect(DimA-DimB, A, B, OrientingIntersection, DimA1-DimB1, _), !,
    abs(Xb - Xa) #= Dx,
    % identify which is X and which is Y
    identify_dimensions(DimA1-DimB1, Dx, A, OrientingIntersection, DimX-DimY),
    (
        orient_graph(DimX, Xa-Xb, A, OrientingIntersection, SignX),
        orient_graph(DimY, Yb-Ya, B, OrientingIntersection, SignY);

        orient_graph(DimX, Xb-Xa, B, OrientingIntersection, SignX),
        orient_graph(DimY, Ya-Yb, A, OrientingIntersection, SignY)
    ),
    orient_to_intersect(DimX-DimY, A, Target, RealIntersection, DimX1-DimY1, S1-S2),
    distance(A, DimX1, RealIntersection, DistX),
    distance(Target, DimY1, RealIntersection, DistY),
    Mx =.. [SignX, 0, DistX],
    Nx =.. [S1, 0, Mx],
    My =.. [SignY, 0, DistY],
    Ny =.. [S2, 0, My],
    X #= Xa + Nx,
    Y #= Ya - Ny,
    phrase(format_("~d,~d", [X, Y]), Sol).

% ------------------------------------------------------------------------------

build_graph(F, Graph) :-
    phrase_from_file(parse(Graph0), F),
    sort(Graph0, Graph1),
    transpose_ugraph(Graph1, Graph2),
    ugraph_union(Graph1, Graph2, Graph).

% ------------------------------------------------------------------------------
% build 2 one-dimension graphs

build_dimensions([Corner-[]], [Corner|_], DimX-DimY, DimX1-DimY1) :- % only one point left, done
    vertices_edges_to_ugraph([], DimX, DimX1),
    vertices_edges_to_ugraph([], DimY, DimY1).
build_dimensions(G0, [Corner|Prio], DimX-DimY, Sol) :-
    % extract the next corner
    %
    % Corner -- E1
    %   |       |
    %  E2   --  E3
    member(Corner-[E1, E2], G0),
    del_vertices(G0, [Corner], G00),
    % queue future corners
    append(Prio, [E1, E2], Prio1),
    % find 4th point
    neighbours(E1, G00, E11),
    neighbours(E2, G00, E22),
    ord_intersection([E11, E22], [E3]),
    % except in the first initial point, always there will be one of
    % the sides in one of the graphs.
    %
    % append new found edges to whichever subgraph they fit
    ( member(Corner-E1, DimX) ->
      ord_add_element(DimX, E2-E3, DimX2),
      ord_add_element(DimY, Corner-E2, DimY1),
      ord_add_element(DimY1, E1-E3, DimY2);

      member(Corner-E2, DimX) ->
      ord_add_element(DimX, E1-E3, DimX2),
      ord_add_element(DimY, Corner-E1, DimY1),
      ord_add_element(DimY1, E2-E3, DimY2);

      member(Corner-E1, DimY) ->
      ord_add_element(DimY, E2-E3, DimY2),
      ord_add_element(DimX, Corner-E2, DimX1),
      ord_add_element(DimX1, E1-E3, DimX2);

      member(Corner-E2, DimY) ->
      ord_add_element(DimY, E1-E3, DimY2),
      ord_add_element(DimX, Corner-E1, DimX1),
      ord_add_element(DimX1, E2-E3, DimX2);

      DimY = [], DimX = [],
      sort([Corner-E2, E1-E3], DimY2),
      sort([Corner-E1, E2-E3], DimX2)
    ),
    build_dimensions(G00, Prio1, DimX2-DimY2, Sol).
build_dimensions(G0, [Corner|Prio], Dimensions, Sol) :-
    % a lone side point, just ignore it but queue the next point
    member(Corner-[X], G0),
    del_vertices(G0, [Corner], G1),
    append(Prio, [X], Prio1),
    build_dimensions(G1, Prio1, Dimensions, Sol).
build_dimensions(G0, [Corner|Prio], Dimensions, Sol) :-
    % point is gone already, ignore
    \+ member(Corner-_, G0),
    build_dimensions(G0, Prio, Dimensions, Sol).

% ------------------------------------------------------------------------------

known_coordinates([1-47-30, 2-29-59, 3-56-35]).
target(2026).
known_coordinates_test([1-11-20, 2-10-22, 3-12-20]).
target_test(7).

part2(F, Sol) :-
    build_graph(F, Graph),
    member(Corner-[_, _], Graph),
    build_dimensions(Graph, [Corner], []-[], DimX-DimY),
    target(Target),
    known_coordinates(X), !,
    solve2(DimX-DimY, X, Target, Sol).
