:- use_module(dcgs/dutils).
:- use_module(library(assoc)).
:- use_module(library(clpz)).
:- use_module(library(dcgs)).
:- use_module(library(format)).
:- use_module(library(lists)).
:- use_module(library(pio)).

parse(_-Y, A, A) -->
    eos,
    { assertz(maxY(Y)) }.
parse(X-Y, A0, A1) -->
    "\n",
    { Y1 #= Y + 1,
      X1 #= X - 1,
      catch(maxX(_), _, assertz(maxX(X1)))
    },
    parse(0-Y1, A0, A1).
parse(X-Y, A0, A1) -->
    ".",
    { X1 #= X + 1 },
    parse(X1-Y, A0, A1).
parse(X-Y, A0, A2) -->
    [C],
    { put_assoc(X-Y, A0, C, A1), X1 #= X + 1 },
    parse(X1-Y, A1, A2).

% ------------------------------------------------------------------------------
% helper

print_matrix(_-Y, _) :-
    maxY(MaxY),
    Y #> MaxY,
    format("~n~n~n", []).
print_matrix(X-Y, A) :-
    maxX(MaxX),
    X #> MaxX,
    format("~n", []),
    Y1 #= Y + 1,
    print_matrix(0-Y1, A).
print_matrix(X-Y, A) :-
    \+ get_assoc(X-Y, A, _),
    format(".", []),
    X1 #= X + 1,
    print_matrix(X1-Y, A).
print_matrix(X-Y, A) :-
    get_assoc(X-Y, A, V),
    format("~s", [[V]]),
    X1 #= X + 1,
    print_matrix(X1-Y, A).
print_matrix(A) :- print_matrix(0-0, A).

% ------------------------------------------------------------------------------
% Shapes

% can_only_be: connects from below, from above, from right, from left
can_only_be(yes, yes, _, _, '|').
can_only_be(yes, _, yes, _, 'F').
can_only_be(yes, _, _, yes, '7').
can_only_be(_, yes, yes, _, 'L').
can_only_be(_, yes, _, yes, 'J').
can_only_be(_, _, yes, yes, '-').
can_only_be(blocked, blocked, _, _, '-').
can_only_be(blocked, _, blocked, _, 'J').
can_only_be(blocked, _, _, blocked, 'L').
can_only_be(_, blocked, blocked, _, '7').
can_only_be(_, blocked, _, blocked, 'F').
can_only_be(_, _, blocked, blocked, '|').

has_direction(up, '|', yes).
has_direction(up, 'J', yes).
has_direction(up, 'L', yes).
has_direction(down, '|', yes).
has_direction(down, 'F', yes).
has_direction(down, '7', yes).
has_direction(left, '-', yes).
has_direction(left, 'J', yes).
has_direction(left, '7', yes).
has_direction(right, '-', yes).
has_direction(right, 'F', yes).
has_direction(right, 'L', yes).
has_direction(_, _, blocked).

% ------------------------------------------------------------------------------
% guess positions

does_connect(_, X-Y, _, blocked) :-
    maxX(MaxX),
    X #> MaxX;
    maxY(MaxY),
    Y #> MaxY;
    X #< 0;
    Y #< 0.
does_connect(A, X-Y, _, unknown) :-
    (\+ get_assoc(X-Y, A, _)).
does_connect(A, X-Y, Dir, M) :-
    get_assoc(X-Y, A, V),
    has_direction(Dir, V, M).

% already known
guess_position(X-Y, A0, M0, M0, A0) :-
    get_assoc(X-Y, A0, _).
guess_position(X-Y, A0, M0, M1, A1) :-
    % not known yet
    (\+ get_assoc(X-Y, A0, _)),
    X1 #= X + 1,
    X2 #= X - 1,
    Y1 #= Y + 1,
    Y2 #= Y - 1,
    maplist(does_connect(A0), [X-Y1, X-Y2, X1-Y, X2-Y], [up, down, left, right], [Down, Up, Right, Left]),
    ( can_only_be(Down, Up, Right, Left, W),
      put_assoc(X-Y, A0, W, A1),
      M1 = yes;
      A1 = A0,
      M1 = M0
    ).

guess_positions((-1)-0, A0, no, no, A0).
guess_positions((-1)-0, A0, yes, M, A1) :-
    maxX(X),
    maxY(Y),
    guess_positions(X-Y, A0, no, M, A1).
guess_positions((-1)-Y, A0, M, M1, A1) :-
    maxX(X),
    Y1 #= Y - 1,
    guess_positions(X-Y1, A0, M, M1, A1).
guess_positions(X-Y, A0, M, M2, A2) :-
    guess_position(X-Y, A0, M, M1, A1),
    X1 #= X - 1,
    guess_positions(X1-Y, A1, M1, M2, A2).

% ------------------------------------------------------------------------------
% printing durations

calculate_duration(_, (-1)-(-1), Sol, Sol).
calculate_duration(A, (-1)-Y, S, Sol) :-
    maxX(X),
    Y1 #= Y - 1,
    calculate_duration(A, X-Y1, S, Sol).
calculate_duration(A, X-Y, S, Sol) :-
    ( \+ get_assoc(X-Y, A, _);
      get_assoc(X-Y, A, (#))
    ),
    X1 #= X - 1,
    calculate_duration(A, X1-Y, S, Sol).
calculate_duration(A, X-Y, S, Sol) :-
    get_assoc(X-Y, A, V),
    X1 #= X - 1,
    ms(X,Y,MPos),
    ms(V,MV),
    S1 #= S + MPos * MV,
    calculate_duration(A, X1-Y, S1, Sol).

ms(X,Y,MPos) :- MPos #= 1 + Y + 1000 * X.
ms('|', 2).
ms('-', 3).
ms('F', 5).
ms('7', 7).
ms('L', 11).
ms('J', 13).

% ------------------------------------------------------------------------------

part1(F, Sol) :-
    phrase_from_file(parse(0-0, t, A), F),
    maxX(X),
    maxY(Y),
    guess_positions(X-Y, A, no, no, A1),
    print_matrix(A1),
    calculate_duration(A1, X-Y, 0, Sol).
