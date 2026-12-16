# Rapport d’équilibrage

Généré par `dart run bin/simulate.dart 12000` en 40 s.

- Manches simulées : **20019** (dont 8000 pour comparer les bots)
- Actions contrôlées une par une : **871278**
- Erreurs (carte perdue ou en double, tour incohérent, blocage) : **0**
- Manches terminées à la limite de temps : 252 (2.1 %)

## Par mode

| Mode | Manches | Tours (moy.) | Tours (max) | Durée moy. | Limite de temps |
|---|---|---|---|---|---|
| classic | 990 | 47.2 | 147 | 4 min 33 | 0.0 % |
| colors | 992 | 46.5 | 102 | 4 min 36 | 0.0 % |
| turbo | 992 | 46.2 | 91 | 4 min 27 | 9.2 % |
| survival | 2059 | 34.7 | 115 | 3 min 22 | 0.0 % |
| tournament | 986 | 46.9 | 125 | 4 min 31 | 0.0 % |
| president | 1200 | 54.8 | 109 | 5 min 08 | 0.0 % |
| extreme | 1200 | 58.4 | 165 | 5 min 42 | 1.4 % |
| duel | 1200 | 12.3 | 25 | 1 min 15 | 0.0 % |
| teams | 1200 | 59.1 | 140 | 5 min 40 | 0.0 % |
| custom | 1200 | 62.0 | 163 | 6 min 21 | 12.0 % |

## Par nombre de joueurs

| Joueurs | Manches | Tours (moy.) | Tours (max) | Durée moy. | Limite de temps |
|---|---|---|---|---|---|
| 2 | 2284 | 12.7 | 101 | 1 min 17 | 0.0 % |
| 3 | 1368 | 24.2 | 114 | 2 min 24 | 0.1 % |
| 4 | 1697 | 36.1 | 141 | 3 min 32 | 0.4 % |
| 5 | 1366 | 48.0 | 152 | 4 min 43 | 1.5 % |
| 6 | 1837 | 58.6 | 160 | 5 min 41 | 1.8 % |
| 7 | 1500 | 68.4 | 163 | 6 min 38 | 4.0 % |
| 8 | 1967 | 77.8 | 165 | 7 min 29 | 6.6 % |

La durée suppose 4 à 7 secondes par action.

## Niveaux des bots (une table, un bot de chaque niveau)

| Niveau | Victoires | Part |
|---|---|---|
| easy | 1395 | 17.4 % |
| normal | 1653 | 20.7 % |
| hard | 2153 | 26.9 % |
| expert | 2799 | 35.0 % |

## Avantage de siège (4 joueurs)

| Siège | Part des victoires |
|---|---|
| siège 1 | 24.8 % |
| siège 2 | 25.1 % |
| siège 3 | 24.6 % |
| siège 4 | 25.6 % |

## Pouvoirs (table de 4, mode classique)

« Vainqueur » : part des manches où le gagnant a joué ce pouvoir au moins une fois.

| Pouvoir | Utilisations par manche | Vainqueur |
|---|---|---|
| attack | 1.55 | 28.8 % |
| swap | 1.49 | 27.6 % |
| reverse | 1.58 | 28.5 % |
| block | 1.59 | 29.7 % |
| domination | 1.59 | 43.1 % |
| shield | 0.99 | 20.5 % |
| chaos | 1.50 | 17.9 % |
| steal | 1.63 | 38.5 % |
