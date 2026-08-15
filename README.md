# TechMarket Pro

Application Flutter e-commerce connectée à une API REST réelle, avec authentification JWT, cache local, mode hors-ligne et Clean Architecture.

## Sommaire

- [Fonctionnalités](#fonctionnalités)
- [Architecture](#architecture)
- [API utilisée](#api-utilisée)
- [Installation](#installation)
- [Tests](#tests)
- [CI/CD](#cicd)
- [Compte de démonstration](#compte-de-démonstration)

## Fonctionnalités

**Obligatoires**
- Authentification JWT (login / register / logout) avec refresh token automatique
- 3 écrans de données issues d'une API REST : Catalogue, Détail produit, Profil (+ Favoris en bonus)
- Cache local des données (Hive) — chargement quasi instantané au retour dans l'app
- Mode hors-ligne : bandeau "Hors-ligne" + affichage automatique des données en cache si le réseau est coupé
- Gestion d'erreurs réseau avec messages utilisateur clairs (jamais de stack trace affichée)

**Bonus ajoutés**
- Recherche de produits en temps réel (avec repli sur le cache filtré hors-ligne)
- Favoris persistés localement, indépendants du réseau
- Pull-to-refresh sur le catalogue
- Loading skeleton (shimmer) au lieu d'un écran vide pendant le chargement
- Tokens stockés dans le stockage sécurisé du système (Android Keystore / iOS Keychain), jamais en clair
- Thème Material 3 sur-mesure (Space Grotesk + navy/cyan/amber) — identité visuelle propre à TechMarket
- Pipeline CI/CD GitHub Actions : lint, format, tests avec couverture, build APK automatique

## Architecture

Clean Architecture en **Feature-First**, trois couches par fonctionnalité :

```
lib/
├── core/                     # Transverse : réseau, thème, erreurs, storage
│   ├── network/               # DioClient + AuthInterceptor (injection + refresh token)
│   ├── storage/                # HiveService (cache) + SecureStorageService (tokens)
│   ├── error/                  # Exceptions (data) → Failures (domain/presentation)
│   └── theme/
├── features/
│   ├── auth/
│   │   ├── domain/             # Entités, contrats de repository, use cases
│   │   ├── data/                # Modèles, datasources (remote/local), implémentation
│   │   └── presentation/        # Providers Riverpod, écrans
│   ├── products/                # Même structure : domain / data / presentation
│   ├── favorites/                # Bonus
│   └── profile/
└── main.dart / app.dart
```

**Flux de données** : `UI → Provider (Riverpod) → UseCase → Repository → DataSource (remote ou local)`.
Le repository décide, selon la connectivité, s'il interroge l'API ou sert le cache — l'UI n'a jamais
à connaître cette logique.

**Repository pattern** : chaque repository (`ProductRepositoryImpl`, `AuthRepositoryImpl`) implémente
une interface définie dans `domain/`, ce qui permet de le tester unitairement en mockant les
datasources (voir [Tests](#tests)).

**Gestion des erreurs** : les datasources lèvent des `Exception` typées (`ServerException`,
`NetworkException`, `CacheException`...). Les repositories les capturent et les transforment en
`Failure` (type `Either<Failure, T>` via `fpdart`), que la présentation affiche sous forme de message
clair, sans jamais laisser fuiter une exception technique jusqu'à l'utilisateur.

## API utilisée

[DummyJSON](https://dummyjson.com) — API REST publique et réelle offrant :
- une authentification JWT complète (`/auth/login`, `/auth/refresh`, `/auth/me`),
- un catalogue de produits avec recherche (`/products`, `/products/search`).

> **Limitation connue** : DummyJSON simule la création de compte (`POST /users/add`) sans persister
> réellement l'utilisateur ni délivrer de JWT pour ce nouveau compte — comportement documenté de cette
> API de test. L'écran d'inscription est pleinement fonctionnel et appelle l'endpoint réel ; pour tester
> l'authentification JWT de bout en bout (y compris le refresh token), utilise le compte de démonstration
> ci-dessous.

## Installation

Projet développé et testé depuis un terminal **Termux** (Android) + éditeur **ACode**, sans machine de
build locale — la compilation/tests s'exécutent via GitHub Actions (voir `.github/workflows/ci.yml`).

```bash
# 1. Cloner le dépôt
git clone https://github.com/<ton-username>/techmarket_pro.git
cd techmarket_pro

# 2. Installer les dépendances
flutter pub get

# 3. Lancer l'app (émulateur/appareil connecté)
flutter run
```

Aucune clé d'API n'est requise : DummyJSON est un service public gratuit.

## Tests

10 tests unitaires sur la couche repository (auth + products), avec mocks via `mocktail` :
couvre le succès réseau, le repli sur cache hors-ligne, les erreurs serveur et les échecs
d'authentification.

```bash
flutter test --coverage
```

## CI/CD

Chaque push sur `main` déclenche automatiquement :
1. Vérification du formatage (`dart format`)
2. Analyse statique (`flutter analyze`)
3. Tests unitaires avec rapport de couverture
4. Build d'un APK debug (artifact téléchargeable depuis l'onglet Actions)

## Compte de démonstration

Pré-rempli sur l'écran de connexion :

| Champ | Valeur |
|---|---|
| Nom d'utilisateur | `emilys` |
| Mot de passe | `emilyspass` |

---

Développé par Cheick — projet de certification Flutter (app connectée à un backend réel).
