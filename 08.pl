:- use_module(library(lists)).
:- use_module(library(dcgs)).
:- use_module(library(pio)).
:- use_module(library(lambda)).
:- use_module(library(clpz)).
:- use_module(library(debug)).
:- use_module(library(between)).
:- use_module(library(format)).
:- use_module(dcgs/dutils).
:- use_module(meta).

parse(IdxFirst-LenPwd, CurLength-Seed) -->
    "Seed: ", word(Seed), "\r\n",
    "Password start: ", number(IdxFirst), "\r\n",
    "Password length: ", number(LenPwd),
    { length(Seed, CurLength) },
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
    phrase_from_file(parse(IdxFirst-LenPwd, Seed), F),
    LastIdx #= IdxFirst + LenPwd,
    length(Sol, LenPwd),
    solve1(LastIdx, Seed, 1, Sol).

square_eq(A, B, C, X) :-
  D is B*B - 4*A*C,
  D >= 0,
  S is sqrt(D),
  X is ceiling((-B + S) / (2 * A)).

position_in_seed(Target, SeedLen, Target) :- Target #=< SeedLen.
position_in_seed(Target, SeedLen, IdxInSeed):- 
    square_eq(1, 1, -2*(Target - SeedLen), NumSteps),
    PositionInIncrement #= SeedLen + ((NumSteps * (NumSteps + 1)) // 2) - Target + 1,
    NewTarget #= NumSteps + PositionInIncrement - 1,
    position_in_seed(NewTarget, SeedLen, IdxInSeed).

solve2(IdxFirst, LenPwd, SeedLen-Seed, Sol) :-
    LastIdx #= IdxFirst + LenPwd - 1,
    numlist(IdxFirst, LastIdx, Positions),
    maplist(\X^Y^position_in_seed(X, SeedLen,Y), Positions, PositionsInSeed),
    maplist(\P^Q^nth1(P, Seed, Q), PositionsInSeed, Sol).

part2(F, Sol) :-
    phrase_from_file(parse(FirstIdx-LenPwd, Seed), F),
    FirstIdx1 #= 10^14 + FirstIdx,
    solve2(FirstIdx1, LenPwd, Seed, Sol).
