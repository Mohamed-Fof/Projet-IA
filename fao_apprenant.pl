% Extension proposée après le tournoi. Historique : [mon coup, coup adverse],
% du plus récent au plus ancien. Prédicat compatible avec le moteur du cours.
:- module(fao_apprenant, [joue/3, gains/5]).
:- use_module(library(lists)).
:- use_module(library(random)).

joue(fao_apprenant, H, Coup) :-
    % Un pseudo-effectif par action ; les poids ont un dénominateur commun.
    findall(B-P, (between(1,5,B), poids(H,B,P)), Poids),
    findall(V-A, (between(1,5,A), valeur(H,A,Poids,V)), Choix),
    keysort(Choix, Tries), last(Tries, Maximum-_),
    findall(A, member(Maximum-A, Choix), ExAequo),
    random_member(Coup, ExAequo).

poids([], _, 1).
poids(H, B, P) :-
    H = [[_,Dernier]|_],
    transitions(H, Dernier, B, N), P is N+1.

% H est antichronologique : [Apres, Avant | Suite] représente Avant → Apres.
transitions([], _, _, 0).
transitions([_], _, _, 0).
transitions([[_,Apres],Avant|Suite], Dernier, B, N) :-
    transitions([Avant|Suite], Dernier, B, N0),
    (Avant=[_,Dernier], Apres=:=B -> N is N0+1 ; N=N0).

valeur(H, A, Poids, V) :-
    findall(T, (member(B-P, Poids), gains(H,A,B,G,_), T is P*G), Termes),
    sum_list(Termes,V).

gains(H,A,B,G1,G2) :-
    potentiel(H,1,A,P1), potentiel(H,2,B,P2),
    (A=:=B-1 -> G1 is P1+P2, G2=0
    ; B=:=A-1 -> G1=0, G2 is P1+P2
    ; G1=P1, G2=P2).

potentiel([Tour|Suite],Position,A,P) :-
    nth1(Position,Tour,A), !,
    potentiel(Suite,Position,A,Avant), P is Avant*A.
potentiel(_,_,A,A).
