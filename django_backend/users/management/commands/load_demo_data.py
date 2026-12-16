"""Fill an empty database with everything the app needs for a demo.

    python manage.py load_demo_data

Creates the lessons (same as `load_lessons`), the sample tests and a demo
account. The account credentials come from DEMO_EMAIL / DEMO_PASSWORD and
default to the public demo values shown in README. Running it again changes
nothing that already exists.
"""

import os

from django.contrib.auth import get_user_model
from django.core.management import call_command
from django.core.management.base import BaseCommand
from django.db import transaction

from users.demo_data import DEMO_TESTS
from users.models import LanguageTest, Question, UserStats

DEFAULT_EMAIL = 'demo@polyglotjoy.app'
DEFAULT_PASSWORD = 'polyglot-demo'


def place_correct_answer(answers, position):
    """Move the first (correct) answer to `position`; return answers and its index."""
    correct, *others = answers
    index = position % len(answers)
    return others[:index] + [correct] + others[index:], index


class Command(BaseCommand):
    help = 'Загрузить уроки, тесты и демо-аккаунт'

    @transaction.atomic
    def handle(self, *args, **options):
        call_command('load_lessons', stdout=self.stdout)
        user = self._demo_user()

        created_tests = 0
        for test_data in DEMO_TESTS:
            test, is_new = LanguageTest.objects.get_or_create(
                title=test_data['title'],
                defaults={'description': test_data['description'], 'created_by': user},
            )
            created_tests += is_new
            if is_new:
                for position, (text, answers) in enumerate(test_data['questions']):
                    shuffled, correct_index = place_correct_answer(answers, position * 3 + 1)
                    Question.objects.create(test=test, text=text, answers=shuffled, correct_index=correct_index)

        self.stdout.write(self.style.SUCCESS(
            f'Tests ready: {len(DEMO_TESTS)} in total, {created_tests} created. Demo account: {user.email}'
        ))

    def _demo_user(self):
        User = get_user_model()
        email = os.environ.get('DEMO_EMAIL', DEFAULT_EMAIL)
        user, is_new = User.objects.get_or_create(
            username='demo', defaults={'email': email, 'first_name': 'Демо', 'last_name': 'Пользователь'},
        )
        if is_new:
            user.set_password(os.environ.get('DEMO_PASSWORD', DEFAULT_PASSWORD))
            user.save()
            UserStats.objects.get_or_create(user=user)
        return user
