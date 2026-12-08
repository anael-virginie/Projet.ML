# Analyse du jeu de données Covertype
**Dépôt GitHub :** [Projet.ML](https://github.com/anael-virginie/Projet.ML)

## 1. Exécution du projet

### Prérequis

- R
- Quarto
- Les packages R utilisés dans le projet.

### Exécution

1. Télécharger ou cloner le dépôt.
2. Vérifier que les données `covtype.data.gz` et `covtype.info` sont présentes dans le dossier `data/`.
3. Installer les packages R nécessaires.
4. Ouvrir le fichier `.qmd` et lancer le rendu (*Render*) pour générer le rapport HTML.

Les modèles déjà entraînés et sauvegardés au format `.rds` peuvent être réutilisés afin d'éviter de relancer les calculs.

## 2. Présentation du projet

Ce projet porte sur l'analyse du jeu de données [Covertype](https://archive.ics.uci.edu/dataset/31/covertype), issu de l'UCI Machine Learning Repository.

Il consiste à prédire sept types de couverts forestiers à partir de 54 variables topographiques, pédologiques et géographiques, en utilisant quatre méthodes de Machine Learning :

- LASSO
- Ridge
- Random Forest
- XGBoost

Le projet est réalisé en R et présenté sous la forme d'un rapport HTML généré avec Quarto.

---

**Auteurs :** Anaël Lenquette et Paul Laporte  
**Date :** Décembre 2026
