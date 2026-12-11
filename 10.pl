:- use_module(library(ugraphs)).
:- use_module(library(lists)).
:- use_module(library(clpz)).
:- use_module(library(reif)).
:- use_module(library(dcgs)).
:- use_module(dcgs/dutils).
:- use_module(library(pio)).

parse(_, A, A) --> eos.
parse(_, A0, A) -->
    ( "\r\n\r\n" ; "\n\n" ),
    parse(0-0, [[]-[]-[]|A0], A).
parse(_-Y, A0, A) -->
    ("\r\n" ; "\n"),
    { Y1 #= Y + 1 },
    parse(0-Y1, A0, A).
parse(X-Y, A0, A) -->
    "#",
    { X1 #= X + 1 },
    parse(X1-Y, A0, A).
parse(X-Y, [A0-Robots-Safes|As], A) -->
    ".",
    { X1 #= X + 1,
      add_vertices(A0, [X-Y], A1),
      edges(X-Y, A1, E1),
      add_edges(A1, E1, A2)
    },
    parse(X1-Y, [A2-Robots-Safes|As], A).
parse(X-Y, [A0-Robots-Safes|As], A) -->
    "@",
    { X1 #= X + 1,
      add_vertices(A0, [X-Y], A1),
      edges(X-Y, A1, E1),
      add_edges(A1, E1, A2)
    },
    parse(X1-Y, [A2-[X-Y|Robots]-Safes|As], A).
parse(X-Y, [A0-Robots-Safes|As], A) -->
    "S",
    { X1 #= X + 1,
      add_vertices(A0, [X-Y], A1),
      edges(X-Y, A1, E1),
      add_edges(A1, E1, A2)
    },
    parse(X1-Y, [A2-Robots-[X-Y|Safes]|As], A).

edges(X-Y, A0, E1) :-
    ( X1 #= X - 1,
      member((X1-Y)-_, A0),
      E0 = [(X-Y)-(X1-Y), (X1-Y)-(X-Y)];
      E0 = []
    ),
    ( Y1 #= Y - 1,
      member((X-Y1)-_, A0),
      E1 = [(X-Y1)-(X-Y), (X-Y)-(X-Y1)|E0];
      E1 = E0
    ).

-(N, X, X-N).
*(X, Y, X*Y).

non(true, false).
non(false, true).

non_memberd_t(Xs, E, T1) :-
    memberd_t(E, Xs, T),
    non(T, T1).

bfs_(To, _, [To-N|_], _, N).
bfs_(To, Graph, [From-N0|P], Visited, N) :-
    neighbours(From, Graph, Neigh),
    N1 #= N0 + 1,
    tfilter(non_memberd_t(Visited), Neigh, Neigh1),
    maplist(-(N1), Neigh1, Neigh2),
    append(P, Neigh2, P1),
    bfs_(To, Graph, P1, [From|Visited], N).

bfs(From, To, Graph, N) :-
    bfs_(To, Graph, [From-0], [], N).

solve_robot(A, Rx-Ry, Safes-S0, Safes1-S) :-
    select(Safe, Safes, Safes1),
    bfs(Rx-Ry, Safe, A, N),
    S #= S0 + N.

solve_region(A-Robots-Safes, S) :-
    foldl(solve_robot(A), Robots, Safes-0, []-S).

part1(F, Sol) :-
    phrase_from_file(parse(0-0, [[]-[]-[]], A), F),
    !,
    maplist(solve_region, A, Sols),
    foldl((*), Sols, 1, S),
    Sol #= S.