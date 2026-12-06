:- use_module(dcgs/dutils).
:- use_module(library(clpz)).
:- use_module(library(dcgs)).
:- use_module(library(lists)).
:- use_module(library(pio)).
:- use_module(meta).

parse_one(_, List, TotalSize-List) -->
    ("\n"; eos),
    { List = [TotalSize-_|_];
      TotalSize = 0
    }.
parse_one(Size, List, Parsed) -->
    "?",
    { Size1 #= Size + 1 },
    parse_one(Size1, List, Parsed).
parse_one(Size, List, Parsed) -->
    [C],
    { Size1 #= Size + 1 },
    parse_one(Size1, [Size-C|List], Parsed).

parse1(A, A) --> eos.
parse1(In, Out) -->
    parse_one(1, [], A),
    parse1([A|In], Out).

solve1(0-_, 1).
solve1(MaxLen-Input, L) :-
    L in 1..MaxLen,
    label([L]),
    length(Pat, L),
    PatFunc =.. [arr|Pat],
    maplist(f(L, PatFunc), Input).

f(L, F, X-C) :-
    X1 #= (X mod L) + 1,
    arg(X1, F, C).

part1(F, Sol) :-
    phrase_from_file(parse1([], Parsed), F),
    maplist(solve1, Parsed, Sols),
    sum_list(Sols, Sol).

% ----------------------------------------------------------------

parse2(Size, List, Parsed) -->
    "\n",
    parse2(Size, List, Parsed).
parse2(_, List, TotalSize-List) -->
    eos,
    {  List = [TotalSize-_|_];
       TotalSize = 0
    }.
parse2(Size, List, Parsed) -->
    "?",
    { Size1 #= Size + 1 },
    parse2(Size1, List, Parsed).
parse2(Size, List, Parsed) -->
    [C],
    { Size1 #= Size + 1 },
    parse2(Size1, [Size-C|List], Parsed).

solve2([], _, _).
solve2([X-C|Rest], Pat, Sol) :-
    X mod Sol #= N,
    nth0(N, Pat, C),
    solve2(Rest, Pat, Sol).

part2(F, Sol) :-
    phrase_from_file(parse2(1, [], Tot-L), F),
    Sol in 1..Tot,
    label([Sol]),
    length(Pat, Sol),
    solve2(L, Pat, Sol).

% ----------------------------------------------------------------

:- initialization(run("04.txt", part1, part2)).
