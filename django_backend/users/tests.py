from datetime import date, timedelta
from io import StringIO

from django.contrib.auth import get_user_model
from django.core.management import call_command
from rest_framework import status
from rest_framework.test import APITestCase

from .lesson_content import LESSON_EXERCISES
from .models import (
    LanguageTest,
    Lesson,
    Question,
    UserLessonCompletion,
    UserLessonExerciseHistory,
    UserProfile,
    UserStats,
)

User = get_user_model()
PASSWORD = 'Strong-pass-123'
FIRST_LESSON = 'Урок 1: Основы'


def make_user(username='aida', email='aida@example.com', with_stats=True):
    user = User.objects.create_user(username=username, email=email, password=PASSWORD)
    if with_stats:
        UserStats.objects.create(user=user)
    return user


class RegistrationAndLoginTests(APITestCase):
    def test_register_creates_stats_and_profile(self):
        response = self.client.post('/api/users/', {
            'username': 'aida', 'email': 'aida@example.com', 'password': PASSWORD,
        })

        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        self.assertNotIn('password', response.data)
        user = User.objects.get(username='aida')
        self.assertTrue(user.check_password(PASSWORD))
        self.assertTrue(UserStats.objects.filter(user=user).exists())
        self.assertTrue(UserProfile.objects.filter(user=user).exists())

    def test_email_is_required_and_unique(self):
        make_user()

        no_email = self.client.post('/api/users/', {'username': 'a', 'password': PASSWORD})
        duplicate = self.client.post('/api/users/', {
            'username': 'other', 'email': 'AIDA@example.com', 'password': PASSWORD,
        })

        self.assertEqual(no_email.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertIn('email', no_email.data)
        self.assertEqual(duplicate.status_code, status.HTTP_400_BAD_REQUEST)

    def test_short_password_is_rejected(self):
        response = self.client.post('/api/users/', {
            'username': 'aida', 'email': 'aida@example.com', 'password': '123',
        })

        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)

    def test_login_with_username_or_email(self):
        make_user()

        for login in ('aida', 'AIDA@example.com'):
            response = self.client.post('/api/token/', {'username': login, 'password': PASSWORD})
            self.assertEqual(response.status_code, status.HTTP_200_OK, login)
            self.assertIn('access', response.data)
            self.assertIn('refresh', response.data)

    def test_wrong_password(self):
        make_user()

        response = self.client.post('/api/token/', {'username': 'aida', 'password': 'wrong'})

        self.assertEqual(response.status_code, status.HTTP_401_UNAUTHORIZED)

    def test_refresh_token(self):
        make_user()
        tokens = self.client.post('/api/token/', {'username': 'aida', 'password': PASSWORD}).data

        response = self.client.post('/api/token/refresh/', {'refresh': tokens['refresh']})

        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertIn('access', response.data)

    def test_jwt_gives_access_to_protected_endpoints(self):
        make_user()
        access = self.client.post(
            '/api/token/', {'username': 'aida', 'password': PASSWORD},
        ).data['access']

        self.client.credentials(HTTP_AUTHORIZATION=f'Bearer {access}')

        self.assertEqual(self.client.get('/api/users/me/').data['username'], 'aida')


class AuthRequiredTests(APITestCase):
    def test_protected_endpoints_need_a_token(self):
        for url in ('/api/users/me/', '/api/users/me/stats/', '/api/lessons/', '/api/tests/'):
            self.assertEqual(
                self.client.get(url).status_code, status.HTTP_401_UNAUTHORIZED, url,
            )


class ProfileTests(APITestCase):
    def setUp(self):
        self.user = make_user()
        self.client.force_authenticate(self.user)

    def test_update_name(self):
        response = self.client.patch('/api/users/me/', {'first_name': 'Aida'})

        self.assertEqual(response.data['first_name'], 'Aida')
        self.user.refresh_from_db()
        self.assertEqual(self.user.first_name, 'Aida')

    def test_stats_are_created_on_first_request(self):
        user = make_user('admin', 'admin@example.com', with_stats=False)
        self.client.force_authenticate(user)

        response = self.client.get('/api/users/me/stats/')

        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data['total_points'], 0)

    def test_progress_update(self):
        response = self.client.post(
            '/api/users/me/stats/',
            {'points_earned': 30, 'completed_test': True},
            format='json',
        )

        self.assertEqual(response.data['total_points'], 30)
        self.assertEqual(response.data['completed_tests'], 1)
        self.assertEqual(response.data['completed_lessons'], 0)

    def test_progress_update_rejects_bad_points(self):
        for points in ('10', -5, 10**6, True):
            response = self.client.post(
                '/api/users/me/stats/', {'points_earned': points}, format='json',
            )
            self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST, points)

        self.assertEqual(UserStats.objects.get(user=self.user).total_points, 0)

    def test_preferences(self):
        response = self.client.patch(
            '/api/users/me/preferences/', {'current_language': 'Немецкий', 'level': 'A2'},
        )

        self.assertEqual(response.data['current_language'], 'Немецкий')
        self.assertEqual(response.data['level'], 'A2')


