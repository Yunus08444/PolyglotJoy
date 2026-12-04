# PolyglotJoy

Mobile app for learning languages: short lessons with exercises, language tests with instant results,
and a personal profile with progress stats. Flutter client + Django REST API backend.

Team project made by two students.

## Features

- Registration and login with JWT (by email or username)
- Automatic access-token refresh: the API client catches `401`, refreshes the token once
  and replays all queued requests
- Tokens stored in `flutter_secure_storage`, `Authorization` header masked in logs
- Onboarding, home screen, lessons list and lesson detail with exercises
- Exercise history on the server, so a user does not get the same exercises again
- Language tests: list of tests, questions one by one, result screen with score
- Profile with photo upload and stats: completed lessons and tests, points, streak, level
- User preferences (native / learning language, level)
- Lesson and test content managed from the Django admin panel

## Tech stack

| Part | Technologies |
|---|---|
| Mobile client | Flutter, Dart, Provider, Dio, flutter_secure_storage, shared_preferences, image_picker |
| Backend | Python, Django 5, Django REST Framework, Simple JWT, django-cors-headers, Pillow |
| Database | SQLite (development) |

## Architecture

```
Flutter app ──HTTP/JSON──▶ Django REST API ──▶ SQLite
  pages / providers          users app: views, serializers, models
  services/api (Dio)         JWT auth (Simple JWT)
```

```
lib/
├── pages/          # screens: auth, home, lessons, tests, profile, settings, onboarding
├── providers/      # state (Provider): auth, tests
├── services/api/   # Dio client with token refresh, auth and test services
├── models/         # user, test, question
├── components/     # reusable buttons, cards, inputs, dialogs
└── routes/         # app routes
django_backend/
├── backend/        # Django settings and root URLs
└── users/          # models, serializers, API views, JWT views, admin
```

## API

| Method | Endpoint | Description |
|---|---|---|
| POST | `/api/users/` | Register (username, email, password) |
| POST | `/api/token/` | Log in, returns access + refresh JWT |
| POST | `/api/token/refresh/` | Refresh access token |
| GET / PATCH | `/api/users/me/` | Current user profile |
| GET / POST | `/api/users/me/stats/` | Progress stats |
| PATCH | `/api/users/me/preferences/` | Update languages and level |
| GET | `/api/lessons/` | Lessons list |
| GET | `/api/lessons/<id>/exercises/` | Exercises of a lesson |
| POST | `/api/lessons/<id>/complete/` | Mark lesson as completed |
| GET | `/api/tests/` | Tests list |
| GET | `/api/tests/<id>/questions/` | Questions of a test |

## Getting started

### Backend

```bash
cd django_backend
python -m venv .venv
.venv\Scripts\activate          # Windows
# source .venv/bin/activate     # macOS / Linux
pip install -r requirements.txt
python manage.py migrate
python manage.py createsuperuser   # to add lessons and tests in /admin
python manage.py runserver
```

### Flutter app

Set the server address in `lib/services/api/api_client.dart`
(for the Android emulator: `http://10.0.2.2:8000/api`), then:

```bash
flutter pub get
flutter run
```

## Team

| | Main contributions |
|---|---|
| [@Yunus08444](https://github.com/Yunus08444) | Flutter project setup, UI for auth, home, onboarding and tests; first version of the Django REST backend (models, JWT login by email, API) and connecting the app to it; lessons list and lesson detail screens |
| [@OsmonovMeder08](https://github.com/OsmonovMeder08) | Token refresh with request queue, user profiles and stats, lesson and test completion tracking, moving lesson content to the backend, exercise history |

## Possible improvements

- Move `SECRET_KEY`, `DEBUG` and allowed hosts to environment variables before deploying
- PostgreSQL and Docker for production
- More automated tests for the API
