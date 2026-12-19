# Flaunt — stratégie fao pour le tournoi Prolog

Projet d’intelligence artificielle en L2 MIASHS à l’Université Grenoble Alpes, avril 2025. Équipe fao : FOFANA Mohamed, FALL Abdu, OUSSEYNOU Diagne (graphie du rapport).

[Rapport de l’équipe (PDF)](docs/Tournoi_Prolog.pdf) · [Stratégie en Prolog](fao.pl) · [Prolongement proposé en théorie des jeux](docs/theorie-des-jeux.md)

## Le jeu et notre choix

D’après la présentation de l’enseignant, la première version du jeu de Douglas Hofstadter s’appelle *Undercut*. Le tournoi utilise *Flaunt*, sa variante avec bonus de répétition. Pendant 100 manches, les deux agents choisissent simultanément un entier de 1 à 5. Répéter une valeur pour la troisième fois consécutive porte son gain potentiel à sa puissance trois. Si les deux nombres sont consécutifs, le plus petit remporte les deux gains potentiels ; sinon chacun reçoit le sien.

Notre idée : si l’autre joueur vient de choisir 4 ou 5, parier qu’il va recommencer. Au premier tour, fao tire uniformément entre 3 et 5. Dès le deuxième tour, si le dernier coup adverse vaut 4 ou 5, fao choisit la valeur juste en dessous avec une probabilité de branchement de 95 %. Dans les autres cas, il tire entre 3 et 5. Le tirage peut lui aussi produire le contre. Le rapport évoque une ouverture sur deux ou trois tours ; le listing n’impose qu’un premier coup aléatoire.

## Essayer la stratégie

Dans le dossier du dépôt, ouvrir SWI-Prolog avec `swipl -s fao.pl`, puis saisir par exemple :

```prolog
?- once(joue(fao, [], Coup)).
?- once(joue(fao, [[3,5]], Coup)).
```

L’historique commence par la manche la plus récente, sous la forme [mon coup, coup adverse]. Le moteur pédagogique retient la première solution de joue/3. Pour participer à son tournoi, insérer les clauses du fichier dans la section JOUEURS du moteur fourni en cours, ajouter fao à inscrits/1 puis lancer go. Le fichier fao.pl est une transcription du listing de l’équipe ; le moteur et ses trois joueurs de référence relèvent du support de cours.