class LessonTests(APITestCase):
    def setUp(self):
        call_command('load_lessons', stdout=StringIO())
        self.user = make_user()
        self.client.force_authenticate(self.user)
        self.lesson = Lesson.objects.get(title=FIRST_LESSON)

    def test_load_lessons_creates_every_lesson_once(self):
        call_command('load_lessons', stdout=StringIO())

        self.assertEqual(Lesson.objects.count(), len(LESSON_EXERCISES))
        self.assertEqual(Lesson.objects.first().title, FIRST_LESSON)

    def test_list_shows_completion(self):
        UserLessonCompletion.objects.create(user=self.user, lesson=self.lesson)

        response = self.client.get('/api/lessons/')

        completed = {row['title']: row['is_completed'] for row in response.data}
        self.assertTrue(completed[FIRST_LESSON])
        self.assertEqual(sum(completed.values()), 1)

    def test_complete_lesson_counts_once(self):
        url = f'/api/lessons/{self.lesson.id}/complete/'

        self.client.post(url)
        response = self.client.post(url)

        self.assertTrue(response.data['completed'])
        self.assertEqual(UserStats.objects.get(user=self.user).completed_lessons, 1)

    def test_complete_lesson_without_stats_row(self):
        user = make_user('admin', 'admin@example.com', with_stats=False)
        self.client.force_authenticate(user)

        response = self.client.post(f'/api/lessons/{self.lesson.id}/complete/')

        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(UserStats.objects.get(user=user).completed_lessons, 1)

    def test_unknown_lesson(self):
        self.assertEqual(self.client.post('/api/lessons/9999/complete/').status_code, 404)
        self.assertEqual(self.client.get('/api/lessons/9999/exercises/').status_code, 404)

    def test_exercises_do_not_repeat_until_all_were_shown(self):
        total = len(LESSON_EXERCISES[FIRST_LESSON])
        url = f'/api/lessons/{self.lesson.id}/exercises/?limit=5'

        seen = []
        for _ in range(total // 5):
            seen += [exercise['question'] for exercise in self.client.get(url).data]

        self.assertEqual(len(seen), len(set(seen)))
        history = UserLessonExerciseHistory.objects.get(user=self.user, lesson=self.lesson)
        self.assertEqual(len(history.seen_indexes), len(seen))

    def test_exercise_limit_is_clamped(self):
        url = f'/api/lessons/{self.lesson.id}/exercises/'

        self.assertEqual(len(self.client.get(url + '?limit=0').data), 1)
        self.assertEqual(len(self.client.get(url + '?limit=abc').data), 12)
        self.assertEqual(
            len(self.client.get(url + '?limit=1000').data), len(LESSON_EXERCISES[FIRST_LESSON]),
        )

    def test_lesson_without_exercises(self):
        lesson = Lesson.objects.create(title='Новый урок', order=99)

        response = self.client.get(f'/api/lessons/{lesson.id}/exercises/')

        self.assertEqual(response.status_code, status.HTTP_404_NOT_FOUND)


class LanguageTestTests(APITestCase):
    def setUp(self):
        call_command('load_lessons', stdout=StringIO())
        self.user = make_user()
        self.client.force_authenticate(self.user)

    def test_lessons_are_offered_as_tests_when_there_are_none(self):
        response = self.client.get('/api/tests/')

        self.assertEqual(len(response.data), len(LESSON_EXERCISES))
        self.assertEqual(response.data[0]['questions_count'], len(LESSON_EXERCISES[FIRST_LESSON]))

    def test_questions_built_from_lesson_have_the_right_answer(self):
        lesson = Lesson.objects.get(title=FIRST_LESSON)
        by_question = {item['question']: item['answer'] for item in LESSON_EXERCISES[FIRST_LESSON]}

        questions = self.client.get(f'/api/tests/{lesson.id}/questions/').data

        self.assertEqual(len(questions), len(by_question))
        for question in questions:
            self.assertEqual(
                question['answers'][question['correct_index']], by_question[question['text']],
            )

    def test_tests_from_the_admin_take_priority(self):
        test = LanguageTest.objects.create(title='Глаголы', created_by=self.user)
        Question.objects.create(test=test, text='go → ?', answers=['went', 'goed'], correct_index=0)

        tests = self.client.get('/api/tests/').data
        questions = self.client.get(f'/api/tests/{test.id}/questions/').data

        self.assertEqual([item['title'] for item in tests], ['Глаголы'])
        self.assertEqual(tests[0]['questions_count'], 1)
        self.assertEqual(questions[0]['answers'][questions[0]['correct_index']], 'went')

    def test_unknown_test(self):
        response = self.client.get('/api/tests/9999/questions/')

        self.assertEqual(response.status_code, status.HTTP_404_NOT_FOUND)



class TestCompletionTests(APITestCase):
    def setUp(self):
        self.user = make_user()
        self.client.force_authenticate(self.user)
        self.test = LanguageTest.objects.create(title='Глаголы', created_by=self.user)
        for word in ['go', 'see', 'eat', 'run']:
            Question.objects.create(test=self.test, text=word, answers=['a', 'b'], correct_index=0)
        self.url = f'/api/tests/{self.test.id}/complete/'

    def complete(self, correct):
        return self.client.post(self.url, {'correct': correct}, format='json')

    def test_first_result_counts_the_test_and_gives_points(self):
        response = self.complete(3)

        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data['points_earned'], 30)
        self.assertEqual(response.data['stats']['completed_tests'], 1)
        self.assertEqual(response.data['stats']['total_points'], 30)

    def test_retake_gives_points_only_for_improvement(self):
        self.complete(3)
        worse = self.complete(1)
        better = self.complete(4)

        self.assertEqual(worse.data['points_earned'], 0)
        self.assertEqual(better.data['points_earned'], 10)
        self.assertEqual(better.data['best_score'], 4)
        self.assertEqual(better.data['stats']['completed_tests'], 1)
        self.assertEqual(better.data['stats']['total_points'], 40)

    def test_score_above_question_count_is_rejected(self):
        for value in [5, -1, True, '3']:
            self.assertEqual(self.complete(value).status_code, status.HTTP_400_BAD_REQUEST, value)

    def test_unknown_test(self):
        response = self.client.post('/api/tests/9999/complete/', {'correct': 1}, format='json')
        self.assertEqual(response.status_code, status.HTTP_404_NOT_FOUND)

    def test_login_required(self):
        self.client.force_authenticate(None)
        self.assertEqual(self.complete(1).status_code, status.HTTP_401_UNAUTHORIZED)

