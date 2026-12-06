:- use_module(dcgs/dutils).
:- use_module(library(clpz)).
:- use_module(library(dcgs)).
:- use_module(library(iso_ext)).
:- use_module(library(lists)).
:- use_module(library(ordsets)).
:- use_module(library(pio)).
:- use_module(library(reif)).
:- use_module(meta).

parse([]) --> eos.
parse(Ops) --> " ", parse(Ops).
parse([pop|Ops]) --> "[bksp]" , parse(Ops).
parse([base_change|Ops]) --> "[oct]" , parse(Ops).
parse([multiply(X)|Ops]) --> "[*", number(X), "]", parse(Ops).
parse([divide(X)|Ops]) --> "[/", number(X), "]", parse(Ops).
parse([replace(X,Y)|Ops]) --> "[", number(X), "->", number(Y), "]", parse(Ops).
parse([push(X)|Ops]) --> "[", number(X), "]", parse(Ops).

% ----------------------------------------------------------------

push(Val, Number, Res) :- Res #= 10 * Number + Val.

multiply(Val, Number, Res) :- Res #= Number * Val.

divide(Val, Number, Res) :- Res #= Number // Val.

replace(Source, Target, Source, Target).
replace(_, _, Sol, Sol) :- Sol #< 10.
replace(Source, Target, Number, Res) :-
  Unit #= Number mod 10,
  Other #= Number // 10,
  replace(Source, Target, Unit, NewUnit),
  replace(Source, Target, Other, NewOther),
  Res #= NewUnit + NewOther * 10.

base_change(Number, Number):- Number #< 8.
base_change(Number, Res):-
  Quo #= Number // 8,
  Mod #= Number mod 8,
  base_change(Quo, Acum),
  Res #= 10 * Acum + Mod.

pop(Number, Res) :- Res #= Number // 10.

apply(Val, F, Res) :-
  call(F, Val, Res).
stepVal(Ops, Val, Res) :-
  maplist(apply(Val), Ops, Res).

% ----------------------------------------------------------------

step(Ops, Vals, Res) :-
    maplist(stepVal(Ops), Vals, R),
    append(R, Res).

part1(F, Sol) :-
    phrase_from_file(parse(Ops), F),
    step(Ops, [0], R1),
    step(Ops, R1, R2),
    step(Ops, R2, R3),
    list_to_ord_set(R3, S),
    sum_list(S, Sol).

% ----------------------------------------------------------------

four_digits(X, true) :-
  X #< 10000.
four_digits(X, false) :-
  X #>= 10000.

not_visited(Visited, X, T) :-
    memberd_t(X, Visited, T1),
    non(T1, T).

non(true, false).
non(false, true).

stepFrontier(_, V, [], V).
stepFrontier(Ops, Visited, Frontier, Sol) :-
    maplist(stepVal(Ops), Frontier, NewFrontier0),
    append(NewFrontier0, NewFrontier),
    list_to_ord_set(NewFrontier, NewFrontier_),
    tfilter(four_digits, NewFrontier_, NewFrontier1),
    tfilter(not_visited(Visited), NewFrontier1, NewFrontier2),
    append(Visited, NewFrontier2, NewVisited),
    stepFrontier(Ops, NewVisited, NewFrontier2, Sol).

part2(F, Sol) :-
    phrase_from_file(parse(Ops), F),
    stepFrontier(Ops, [0], [0], S),
    sum_list(S, Sol).

:- initialization(run("05.txt", part1, part2)).
