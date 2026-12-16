# PolyglotJoy

[![CI](https://github.com/Yunus08444/PolyglotJoy/actions/workflows/ci.yml/badge.svg)](https://github.com/Yunus08444/PolyglotJoy/actions/workflows/ci.yml)
[![Deploy web demo](https://github.com/Yunus08444/PolyglotJoy/actions/workflows/deploy-web.yml/badge.svg)](https://github.com/Yunus08444/PolyglotJoy/actions/workflows/deploy-web.yml)

Mobile app for learning languages: short lessons with exercises, language tests with instant results,
and a personal profile with progress stats. Flutter client + Django REST API backend.

Team project made by two students.

## Live demo

**[yunus08444.github.io/PolyglotJoy](https://yunus08444.github.io/PolyglotJoy/)** — the web build of the
same Flutter app. Press **«Войти в демо-аккаунт»** on the login screen, no registration needed.

- API: [polyglotjoy-api.onrender.com](https://polyglotjoy-api.onrender.com/health/) (Django on Render, free plan)
- The free server sleeps when idle, so the first login can take up to a minute
- The demo database is rebuilt on every restart: lessons, 3 tests and the demo account are loaded again,
  and accounts you register there are temporary

| Login | Home | Lesson |
|---|---|---|
| ![Login](docs/screenshots/login.png) | ![Home](docs/screenshots/home.png) | ![Lesson](docs/screenshots/lesson.png) |

| Test question | Result | Profile |
|---|---|---|
| ![Question](docs/screenshots/question.png) | ![Result](docs/screenshots/result.png) | ![Profile](docs/screenshots/profile.png) |

## Features

- Registration and login with JWT (by email or username)
- Automatic access-token refresh: the API client catches `401`, refreshes the token once
  and replays all queued requests
- Tokens stored in `flutter_secure_storage`, `Authorization` header masked in logs
- Onboarding, home screen, lessons list and lesson detail with exercises
- Exercise history on the server, so a user does not get the same exercises again
- Language tests: list of tests, questions one by one, result screen with score
- Test results saved on the server: best score per test, points only for beating your previous best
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
| POST | `/api/tests/<id>/complete/` | Save a result (`{"correct": 12}`), returns points earned |
| GET | `/health/` | Health check for the hosting platform |

## Getting started

### Backend

```bash
cd django_backend
python -m venv .venv
.venv\Scripts\activate          # Windows
# source .venv/bin/activate     # macOS / Linux
pip install -r requirements.txt
python manage.py migrate
python manage.py load_demo_data    # 8 lessons, 3 tests and the demo account (demo@polyglotjoy.app / polyglot-demo)
python manage.py createsuperuser   # optional: to add tests in /admin
python manage.py runserver
```

### Flutter app

The app talks to `http://127.0.0.1:8000/api` (`http://10.0.2.2:8000/api` on the Android emulator).
Another server is passed at build time:

```bash
flutter pub get
flutter run
flutter run -d chrome --dart-define=API_BASE_URL=https://polyglotjoy-api.onrender.com/api
```

### Configuration

Development works without any settings. On a server set:

| Variable | Purpose |
|---|---|
| `DJANGO_DEBUG` | `false` in production |
| `DJANGO_SECRET_KEY` | required when debug is off |
| `DJANGO_ALLOWED_HOSTS` | comma-separated host names |
| `DJANGO_CORS_ALLOWED_ORIGINS` | only needed for a web build of the app |
| `DATABASE_URL` | e.g. a PostgreSQL URL; SQLite file when not set |
| `SERVE_MEDIA` | `true` to let Django serve uploaded photos (demo without a file server) |

### Deployment

- `render.yaml` describes the API service; `start-render.sh` runs migrations and `load_demo_data`
  before gunicorn. Static files are served by WhiteNoise.
- `.github/workflows/deploy-web.yml` builds the Flutter web app on every push to `main`
  and publishes it to GitHub Pages.

## Tests

```bash
cd django_backend
python manage.py test        # 34 API tests: auth, profile, stats, lessons, tests, results, demo data

cd ..
flutter analyze
flutter test                 # model parsing tests
```

The backend tests cover registration and validation, JWT login by username or email and token
refresh, protected endpoints, progress updates (including rejected values), lesson completion
counted once, exercise rotation without repeats, and building tests from lesson content.
GitHub Actions runs ruff, the Django tests, `flutter analyze` and `flutter test` on every push.

## Team

| | Main contributions |
|---|---|
| [@Yunus08444](https://github.com/Yunus08444) | Flutter project setup, UI for auth, home, onboarding and tests; first version of the Django REST backend (models, JWT login by email, API) and connecting the app to it; lessons list and lesson detail screens |
| [@OsmonovMeder08](https://github.com/OsmonovMeder08) | Token refresh with request queue, user profiles and stats, lesson and test completion tracking, moving lesson content to the backend, exercise history |

## Possible improvements

- Docker for local development
- Check test answers on the server instead of sending `correct_index` to the client
- Widget tests for the main screens
