:- use_module(dcgs/dutils).
:- use_module(library(dcgs)).
:- use_module(library(pio)).
:- use_module(library(assoc)).
:- use_module(library(clpz)).
:- use_module(library(format)).
:- use_module(library(lists)).
:- use_module(library(simplex)).

parse(A, A, []) --> eos.
parse(A0, A, R) -->
    "\n",
    parse(A0, A, R).
parse(A0, A, R) -->
    wordA(W), " is at ",
    number(X), ",", number(Y),
    {
        get_assoc(W, A0, X-Y) ->
            A1 = A0;
        put_assoc(W, A0, X-Y, A1)
    },
    parse(A1, A, R).
parse(A0, A, [from(V, Sx, Dx, Sy, Dy, W, Vx-Vy, Wx-Wy)|R]) -->
    wordA(V), " is ",
    [Sx], number(Dx),
    ",",
    [Sy], number(Dy),
    " from ", wordA(W),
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
    parse(A2, A, R).
parse(A0, A, [between(U, V, W, Ux-Uy, Vx-Vy, Wx-Wy)|R]) -->
    wordA(U), " is between ",
    wordA(V), " and ", wordA(W),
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
    parse(A3, A, R).

part1(F, Sol) :-
    phrase_from_file(parse(t, A, _), F),
    get_assoc('SHOVEL', A, X-Y),
    phrase(format_("~d,~d", [X,Y]), Sol).

% ------------------------------------------------------------------------------
% posting constraints

plus(X-Y, X1-Y1) :-
    X1 #= X + 10000000,
    Y1 #= Y + 10000000.
minus(X-Y, X1-Y1) :-
    X1 #= X - 10000000,
    Y1 #= Y - 10000000.

post_constraints(from(V, Sx, Dx, Sy, Dy, W, _, _)) -->
    (
        % x(V) = x(W) + Sx Dx
        { Sx = (+) },
        constraint([x(V), -1*x(W)] = Dx);
        { Sx = (-) },
        constraint([-1*x(V), x(W)] = Dx)
    ),
    (
        % y(V) = y(W) + Sy Dy
        { Sy = (+) },
        constraint([y(V), -1*y(W)] = Dy);
        { Sy = (-) },
        constraint([-1*y(V), y(W)] = Dy)
    ),
    constraint([x(V)] >= 0),
    constraint([y(V)] >= 0),
    constraint([x(W)] >= 0),
    constraint([y(W)] >= 0).

post_constraints(between(U, V, W, Ux-Uy, Vx-Vy, Wx-Wy)) -->
    % 2 * x(U) = x(V) + x(W)
    constraint([2*x(U), -1*x(V), -1*x(W)] = 0),
    constraint([2*y(U), -1*y(V), -1*y(W)] = 0),
    (
        { var(Ux) },
        !,
        constraint([x(U)] >= 0),
        constraint([y(U)] >= 0)
    ;
        { plus(Ux-Uy, Ux1-Uy1) },
        constraint([x(U)] = Ux1),
        constraint([y(U)] = Uy1)
    ),
    (
        { var(Vx) },
        !,
        constraint([x(V)] >= 0),
        constraint([y(V)] >= 0)
    ;
        { plus(Vx-Vy, Vx1-Vy1) },
        constraint([x(V)] = Vx1),
        constraint([y(V)] = Vy1)
    ),
    (
        { var(Wx) },
        !,
        constraint([x(W)] >= 0),
        constraint([y(W)] >= 0)
    ;
        { plus(Wx-Wy, Wx1-Wy1) },
        constraint([x(W)] = Wx1),
        constraint([y(W)] = Wy1)
    ).

% ------------------------------------------------------------------------------

is_point((-), false).
is_point((+), false).
is_point(X, true) :-
    atom_si(X), !.
is_point(_, false).

post_constraints_of([], R, R, S, S).
post_constraints_of(Prio0, Rests0, Rests) -->
    {
        % get elem
        [Elem|_] = Prio0,
        % find constraint that contains elem and get the other points
        select(X, Rests0, Rests1),
        X =.. [_|Args],
        tfilter(is_point, Args, Points),
        select(Elem, Points, Rems),
        % queue them
        append(Prio0, Rems, Prio1)
    },
    post_constraints(X),
    post_constraints_of(Prio1, Rests1, Rests).
post_constraints_of([Elem|Prio], Rests0, Rests) -->
    {
        \+ (
                select(X, Rests0, _),
                X =.. [_|Args],
                tfilter(is_point, Args, Points),
                select(Elem, Points, _)
            )
    },
    post_constraints_of(Prio, Rests0, Rests).

% ------------------------------------------------------------------------------

equations_with_N_free_vars(R, N, Eqs) :-
    findall(Rs, (member(Rs, R), term_variables(Rs, LL), length(LL, N)), Eqs).

run_simplex(Eqs, Point, X1-Y1) :-
    gen_state(S0),
    phrase((post_constraints_of([Point], Eqs, _),
            constraint(integral(x(Point))),
            constraint(integral(y(Point)))
           ), S0, S1),
    format("Solving equation system...~n", []),
    minimize([], S1, S2),
    variable_value(S2, x(Point), X),
    variable_value(S2, y(Point), Y),
    minus(X-Y, X1-Y1).

part2(F, Sol) :-
    phrase_from_file(parse(t, _, R), F),
    % find equations with 4 free vars, they can have shape:
    % - from where none is known
    % - between where one is known
    equations_with_N_free_vars(R, 4, Eqs4),
    % find equations with 6 free vars, they can have shape:
    % - between where none is known
    equations_with_N_free_vars(R, 6, Eqs6),
    append([Eqs4, Eqs6], Eqs),
    % solve
    run_simplex(Eqs, 'X', X-Y),
    phrase(format_("~d,~d", [X,Y]), Sol),
    % this is here just to print the answer AND omit all the clpz residual goals
    format("~s~n", [Sol]),
    !,
    false.
