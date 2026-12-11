# Wassalni Mobile

Application mobile native Flutter pour le covoiturage. Elle comprend l’authentification, le profil utilisateur, la recherche et la publication de trajets, les réservations, les décisions du conducteur et les notifications intégrées.

## Fonctionnalités

- Inscription, connexion et réinitialisation du mot de passe via Supabase Auth.
- Lecture du profil dans `utilisateurs`, associé au même UUID que le compte Auth.
- Recherche et publication de trajets, ainsi que consultation des trajets publiés.
- Réservation de plusieurs places, acceptation ou annulation par le conducteur et remise en disponibilité des places annulées.
- Notifications dans l’application et validation de l’embarquement par code secret à usage unique.
- **Amélioration prévue :** ajouter la vérification de l’embarquement par QR code. La vérification actuelle utilise le code secret; la génération et le scan QR ne sont pas encore implémentés.

Les écritures et certaines lectures nécessitent les fonctions RPC, tables, droits et politiques RLS correspondants dans Supabase. L’application ne lance pas automatiquement les scripts SQL.

## Architecture

Le code est organisé par fonctionnalité sous `lib/features/`. Lorsqu’une fonctionnalité le justifie, elle suit la séparation Clean Architecture :

```text
presentation -> domain <- data
```

- `presentation/` contient les écrans, widgets et providers Riverpod.
- `domain/` contient les modèles et contrats de repositories, sans dépendance à Flutter ou Supabase.
- `data/` implémente les repositories Supabase et convertit les réponses en modèles typés.

### Organisation de `lib/`

```text
lib/
  app.dart
  main.dart
  core/
    config/       Configuration Supabase
    errors/       Erreurs applicatives et conversion des erreurs backend
    network/      Client de base de données
    router/       Routes et redirections selon la session
    theme/        Thème et tokens visuels
    utils/        Services transverses
    widgets/      Composants UI partagés
  features/
    auth/          Inscription, connexion et session Supabase
    bookings/      Demandes, décisions conducteur et embarquement
    dashboard/     Tableau de bord et navigation principale
    notifications/ Liste des notifications et état de lecture
    profile/       Lecture du profil utilisateur
    rides/         Modèles et accès aux données des trajets
    trajets/       Écrans de recherche, publication et mes trajets
```

Riverpod assemble les repositories et l’état asynchrone. GoRouter gère les routes et protège les écrans authentifiés. `core/` fournit les services transverses sans contenir de logique propre aux trajets ou réservations.

### Cycle d’une réservation

1. Le passager réserve une ou plusieurs places via `wassalni_reserver_trajet`.
2. Le conducteur est identifié depuis `trajets.conducteur_id`; son ID n’est pas dupliqué dans `reservations`.
3. Le conducteur consulte les demandes et les accepte ou les annule. L’annulation libère les places.
4. À l’acceptation, le passager reçoit une notification contenant un code secret.
5. Le conducteur vérifie ce code à l’embarquement. Le backend limite les tentatives et empêche la réutilisation du code.

Les fonctions d’écriture utilisées sont `wassalni_reserver_trajet`, `wassalni_publier_trajet`, `wassalni_lister_demandes_conducteur`, `wassalni_decider_reservation` et `wassalni_verifier_embarquement`. Elles doivent dériver l’identité avec `auth.uid()` et appliquer les contrôles côté serveur. Les notifications doivent être protégées par des politiques RLS limitées à leur destinataire.

## Prérequis et lancement

- Flutter stable 3.47.6 et Dart 3.13.5, ou une version stable compatible plus récente.
- Une cible Android ou iOS configurée.

Depuis la racine du dépôt :

```powershell
flutter pub get
flutter run
```

L’application utilise les valeurs Supabase définies dans la configuration du projet. Elles peuvent être remplacées au lancement :

```powershell
flutter run `
  --dart-define=SUPABASE_URL=https://your-project.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=your-public-publishable-key
```

La clé publishable est visible côté client : elle ne doit jamais être remplacée par une clé `service_role`. La sécurité des données repose sur les politiques RLS et les fonctions RPC du projet Supabase. Le profil de `public.utilisateurs` doit utiliser le même UUID que `auth.users.id` pour satisfaire la clé étrangère des réservations.

## Vérification

```powershell
flutter analyze
flutter test
```

## Design

Le thème clair, les composants partagés et les tokens se trouvent dans `lib/core/theme/` et `lib/core/widgets/`. Les polices DM Sans et Bricolage Grotesque sont incluses localement avec leurs licences OFL. Voir [ARCHITECTURE.md](ARCHITECTURE.md) pour les choix techniques et les frontières de sécurité.
