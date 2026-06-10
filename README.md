# Projet Desktop - Gestionnaire de tâches avancé

Application desktop développée avec Flutter dans le cadre du projet final.

L’objectif est de créer une application de gestion de tâches avancée avec une architecture propre, une persistance locale, une navigation par sidebar, un thème clair/sombre et des raccourcis clavier.

## Fonctionnalités principales

* Création de projets
* Affichage des tâches par projet
* Création de tâches associées à un projet
* Liste des tâches du jour
* Liste des tâches de la semaine
* Recherche de tâches
* Suppression de tâches avec confirmation
* Thème clair / sombre persistant
* Persistance locale des données avec `shared_preferences`
* Configuration de la fenêtre desktop avec `window_manager`
* Tests unitaires avec `mockito`
* Workflow GitHub Actions pour les tests et le build

## Raccourcis clavier

| Raccourci  | Action                               |
| ---------- | ------------------------------------ |
| `Ctrl + N` | Créer une nouvelle tâche             |
| `Ctrl + F` | Afficher / masquer la recherche      |
| `Ctrl + D` | Basculer entre thème clair et sombre |

## Technologies utilisées

* Flutter
* Dart
* Riverpod
* Freezed
* JSON Serializable
* Shared Preferences
* Window Manager
* Mockito
* GitHub Actions

## Architecture du projet

Le projet suit une architecture en plusieurs couches :

```txt
lib/
├── core/
├── domain/
│   ├── entities/
│   └── repositories/
├── applications/
│   └── providers/
├── infrastructure/
│   └── repositories/
└── presentations/
    ├── pages/
    ├── widgets/
    └── theme/
```

## Installation

Cloner le projet :

```bash
git clone <url-du-repository>
cd Projet_Desktop_Yanice
```

Installer les dépendances :

```bash
flutter pub get
```

Générer les fichiers nécessaires à Freezed :

```bash
dart run build_runner build --delete-conflicting-outputs
```

Lancer l’application sur Windows :

```bash
flutter run -d windows
```

## Tests

Lancer les tests unitaires :

```bash
flutter test
```

Analyser le projet :

```bash
flutter analyze
```

## Build Windows

Créer un build Windows :

```bash
flutter build windows
```

Le build généré se trouve dans :

```txt
build/windows/x64/runner/Release/
```

## CI/CD

Un workflow GitHub Actions est présent dans :

```txt
.github/workflows/flutter-ci.yml
```

Il permet de lancer automatiquement :

* l’installation des dépendances ;
* la génération des fichiers ;
* l’analyse du projet ;
* les tests unitaires ;
* le build Windows.

## Auteur

Projet réalisé par Yanice Hourcade.
