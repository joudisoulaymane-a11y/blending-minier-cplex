# blending-minier-cplex
# Blending minier - Optimisation discrète (PL / PNE, CPLEX)
 
Modélisation et résolution de problèmes de mélange (blending) de minerais de phosphate : composer un produit commercial qui respecte des spécifications chimiques au moindre coût, puis arbitrer entre coût et émissions de CO2. Les modèles (programmes linéaires et mixtes en nombres entiers) sont implémentés avec CPLEX (OPL).
 
> Projet réalisé à l'INSEA (filière Sciences de la Décision et Recherche Opérationnelle), module Optimisation discrète, 2025-2026. Le rapport complet est dans le dépôt : [`blending_minier.pdf`](blending_minier.pdf).
 
## Problème
 
Un site minier dispose de plusieurs stocks de phosphate de qualités différentes. Il faut décider quelles quantités mélanger pour obtenir un phosphate respectant des seuils de P2O5, de MgO (et de SiO2 pour le cas B), au coût minimal. Le projet comporte deux cas d'étude de complexité croissante.
 
---
 
## Cas A - Blending introductif (3 stocks)
 
**Objectif :** produire 1 000 t de phosphate avec P2O5 ≥ 28 % et MgO ≤ 1,5 %.
 
| Stock | Disponible (t) | Coût ($/t) | P2O5 (%) | MgO (%) |
|---|---|---|---|---|
| S1 | 800 | 45 | 30 | 1,2 |
| S2 | 500 | 40 | 26 | 1,0 |
| S3 | 700 | 35 | 25 | 2,0 |
 
**Modèle** (x_i = tonnes du stock i utilisées) :
 
$$
\begin{aligned}
\min\ & Z = 45x_1 + 40x_2 + 35x_3 \\
\text{s.c.}\ & x_1 + x_2 + x_3 = 1000 \\
& 0.30x_1 + 0.26x_2 + 0.25x_3 \ge 280 \\
& 0.012x_1 + 0.010x_2 + 0.020x_3 \le 15 \\
& x_1 \le 800,\ x_2 \le 500,\ x_3 \le 700,\ x_i \ge 0
\end{aligned}
$$
 
### Résultats et analyse de sensibilité
 
| Scénario | x1 / x2 / x3 (t) | Coût ($) | Variation |
|---|---|---|---|
| **Base** | 595,24 / 23,81 / 380,95 | 41 071,43 | - |
| P2O5 ≥ 29 % | 800 / 0 / 200 | 43 000 | +4,7 % |
| MgO ≤ 1,2 % (seuil durci) | 523,81 / 380,95 / 95,24 | 42 142,86 | +2,6 % |
| Stock S1 réduit de 50 % | - | infaisable | - |
| Chaque stock utilisé ≥ 30 % du mélange | 625 / 0 / 375 | 41 250 | +0,4 % |
 
- **P2O5 ≥ 29 % :** il faut saturer S1, le stock le plus riche en P2O5.
- **MgO ≤ 1,2 % :** le seuil plus strict impose davantage de S2, qui a la teneur en MgO la plus basse (1,0 %).
- **S1 réduit de 50 % :** plus aucun mélange ne permet d'atteindre 28 % de P2O5 avec 1 000 t.
- **Seuil minimal de 30 % par stock :** modélisé avec des variables binaires y_i (`x_i ≥ 300·y_i` et `x_i ≤ 1000·y_i`). Seuls S1 et S3 sont utilisés.
### Demande client irréalisable
 
Un client demande 500 t avec P2O5 ≥ 35 % et MgO ≤ 0,9 %. C'est impossible : la teneur maximale en P2O5 atteignable est 30 % (S1) et la teneur minimale en MgO est 1,0 % (S2). L'ensemble des qualités réalisables est l'enveloppe convexe des trois stocks dans le plan (P2O5, MgO), c'est-à-dire un triangle dont les sommets sont S1, S2 et S3.
 
---
 
## Cas B - Deux unités de mélange (5 stocks, 2 qualités)
 
**Objectif :** produire deux qualités commerciales, HG (500 t) et LG (700 t), à partir de 5 stocks, dans deux unités de mélange BU1 (300 t) et BU2 (1 000 t) aux coûts de mélange et aux émissions de CO2 différents (2 et 5 kg/t). Spécifications sur P2O5, MgO et SiO2. Les données complètes sont dans le rapport.
 
