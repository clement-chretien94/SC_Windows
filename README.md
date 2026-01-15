# StrasEvent – Windows Packager

Ce dépôt a pour unique objectif de **packager l’application StrasEvent pour Windows** en assemblant le code provenant de deux autres dépôts :

- **StrasEvent Back** : backend de l’application
- **StrasEvent Web** : frontend web de l’application

Il ne contient **aucun code métier** propre à l’application.

## 🎯 Objectif

- Récupérer les versions appropriées du **backend** et du **frontend**
- Les assembler dans une structure compatible Windows
- Contient un script d’installation `install.bat`
- Fournir un package prêt à être déployé sur un poste Windows

## 📦 Contenu du dépôt

- Scripts de packaging
- Configuration CI
- Modèles de fichiers Windows (`.bat`)
- **Aucune logique applicative**

Les sources sont récupérées automatiquement lors du processus de CI (via clone du dernier tag).

## ⚙️ CI / CD

Une pipeline CI est configurée pour :

1. Récupérer le code du backend et du frontend
2. Construire les artefacts nécessaires
3. Assembler l’application dans une structure Windows
5. Dépose le package et l'installeur dans un bucket S3 (AWS)

## 🪟 Installation (Windows)

Télécharger l'installeur depuis le bucket S3 :
https://strascode-distribution.s3.eu-west-3.amazonaws.com/strasevent_installer.bat

Ensuite, double-cliquer sur l'installeur.

Le script se charge de :
- Copier les fichiers nécessaires
- Configurer l’environnement
- Lancer les services requis

## 🛠️ Développement

Ce dépôt est destiné uniquement à :
- Modifier la logique de packaging
- Adapter la structure Windows
- Faire évoluer la CI

Toute modification fonctionnelle doit être faite dans :
- SC_back
- SC_web
- SC_mobile

## 👥 Auteurs

Projet StrasCode - Université de Strasbourg

---
**Dernière mise à jour:** Janvier 2026