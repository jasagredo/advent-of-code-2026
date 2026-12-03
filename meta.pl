:- module(meta, [run/2, run/3]).

:- use_module(library(time)).

:- meta_predicate(run(?, 2)).
:- meta_predicate(run(?, 2, 2)).

run(F, P) :-
    time(call(P, F, Sol)), write(Sol).
run(F, P1, P2) :-
    run(F, P1), nl, run(F, P2).
