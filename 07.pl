:- use_module(library(dcgs)).
:- use_module(library(pio)).
:- use_module(library(assoc)).
:- use_module(library(clpz)).
:- use_module(library(format)).
:- use_module(library(lists)).
:- use_module(library(charsio)).
:- use_module(library(debug)).
:- use_module(dcgs/ddebug).

eos([],[]).

number(X) --> number([], X).
number(X, Z) --> [C], { char_type(C, numeric) }, number([C|X], Z).
number(X, Z) --> { length(X, L), L #> 0, reverse(X, X1), number_chars(Z, X1) }.

word(X) --> word([], X).
word(X, Z) --> [C], { C \= '\n', C \= ' ' }, word([C|X], Z).
word(X, Z) --> { length(X, L), L #> 0, reverse(X, Z0), atom_chars(Z, Z0) }.

parse(A, A) --> eos.
parse(A0, A) --> 
  "\n",
  parse(A0, A).
parse(A0, A) -->
  word(W), " is at ",
  number(X), ",", number(Y),
  {
    get_assoc(W, A0, X-Y) ->
    A1 = A0;
    put_assoc(W, A0, X-Y, A1)
  },
  parse(A1, A).
parse(A0, A) -->
  word(V), " is ",
  [Sx], number(Dx),
  ",",
  [Sy], number(Dy),
  " from ", word(W),
  {
    ( get_assoc(V, A0, Vx-Vy) ->
      A1 = A0; 
      put_assoc(V, A0, Vx-Vy, A1)
    ),
    ( get_assoc(W, A1, Wx-Wy) ->
      A2 = A1;
      put_assoc(W, A1, Wx-Wy, A2)
    ),
    XOp =.. [Sx, Wx, Dx],
    Vx #= XOp,
    YOp =.. [Sy, Wy, Dy],
    Vy #= YOp
  },
  parse(A2, A).
parse(A0, A) -->
  word(U), " is between ",
  word(V), " and ", word(W),
  {
    ( get_assoc(U, A0, Ux-Uy) ->
      A1 = A0;
      put_assoc(U, A0, Ux-Uy, A1)
    ),
    ( get_assoc(V, A1, Vx-Vy) ->
      A2 = A1;
      put_assoc(V, A1, Vx-Vy, A2)
    ),
    ( get_assoc(W, A2, Wx-Wy) ->
      A3 = A2;
      put_assoc(W, A2, Wx-Wy, A3)
    ),
    2 * Ux #= Vx + Wx,
    2 * Uy #= Vy + Wy
  },
  parse(A3, A).

part1(F, X-Y) :-
  phrase_from_file(parse(t, A), F),
  get_assoc('SHOVEL', A, X-Y).

