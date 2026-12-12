# Conclusions

This file is a vague set of reflections and notes that we learnt
during this year's contest and we want to remember for next year.

1. When accumulating data that we will want to check membership of
   repeatedly, do so in an assoc. We can even consider parsing into a
   term and access with `arg/3`. If we are parsing a matrix, we might
   even create a term of terms if it fits. Current maximum arity in
   Scryer-prolog is 255.
2. `ugraph` is not implemented in terms of assoc, so if we have to
   access the graph many times, maybe we should consider implementing
   an `agraph` library based on assocs.
3. Problems that look intractable usually are based on some trick on
   the input data.
4. When we walk a graph and we might check a position (and the
   respective movement from it) multiple times, consider memoizing
   it. Even if calculating it is a trivial operation (maybe even
   constant) if used in a hot-loop it will benefit from memoization.
5. Scryer-prolog has no GC, so the above also matters in terms of
   space, as performing the computation will create garbage in memory.
6. In a BFS exploration when all edges have weight 1, we can explore
   in layers instead of keeping a general purpose priority queue.
7. Only use CLP(Z) when we are relating more than one uninstantiated
   variable. If we have something of the form `X #= Expr` where `Expr`
   is ground, then use `is`. In particular `is` is not bidirectional.
8. If a problem asks to perform a huge number of steps (like 10^15),
   it is usually solvable by expressing the state in step `n` in terms
   of that of step `n/2` or `sqrt(n)` or some such, and repeat all the
   way until the initial state.
9. `library(simplex)` is not that performant to solve a linear
   equation system. A gaussian elimination library would come in
   handy.

