% Stratégie de l’équipe fao, transcrite du listing 1 du rapport (avril 2025).
:- use_module(library(random)).

joue(fao, [], N) :-
    random_between(3, 5, N).

joue(fao, [[_PrecJoueur, PrecAdversaire]|_], C) :-
    (   PrecAdversaire >= 4, PrecAdversaire =< 5
    ->  random(R),
        (   R < 0.95
        ->  C is PrecAdversaire - 1
        ;   random_between(3, 5, C)
        )
    ;   random_between(3, 5, C)
    ).

joue(fao, _, N) :-
    random_between(3, 5, N).
