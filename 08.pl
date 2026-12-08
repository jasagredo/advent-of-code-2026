:- use_module(library(lists)).
:- use_module(library(dcgs)).
:- use_module(library(pio)).
:- use_module(library(clpz)).
:- use_module(library(debug)).
:- use_module(library(format)).
:- use_module(dcgs/dutils).
:- use_module(meta).

word(X) --> word([], X).
word(X, Z) --> [C], { C \= '\n', C \= ' ' }, word([C|X], Z).
word(X, Z) --> { length(X, L), L #> 0, reverse(X, Z) }.

parse(LastIdx-LenPwd, CurLength-Seed) -->
    "Seed: ", word(Seed), "\n",
    "Password start: ", number(IdxFirst), "\n",
    "Password length: ", number(LenPwd),
    { LastIdx #= IdxFirst + LenPwd, length(Seed, CurLength) },
    ... .

solve1(LastIdx, CurLength-Seed, _, Sol) :-
    Extra #= CurLength - LastIdx + 1,
    Extra #> 0,
    length(Seed1, Extra),
    phrase((..., seq(Sol), seq(Seed1)), Seed).
solve1(LastIdx, CurLength-[S0|Seed], Step, Sol) :-
    % break
    length(Selected, Step),
    phrase((seq(Selected), seq(_)), [S0|Seed]),
    % reverse
    reverse(Selected, Reversed),
    % append
    phrase((Seed, Reversed), Seed1),
    CurLength1 #= CurLength + Step,
    % recurse
    Step1 #= Step + 1,
    solve1(LastIdx, CurLength1-Seed1, Step1, Sol).

part1(F, Sol) :-
    phrase_from_file(parse(LastIdx-LenPwd, Seed), F),
    length(Sol, LenPwd),
    solve1(LastIdx, Seed, 1, Sol).
