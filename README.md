# 🎬 Movie Recommendation App

Application mobile **Flutter** de découverte et de recommandation de films. Elle s'appuie sur l'API **TMDb** et suit une **Clean Architecture** avec Riverpod.

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white)
![Riverpod](https://img.shields.io/badge/Riverpod-00B4AB?style=flat-square)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=flat-square&logo=firebase&logoColor=black)
![PHP](https://img.shields.io/badge/PHP-777BB4?style=flat-square&logo=php&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=flat-square&logo=mysql&logoColor=white)
![TMDb](https://img.shields.io/badge/TMDb%20API-01B4E4?style=flat-square&logo=themoviedatabase&logoColor=white)

---

## 📱 Aperçu

| Accueil | Détails du film | Recherche | Profil |
|---|---|---|---|
| <img src="home_screen.png" width="200"/> | <img src="movie_details_screen.png" width="200"/> | <img src="search_screen.png" width="200"/> | <img src="user_profile_screen.png" width="200"/> |

---

## ✨ Fonctionnalités

- 🏠 **Accueil** : films populaires, films et séries tendances, chargés depuis TMDb.
- 🔍 **Recherche** de films par titre ou par genre.
- 🎞️ **Fiche détaillée** d'un film, avec bande-annonce YouTube intégrée et avis des spectateurs.
- 🎯 **Recommandations** de films similaires.
- 📌 **Watchlist** : liste de films à voir.
- 🔐 **Authentification** : inscription et connexion (Firebase Auth, Google Sign-In, API PHP / MySQL).
- 👤 **Profil** utilisateur et **thème clair / sombre**.
- ⚡ **Expérience fluide** : images mises en cache et chargement en shimmer.

---

## 🏗️ Architecture

Le projet suit une **Clean Architecture** en trois couches :

```
lib/
├── core/config/          # Constantes (URL TMDb, clé fournie au lancement)
├── data/
│   ├── datasources/      # TMDb (distant) + stockage local
│   ├── models/           # Modèles JSON
│   └── repositories/     # Implémentations des dépôts
├── domain/
│   ├── entities/         # Movie, MovieDetails
│   └── repositories/     # Contrats (interfaces)
└── presentation/
    ├── providers/        # State management Riverpod
    ├── screens/          # Écrans (auth, accueil, recherche, détails, watchlist…)
    └── widgets/          # Composants réutilisables
backend/                  # API PHP (inscription / connexion, MySQL)
```

---

## 🚀 Lancer le projet

**Prérequis :** Flutter SDK, une clé API [TMDb](https://www.themoviedb.org/settings/api) et, pour le backend, PHP + MySQL (par exemple XAMPP).

```bash
git clone https://github.com/Abdellatif-ELHOBBI/movie-recommendation-app.git
cd movie-recommendation-app
flutter pub get

# La clé TMDb n'est pas stockée dans le code : on la passe au lancement
flutter run --dart-define=TMDB_API_KEY=votre_cle_tmdb
```

**Backend (optionnel) :** créez la base `movie_app_db` dans MySQL, puis servez le dossier `backend/` avec Apache/XAMPP.

---

## 👤 Auteur

**Abdellatif EL HOBBI**, élève ingénieur MGSI à l'ENSIASD
[LinkedIn](https://linkedin.com/in/abdellatif-el-hobbi) · [GitHub](https://github.com/Abdellatif-ELHOBBI)
