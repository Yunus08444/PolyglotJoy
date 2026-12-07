"""Create a Lesson for every lesson in users/lesson_content.py.

Exercises are looked up by lesson title, so a fresh database needs these rows
before the app shows anything:

    python manage.py load_lessons

Running it again only adds lessons that are missing.
"""

from django.core.management.base import BaseCommand

from users.lesson_content import LESSON_EXERCISES
from users.models import Lesson


class Command(BaseCommand):
    help = 'Создать уроки для упражнений из lesson_content.py'

    def handle(self, *args, **options):
        created = 0
        for order, (title, exercises) in enumerate(LESSON_EXERCISES.items(), start=1):
            _, is_new = Lesson.objects.get_or_create(
                title=title,
                defaults={'order': order, 'subtitle': f'{len(exercises)} упражнений'},
            )
            created += is_new
        self.stdout.write(self.style.SUCCESS(
            f'Lessons ready: {len(LESSON_EXERCISES)} in total, {created} created.'
        ))
