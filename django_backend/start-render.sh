#!/bin/sh
# Free Render instances lose their disk on every restart, so the SQLite demo
# database is rebuilt here: migrate, then load lessons, tests and the demo account.
set -e
python manage.py migrate --noinput
python manage.py load_demo_data
exec gunicorn backend.wsgi:application --bind 0.0.0.0:"$PORT" --workers 2
