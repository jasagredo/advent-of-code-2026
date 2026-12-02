:- use_module(dcgs/utils).
:- use_module(library(dcgs)).
:- use_module(library(assoc)).
:- use_module(library(pio)).
:- use_module(library(clpz)).
:- use_module(library(lists)).

part1_(Assoc) --> part1__(t, Assoc).
part1__(Assoc0, Assoc2) -->
  number(X),
  ( "\r\n" ; "\n" ),
  { get_assoc(X, Assoc0, V1, Assoc1, V2), V2 #= V1 + 1
  ; put_assoc(X, Assoc0, 1, Assoc1) 
  },
  part1__(Assoc1, Assoc2).
part1__(A, A) --> eos.

swap(X-Y, Y-X).

part1(Sol) :-
  file(F),
  phrase_from_file(part1_(Assoc0), F),
  assoc_to_list(Assoc0, L),
  maplist(swap, L, L1),
  sort(L1, L2),
  reverse(L2, [_-K1,_-K2,_-K3|_]),
  Sol #= K1 * K2 * K3.

part2(Sol) :-
  file(F),
  phrase_from_file(part1_(Assoc0), F),
  assoc_to_list(Assoc0, L),
  maplist(swap, L, L1),
  sort(L1, [_-K1,_-K2,_-K3|_]),
  Sol #= K1 * K2 * K3.

file("01.txt").

main :-
  part1(Sol1), write(Sol1), nl,
  part2(Sol2), write(Sol2).

:- initialization(main).