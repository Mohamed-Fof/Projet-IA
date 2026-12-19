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

## Expérience réalisée après le tournoi

La [variante apprenante](fao_apprenant.pl) compte les transitions observées entre deux coups adverses consécutifs. Sachant le dernier coup adverse, elle attribue à chaque réponse possible un poids égal à son nombre d’observations plus un. Elle choisit le coup qui maximise son **propre gain attendu à la prochaine manche**, en appliquant les règles de répétition et de capture. Les ex æquo sont tirés au sort.

### Protocole reproductible

Depuis la racine, avec SWI-Prolog (version testée : 11.0.3) :

```sh
swipl -q -s experiences/comparer.pl -g main -t halt
```

Le [banc d’essai](experiences/comparer.pl) compare trois candidats : fao, la variante apprenante et un témoin qui joue toujours 4. Chacun rencontre sept adversaires pendant 100 manches avec les mêmes 31 paires de graines, en séparant les tirages de l’adversaire de ceux du candidat. Chaque comparaison porte sur les points obtenus par deux candidats contre un même adversaire. Une graine différente ne crée aucune diversité si toutes les décisions sont déterministes.

### Ce que montrent les résultats

| Adversaire | Essais où la variante marque plus que fao (sur 31) |
|---|---:|
| Tirage uniforme | 31 |
| Toujours 3 | 0 |
| Toujours 4 | 27 |
| Copie du dernier coup | 31 |
| Cycle de 1 à 5 | 31 |
| Alternance 4 puis 2 | 31 |
| fao | 29 |

Le contrôle décisif est le joueur « toujours 4 » : **la variante obtient exactement son score dans les 217 comparaisons**. Les bonus exponentiels rendent la poursuite d’une série très attractive. Le lissage laisse un poids positif aux coups adverses jamais observés : même si l’adversaire joue constamment 3, le modèle attribue encore une chance de gain à la répétition du 4. En réalité, le 3 capture ses points à chaque tour. Sur ce profil, le score médian de la variante est zéro, contre 1 530 pour fao. Le test met donc en évidence une faiblesse de la meilleure réponse à un tour ; il ne démontre aucun avantage dû à l’apprentissage sur ce panel.

[Résultats complets en CSV](experiences/resultats.csv). Pour la suite : tester une règle de sortie lorsque les gains prévus restent élevés mais que plusieurs gains réalisés sont nuls, puis l’évaluer contre de nouveaux adversaires, y compris un joueur qui change de comportement en cours de partie.
