:- use_module(library(dcgs)).
:- use_module(library(clpz)).
:- use_module(library(debug)).
:- use_module(library(format)).
:- use_module(library(lists)).
:- use_module(library(between)).
:- use_module(library(pio)).
:- use_module(dcgs/dutils).

signed_number(N) -->
    number(N).
signed_number(N) -->
    "-", number(N0),
    { N #= -N0 }.

inv((#<), (#>=)).
inv((#>), (#=<)).

rel((<), (#<)).
rel((>), (#>)).

solve1(A, A) --> eos.
solve1(A, S) -->
    eol,
    solve1(A, S).
solve1(Acc, Sol) -->
    "acc = acc ",
    [Sign],
    " ",
    signed_number(N),
    ( " if acc ",
      [Rel0],
      " ",
      signed_number(M),
      { rel(Rel0, Rel), G =.. [Rel, Acc, M],
        inv(Rel, Rel1), H =.. [Rel1, Acc, M]
      };
      { G = true, H = false }
    ),
    { call(G),
      F =.. [Sign, Acc, N],
      Acc1 #= F;
      call(H),
      Acc1 #= Acc
    },
    solve1(Acc1, Sol).
solve1(Acc, Sol) -->
    "acc = ",
    signed_number(N),
    " ",
    [Sign],
    " acc",
    ( " if acc ",
      [Rel0],
      " ",
      signed_number(M),
      { rel(Rel0, Rel), G =.. [Rel, Acc, M],
        inv(Rel, Rel1), H =.. [Rel1, Acc, M]
      };
      { G = true, H = false }
    ),
    { call(G),
      F =.. [Sign, N, Acc],
      Acc1 #= F;
      call(H),
      Acc1 #= Acc
    },
    solve1(Acc1, Sol).

part1(F, Sol) :-
    phrase_from_file(solve1(2026, Sol), F).

% -----------------------------------------------------------------------------
% We acknowledge that this implementation is highly inefficient.
% We learnt, using AI, that there is a different and better solution. However
% as we didn't come up with it ourselves we won't use it.

solve2([]) --> eos.
solve2(S) -->
    eol,
    solve2(S).
solve2([A|Acc]) -->
    "acc = acc ",
    [Sign],
    " ",
    signed_number(N),
    ( " if acc ",
      [Rel],
      " ",
      signed_number(M),
      { A = cond(eq_r(Sign, N), Rel, M) };
      { A = eq_r(Sign, N) }
    ),

    solve2(Acc).
solve2([A|Acc]) -->
    "acc = ",
    signed_number(N),
    " ",
    [Sign],
    " acc",
    ( " if acc ",
      [Rel],
      " ",
      signed_number(M),
      { A = cond(eq_l(Sign, N), Rel, M) };
      { A = eq_l(Sign, N) }
    ),
    solve2(Acc).

split(A..B, [A..B]) :- !.
split(A\/B, E) :- !,  split(A, C), split(B, D), append(C, D, E).
split(A, [A]).

\/(A, B, A\/B).

% A1..B1 = N - B..A
app_l(Sign, N, A..B, A1..B1) :-
    !,
    F =.. [Sign, N, B],
    G =.. [Sign, N, A],
    A1 #= F,
    B1 #= G.
app_l(Sign, N, Acc, Acc1) :-
    F =.. [Sign, N, Acc],
    Acc1 #= F.

% A1..B1 = A..B sign N
app_r(Sign, N, A..B, A1..B1) :-
    !,
    F =.. [Sign, A, N],
    G =.. [Sign, B, N],
    % A1 = A sign N
    A1 #= F,
    B1 #= G.
app_r(Sign, N, Acc, Acc1) :-
    F =.. [Sign, Acc, N],
    Acc1 #= F.

% X1 = N sign X  ==>
%    X1 = N + X ==> X = X1 - N;
%    X1 = N - X ==> X = N - X1
eq_l((-), N, Dom1, Dom) :-
     split(Dom1, Doms),
     maplist(app_l((-), N), Doms, [D|Doms1]),
     foldl((\/), Doms1, D, Dom).

neg((+), (-)).
neg((-), (+)).

% X1 = X sign N ==>
%    X1 = X - N ==> X = X1 + N;
%    X1 = X + N ==> X = X1 - N
eq_r(Sign, N, Dom1, Dom) :-
     split(Dom1, Doms),
     neg(Sign, Sign1),
     maplist(app_r(Sign1, N), Doms, [D|Doms1]),
     foldl((\/), Doms1, D, Dom).

% X1 = Expr if X rel N
cond(Eq, Rel, M, Dom1, Dom) :-
    % if rel is factible and true, restrict the domain
      rel(Rel, Rel0),
    (  call(Eq, Dom1, DomX),
      X in DomX,
      F =.. [Rel0, X, M],
      call(F),
      fd_dom(X, R1);
      R1 = no
    ),
    % if rel is factible and false, restrict the domain
    ( Y in Dom1,
      inv(Rel0, Rel1),
      G =.. [Rel1, Y, M],
      call(G),
      fd_dom(Y, R2),
      R2 = no
    ),
    % combine the factible domains
    ( R1 = no ->
      ( R2 = no ->
        fail;
        Dom = R2
      );
      R2 = no ->
      Dom = R1;
      Var in R1\/R2,
      fd_dom(Var, Dom)
    ).

-(A, B, A-B).

part2(F, Sol) :-
    phrase_from_file(solve2(X), F),
    reverse(X, X1),
    foldl(call, X1, 2026, Dom),
    Var in Dom,
    fd_size(Var, Sol).