class StreakTests(APITestCase):
    """A day of study extends the streak, a missed day starts it over."""

    TODAY = date(2026, 12, 16)

    def setUp(self):
        self.stats = make_user().stats

    def test_first_activity_starts_a_streak(self):
        self.stats.record_activity(self.TODAY)

        self.assertEqual(self.stats.streak_days, 1)
        self.assertEqual(self.stats.current_streak(self.TODAY), 1)

    def test_second_activity_on_the_same_day_changes_nothing(self):
        self.stats.record_activity(self.TODAY)
        self.stats.record_activity(self.TODAY)

        self.assertEqual(self.stats.streak_days, 1)

    def test_next_day_extends_the_streak(self):
        for offset in range(3):
            self.stats.record_activity(self.TODAY + timedelta(days=offset))

        self.assertEqual(self.stats.streak_days, 3)

    def test_missed_day_restarts_the_streak(self):
        self.stats.record_activity(self.TODAY)
        self.stats.record_activity(self.TODAY + timedelta(days=1))
        self.stats.record_activity(self.TODAY + timedelta(days=3))

        self.assertEqual(self.stats.streak_days, 1)

    def test_shown_streak_drops_to_zero_after_a_missed_day(self):
        self.stats.record_activity(self.TODAY)

        self.assertEqual(self.stats.current_streak(self.TODAY + timedelta(days=1)), 1)
        self.assertEqual(self.stats.current_streak(self.TODAY + timedelta(days=2)), 0)

    def test_completing_a_lesson_counts_as_activity(self):
        call_command('load_lessons', stdout=StringIO())
        self.client.force_authenticate(self.stats.user)
        lesson = Lesson.objects.get(title=FIRST_LESSON)

        self.client.post(f'/api/lessons/{lesson.id}/complete/')
        response = self.client.get('/api/users/me/stats/')

        self.assertEqual(response.data['streak_days'], 1)
        self.assertEqual(response.data['completed_lessons'], 1)


class DemoDataTests(APITestCase):
    def test_load_demo_data_creates_everything_once(self):
        for _ in range(2):
            call_command('load_demo_data', stdout=StringIO())
        self.assertEqual(Lesson.objects.count(), len(LESSON_EXERCISES))
        self.assertEqual(LanguageTest.objects.count(), 3)
        self.assertEqual(User.objects.filter(username='demo').count(), 1)
        for question in Question.objects.all():
            self.assertEqual(len(question.answers), 4)
            self.assertLess(question.correct_index, 4)

    def test_correct_answers_are_not_always_first(self):
        call_command('load_demo_data', stdout=StringIO())
        positions = set(Question.objects.values_list('correct_index', flat=True))
        self.assertGreater(len(positions), 1)

    def test_demo_account_can_log_in(self):
        call_command('load_demo_data', stdout=StringIO())
        response = self.client.post(
            '/api/token/', {'username': 'demo@polyglotjoy.app', 'password': 'polyglot-demo'}, format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertIn('access', response.data)

    def test_health_check(self):
        response = self.client.get('/health/')
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.json(), {'status': 'ok'})
