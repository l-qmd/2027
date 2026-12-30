# Become Better

*Small actions. Lasting progress.*

> **État : lot 1, jamais compilé.** Le code a été écrit sans SDK Flutter.
> La première exécution de la CI dira s'il reste des erreurs.

## Obtenir l'APK avec GitHub Actions

1. Crée un dépôt vide (privé si tu veux) sur GitHub.
2. Dans le dossier du projet :

       git init -b main
       git add .
       git commit -m "Lot 1"
       git remote add origin URL_DU_DEPOT
       git push -u origin main

3. Onglet **Actions** → dernière exécution **Android** → artefact `become-better-apk`.
4. Décompresse, copie `app-debug.apk` sur le téléphone et installe-le
   (autoriser l'installation depuis cette source).

Chaque exécution signe l'APK de debug avec une nouvelle clé : pour installer une
nouvelle version, il faut désinstaller l'ancienne, **ce qui efface les données**.
Une clé de signature stable est à mettre en place avant un usage quotidien.

## Lancer en local (Flutter 3.27.4, SDK Android)

    flutter create --platforms=android --org com.darkhi --project-name become_better .
    rm test/widget_test.dart
    flutter pub get
    dart run build_runner build --delete-conflicting-outputs
    flutter run
    flutter test
    flutter build apk --debug

## Contenu du lot 1

- Objectifs : créer, modifier, supprimer, statuts, détail et historique.
- Habitudes : types, fréquences, minimum / idéal, intention, obstacle et plan.
- Aujourd'hui : validation, 5 statuts, correction des jours passés, reprise douce.
- Base Drift/SQLite locale, thèmes clair et sombre (selon le système).

## Règles de calcul

- Taux = complètes / (complètes + partielles + manquées).
- Repos, reports et jours sans saisie ne sont pas des échecs.
- Jour actif = au moins une réalisation complète ou partielle.

## Pas encore fait

| Lot | Contenu |
|-----|---------|
| 2 | Onboarding, Profil (thème), export/import JSON, suppression des données |
| 3 | Progression (graphiques fl_chart, calendrier) |
| 4 | Bilans hebdo, mensuel, annuel, export PDF, journal |
| 5 | Notifications |

Limites actuelles : la planification passée est recalculée avec les réglages
actuels de l'habitude (pas encore d'historique de planning).
