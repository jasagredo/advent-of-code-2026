:- use_module(library(dcgs)).
:- use_module(library(assoc)).
:- use_module(library(pio)).
:- use_module(library(clpz)).
:- use_module(library(lists)).
:- use_module(dcgs/dutils).
:- use_module(meta).

parse(_-Y, AssocIn, AssocOut) -->
    ( "\r\n" ; "\n" ),
    { Y1 #= Y + 1 },
    parse(0-Y1, AssocIn, AssocOut).
parse(X-Y, AssocIn, AssocOut) -->
    ".",
    { X1 #= X + 1 },
    parse(X1-Y, AssocIn, AssocOut).
parse(X-Y, AssocIn, AssocOut) -->
    "#",
    {   (get_assoc(X, AssocIn, Ys),
        put_assoc(X, AssocIn, [Y|Ys], AssocIn1)
        ;
        put_assoc(X, AssocIn, [Y], AssocIn1)
        ),

      X1 #= X + 1
    },
    parse(X1-Y, AssocIn1, AssocOut).
parse(_, A, A) --> eos.

f(Y, Y1, Y1-D) :- D #= Y - Y1.
g(X-Y, Assoc, Y1-Dst, 1) :-
    X1 #= X + Dst,
    get_assoc(X1, Assoc, Ys),
    member(Y, Ys),
    member(Y1, Ys).
g(_, _, _, 0).

find_trees(Assoc, X-Y, Ys, Trees) :-
    maplist(f(Y), Ys, Dists),
    maplist(g(X-Y, Assoc), Dists, Found),
    sum_list(Found, Trees).

part1_(Assoc, [_-[_]|Rest], Acc, Sol) :-
    part1_(Assoc, Rest, Acc, Sol).
part1_(Assoc, [X-[Y|Ys]|Rest], Acc, Sol) :-
    find_trees(Assoc, X-Y, Ys, Trees),
    Acc1 #= Acc + Trees,
    part1_(Assoc, [X-Ys|Rest], Acc1, Sol).
part1_(_, [], Sol, Sol).

part1(F, Sol) :-
    phrase_from_file(parse(0-0, t, A), F),
    assoc_to_list(A, L),
    part1_(A, L, 0, Sol).

% -----------------------------------------------------------------------------------------------

parse2(_-Y, AssocIn, AssocOut) -->
    ( "\r\n" ; "\n" ),
    { Y1 #= Y + 1 },
    parse2(0-Y1, AssocIn, AssocOut).
parse2(X-Y, AssocIn, AssocOut) -->
    ".",
    { X1 #= X + 1 },
    parse2(X1-Y, AssocIn, AssocOut).
parse2(X-Y, AssocIn, AssocOut) -->
    "#",
    {   
      put_assoc(X-Y, AssocIn, (#), AssocIn1),
      X1 #= X + 1
    },
    parse2(X1-Y, AssocIn1, AssocOut).
parse2(_, A, A) --> eos.

h(X-Y, X1-Y1-(#), Dx-Dy) :- 
  Dx #= X1 - X, 
  Dy #= Y1 - Y.

i(X0-Y0, Assoc, Dx-Dy, 1) :-
  X2 #= X0 + Dx - Dy,
  Y2 #= Y0 + Dy + Dx,
  get_assoc(X2-Y2, Assoc, _),
  X3 #= X0 - Dy,
  Y3 #= Y0 + Dx,
  get_assoc(X3-Y3, Assoc, _).
i(_, _, _, 0).

part2_(_, [], S, S).
part2_(Assoc, [X-Y-(#)|Rest], S0, S2) :-
  maplist(h(X-Y), Rest, Dists),
  maplist(i(X-Y, Assoc), Dists, Counts),
  sum_list(Counts, Trees),
  S1 #= S0 + Trees,
  part2_(Assoc, Rest, S1, S2).  

part2(F, Sol) :-
    phrase_from_file(parse2(0-0, t, A), F),
    assoc_to_list(A, L),
    part2_(A, L, 0, Sol0),
    Sol #= Sol0 / 2.

:- initialization(run("03.txt", part1, part2)).