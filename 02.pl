/*usr/bin/env true

set -eu

type scryer-prolog > /dev/null 2> /dev/null \
    && exec scryer-prolog -f -g "halt" "$0"

echo "No known supported Prolog implementation available in PATH."
echo "Try to install Scryer Prolog."
exit 1
#*/

:- use_module(dcgs/dutils).
:- use_module(library(clpz)).
:- use_module(library(dcgs)).
:- use_module(library(lists)).
:- use_module(library(pio)).
:- use_module(meta).

pos(r, 0).
pos(o, 1).
pos(y, 2).
pos(g, 3).
pos(b, 4).
pos(v, 5).

part1_(Loc0-Steps0, Sol) -->
    [C],
    { pos(C, Loc1),
      Steps1 #= Steps0 + ((Loc1 - (Loc0 + 1)) mod 6) + 1
    },
    part1_(Loc1-Steps1, Sol).
part1_(_-Sol, Sol) --> eos.
part1(F, Sol) :-
    phrase_from_file(part1_(0-0, Sol), F).

part2_([R,V,B,G,Y,O], Counts) -->
    "r", { R1 #= R + 1 }, part2_([R1,V,B,G,Y,O], Counts);
    "v", { V1 #= V + 1 }, part2_([R,V1,B,G,Y,O], Counts);
    "b", { B1 #= B + 1 }, part2_([R,V,B1,G,Y,O], Counts);
    "g", { G1 #= G + 1 }, part2_([R,V,B,G1,Y,O], Counts);
    "y", { Y1 #= Y + 1 }, part2_([R,V,B,G,Y1,O], Counts);
    "o", { O1 #= O + 1 }, part2_([R,V,B,G,Y,O1], Counts).
part2_(Counts, Counts) --> eos.

f(0, J-C, J1-C) :- J1 #= J - 1.
f(N, J-C, 5-C1) :- C1 #= C + J + 6 * (N - 1).

part2(F, Sol) :-
    phrase_from_file(part2_([0, 0, 0, 0, 0, 0], Freqs), F),
    foldl(f, Freqs, 6-0, _-Sol).

:- initialization(run("02.txt", part1, part2)).
