```markdown
# 📂 Project Structure

Ce document décrit l’organisation du projet Flutter, inspirée de la **Clean Architecture** et structurée par **features**.

---

## 🌐 Overview

```

src/
├── app/          # Bootstrap & configuration globale
├── core/         # Modules transversaux (réseau, shell, widgets communs, domain global)
├── features/     # Modules métier (feature-first)
└── main.dart     # Entrypoint principal

```

---

## 📦 App Layer (`src/app/`)

Contient tout ce qui est lié au **démarrage** et à la **configuration globale**.

- `app.dart` → point d’entrée de l’application (`MaterialApp.router`).
- `app_config.dart` → constantes et configuration (ex: base URL API).
- `app_services.dart` → injection de dépendances, singletons.
- `app_theme.dart` → définition du thème global.
- `theme_mode_provider.dart` → gestion du mode clair/sombre.
- `navigation/` → configuration globale des routes.

---

## 🛠 Core Layer (`src/core/`)

Partie **transversale** réutilisable entre toutes les features.  
⚠️ Ne contient **aucune logique métier spécifique**.

- `domain/` → entités ou enums globaux (ex: `User`).
- `network/` → client HTTP, interceptors, sérialisation JSON.
- `shell/` → layout global (navigation top/bottom bar).
- `widgets/` → composants UI génériques (boutons, cards, loaders, etc.).

---

## 🌱 Features Layer (`src/features/`)

Chaque **feature** vit dans son propre dossier.  
Structure interne recommandée :

```

features/
└── feature\_name/
├── data/           # Accès aux données
│   ├── dto/        # Data Transfer Objects (JSON ↔ Dart)
│   ├── sources/    # Remote/local data sources
│   └── xxx\_impl.dart  # Implémentations des repositories
│
├── domain/         # Logique métier
│   ├── entities/   # Entités (ex: Plant, Snapshot…)
│   ├── enums/      # Énumérations spécifiques
│   └── repository/ # Interfaces de repository
│
└── presentation/   # UI et état
├── pages/      # Pages complètes (écrans)
├── widgets/    # Composants UI spécifiques à la feature
└── providers/  # State management (Riverpod, Bloc…)

```

### 📌 Features actuelles
- **auth/** → login, inscription, gestion utilisateur.
- **community/** → fil social, posts, interactions.
- **garden/** → gestion des plantes (liste, détails, stats).
- **incident/** → gestion des incidents.
- **messages/** → messagerie interne.
- **plantState/** → état/suivi des plantes (mesures, historique).
- **settings/** → préférences utilisateur.

---

## 🧪 Tests (`/test/`)

- `test.dart` → point d’entrée pour les tests unitaires ou widget tests.
- Idéalement, la structure **miroite** celle des features pour une meilleure maintenabilité.

---

## ⚙️ Data Flow

```

UI (presentation)
↓
Repository (interface domain)
↓
RepositoryImpl (data)
↓
DataSource (remote/local)
↓
ApiClient / DB / Cache

```

- **UI** → utilise uniquement des **repositories (interfaces)**.  
- **RepositoryImpl** → transforme les **DTOs → entités métier**.  
- **DataSources** → s’occupent des appels API/DB.  
- **DTOs** → représentent le JSON Swagger, et ne sortent pas de `data/`.

---

## ✅ Règles clés

- `app/` = démarrage, config globale, routing.  
- `core/` = outils transversaux, pas de logique métier.  
- `features/` = organisation par domaine fonctionnel (`data/domain/presentation`).  
- `tests/` = miroirs des features pour fiabilité.  
```

---
