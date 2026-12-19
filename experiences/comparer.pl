% Depuis la racine : swipl -q -s experiences/comparer.pl -g main -t halt
:- use_module('../fao_apprenant', []).
:- ensure_loaded('../fao').
:- use_module(library(lists)).

agent(fao,H,A) :- once(joue(fao,H,A)).
agent(apprenant,H,A) :- fao_apprenant:joue(fao_apprenant,H,A).
agent(uniforme,_,A) :- random_between(1,5,A).
agent(constant3,_,3).
agent(constant4,_,4).
agent(copie,[],A) :- random_between(1,5,A).
agent(copie,[[_,A]|_],A).
agent(alterne42,H,A) :- length(H,N), (0 is N mod 2 -> A=4 ; A=2).
agent(cycle,H,A) :- length(H,N), A is 1+N mod 5.

% Deux flux aléatoires séparés : le candidat ne décale pas les tirages adverses.
partie(J,B,S,Total) :-
    set_random(seed(S)), getrand(R1), T is S+10000,
    set_random(seed(T)), getrand(R2),
    manches(100,J,B,[],[],R1,R2,0,Total).
manches(0,_,_,_,_,_,_,Total,Total) :- !.
manches(N,J,B,H,I,R1,R2,Score,Total) :-
    setrand(R1), agent(J,H,A), getrand(S1),
    setrand(R2), agent(B,I,C), getrand(S2),
    fao_apprenant:gains(H,A,C,G,_), Suivant is Score+G, M is N-1,
    manches(M,J,B,[[A,C]|H],[[C,A]|I],S1,S2,Suivant,Total).

main :-
    fao_apprenant:gains([[5,4],[2,4]],3,4,67,0),
    fao_apprenant:gains([[4,5],[4,2]],4,3,0,67),
    fao_apprenant:gains([],2,5,2,5),
    fao_apprenant:poids([[1,4],[1,3],[1,4]],3,2),
    writeln('adversaire,fao_mediane,apprenant_mediane,meilleur,egal,moins_bon,mieux_que_constant4,egal_a_constant4'),
    forall(member(B,[uniforme,constant3,constant4,copie,cycle,alterne42,fao]), bilan(B)).
bilan(B) :-
    findall(X-Y,(between(1,31,S),partie(fao,B,S,X),partie(apprenant,B,S,Y)),P),
    findall(X,member(X-_,P),Xs), findall(Y,member(_-Y,P),Ys),
    msort(Xs,L),msort(Ys,M),nth1(16,L,U),nth1(16,M,V),
    findall(1,(member(A-C,P),C>A),Plus),length(Plus,W),
    findall(1,(member(A-A,P)),Egaux),length(Egaux,E),D is 31-W-E,
    findall(K,(between(1,31,S),nth1(S,P,_-Y),partie(constant4,B,S,Z),compare(K,Y,Z)),Comparaisons),
    include(==((>)),Comparaisons,Superieurs), length(Superieurs,CW),
    include(==((=)),Comparaisons,Identiques), length(Identiques,CE),
    format('~w,~d,~d,~d,~d,~d,~d,~d~n',[B,U,V,W,E,D,CW,CE]).