**Modèle** (x_ijk = tonnes du stock i utilisées pour la qualité j dans l'unité k) :
 
- **Objectif coût :** $\min \sum_{i,j,k} x_{ijk}\,(c_i + b_{jk})$, où $c_i$ est le coût du stock et $b_{jk}$ le coût de mélange.
- **Objectif émissions :** $\min \sum_{i,j,k} x_{ijk}\,E_k$, où $E_k$ est l'émission de l'unité k en kg de CO2 par tonne.
- **Contraintes :** disponibilité des stocks, satisfaction de la demande de chaque qualité, capacité des unités, et teneurs minimales (P2O5) ou maximales (MgO, SiO2) par qualité.
### Coût minimal contre émissions minimales
 
| Critère | Min coût | Min CO2 |
|---|---|---|
| Coût total ($) | 68 575 | ≈ 72 900 * |
| Émissions CO2 (kg) | 5 400 * | 5 100 |
| Utilisation de BU1 (t) | 200 | 300 |
| Utilisation de BU2 (t) | 1 000 | 900 |
 
\* Valeurs calculées à partir des allocations obtenues (200 × 2 + 1 000 × 5 kg ; coûts des stocks et de mélange de l'allocation min CO2).
 
- La minimisation du CO2 sature BU1 (2 kg/t, contre 5 kg/t pour BU2), dont la capacité est limitée à 300 t.
- La minimisation du coût utilise davantage BU2, dont les coûts de mélange sont plus bas.
- Il existe donc un **compromis coût / environnement**.
### Scénarios (objectif coût)
 
| Scénario | Résultat |
|---|---|
| P2O5 de HG relevé à 30 % | 69 575 $ (+1 000 $, soit +1,5 %) : plus de S1 nécessaire |
| Stock S3 réduit à 300 t | 68 575 $ inchangé : la solution n'utilise que 14,06 t de S3 |
| Pénalités faibles (24 $/t HG, 20 $/t LG) | 26 000 $ : il devient moins coûteux de ne rien produire |
| Pénalités élevées (1 000 $/t HG, 800 $/t LG) | 68 575 $ : la demande est entièrement satisfaite |
 
La pénalité de demande non satisfaite doit dépasser le coût marginal de production pour inciter à produire.
 
### Extensions formulées
 
- Borne supérieure sur les émissions totales ou moyennes de CO2.
- Coûts fixes d'activation des unités (variables binaires y_k) combinés aux contraintes environnementales.
- Spécifications vues comme des valeurs cibles : minimisation des écarts absolus, linéarisés avec des variables d'écart.
---
 
## Ce qu'il faut retenir
 
- Les stocks riches en P2O5 sont déterminants pour respecter les spécifications.
- Durcir une spécification (P2O5 plus élevé, MgO plus bas) augmente le coût et peut rendre le problème infaisable.
- Les contraintes opérationnelles (seuils minimaux, coûts fixes) nécessitent des variables binaires et complexifient le modèle.
- Coût et émissions de CO2 sont deux objectifs en conflit.
- Ces modèles s'appliquent à la planification de production minière, aux chaînes d'approvisionnement et aux décisions d'investissement (activation d'unités).
## Outils
 
- IBM ILOG CPLEX Optimization Studio (OPL)
- Techniques : programmation linéaire, programmation linéaire en nombres entiers (MILP), analyse de sensibilité, optimisation multi-objectifs
## Contenu du dépôt
 
- `blending_minier.pdf` : rapport complet (formulations, résultats, analyses)
- Modèles OPL (fichiers `.mod` et `.dat`) des cas A et B
## Exécuter les modèles
 
1. Ouvrir CPLEX Optimization Studio et créer un projet OPL.
2. Y ajouter les fichiers `.mod` et `.dat`, créer une configuration d'exécution, puis lancer la résolution.
Les modèles sont de petite taille (3 variables pour le cas A, 20 pour le cas B) : l'édition gratuite Community Edition de CPLEX suffit.
 
## Auteur
 
Soulaymane JOUDI - Élève-ingénieur INSEA, Sciences de la Décision et Recherche Opérationnelle
Contact : joudisoulaymane@gmail.com
 
