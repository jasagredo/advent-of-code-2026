:- module(dutils, [lines//1, eol//0, eos/2, number//1, numberC//1, word//1, wordA//1]).

:- use_module(library(clpz)).
:- use_module(library(dcgs)).
:- use_module(library(charsio)).
:- use_module(library(lists)).

%% The Power of Prolog
lines([])           --> call(eos), !.
lines([Line|Lines]) --> line(Line), lines(Lines).

line([])     --> ( "\n" ; call(eos) ), !.
line([L|Ls]) --> [L], line(Ls).

eol --> ("\r\n"; "\n"; call(eos)).
eos([], []).
eos("\n", []).
eos("\r\n", []).

%% Parses a number
number(X) --> number([], X).
number(X, Z) --> [C], { char_type(C, numeric) }, number([C|X], Z).
number(X, Z) --> { length(X, L), L #> 0, reverse(X, X1), number_chars(Z, X1) }.

numberC(X) --> numberC([], X).
numberC(X, Z) --> [C], { char_type(C, numeric) }, numberC([C|X], Z).
numberC(X, Z) --> { length(X, L), L #> 0, reverse(X, Z) }.

word(X) --> word([], X).
word(X, Z) --> [C], { C \= '\n', C \= ' ' }, word([C|X], Z).
word(X, Z) --> { length(X, L), L #> 0, reverse(X, Z) }.

wordA(X) --> wordA([], X).
wordA(X, Z) --> [C], { C \= '\n', C \= ' ' }, wordA([C|X], Z).
wordA(X, Z) --> { length(X, L), L #> 0, reverse(X, Z0), atom_chars(Z, Z0) }.
