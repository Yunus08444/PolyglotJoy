import random

from django.db.models import F
from rest_framework import generics, permissions, status
from rest_framework.response import Response
from rest_framework.views import APIView

from .lesson_content import LESSON_EXERCISES
from .models import (
    LanguageTest,
    Lesson,
    Question,
    UserLessonCompletion,
    UserLessonExerciseHistory,
    UserProfile,
    UserStats,
    UserTestCompletion,
)
from .serializers import LessonSerializer, UserRegisterSerializer, UserSerializer, UserStatsSerializer
from .test_serializers import LanguageTestSerializer, QuestionSerializer

# One answer is worth a few points; a larger value means a broken or forged request
MAX_POINTS_PER_REQUEST = 1000
POINTS_PER_CORRECT_ANSWER = 10


def get_rotating_lesson_exercises(*, user, lesson, limit):
    exercises = LESSON_EXERCISES.get(lesson.title, [])
    if not exercises:
        return []

    total_count = len(exercises)
    limit = max(1, min(limit, total_count))

    history, _ = UserLessonExerciseHistory.objects.get_or_create(
        user=user,
        lesson=lesson,
        defaults={'seen_indexes': []},
    )

    seen_indexes = [
        index for index in history.seen_indexes
        if isinstance(index, int) and 0 <= index < total_count
    ]
    all_indexes = list(range(total_count))
    unseen_indexes = [index for index in all_indexes if index not in seen_indexes]

    if len(unseen_indexes) >= limit:
        selected_indexes = random.sample(unseen_indexes, limit)
        next_seen_indexes = seen_indexes + selected_indexes
    else:
        selected_indexes = list(unseen_indexes)
        remaining_needed = limit - len(selected_indexes)
        reset_pool = [index for index in all_indexes if index not in selected_indexes]
        random.shuffle(reset_pool)
        carry_over_indexes = reset_pool[:remaining_needed]
        selected_indexes.extend(carry_over_indexes)
        next_seen_indexes = carry_over_indexes

    random.shuffle(selected_indexes)
    history.seen_indexes = next_seen_indexes
    history.save(update_fields=['seen_indexes', 'updated_at'])

    return [exercises[index] for index in selected_indexes]

class UserRegisterView(generics.CreateAPIView):
    serializer_class = UserRegisterSerializer
    permission_classes = [permissions.AllowAny]

class CurrentUserView(generics.RetrieveUpdateAPIView):
    serializer_class = UserSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_object(self):
        return self.request.user

    def update(self, request, *args, **kwargs):
        user = self.get_object()
        if 'first_name' in request.data:
            user.first_name = request.data['first_name']
        if 'last_name' in request.data:
            user.last_name = request.data['last_name']
        user.save()

        # Handle photo upload
        if 'photo' in request.FILES:
            profile, created = UserProfile.objects.get_or_create(user=user)
            profile.photo = request.FILES['photo']
            profile.save()

        return Response(UserSerializer(user, context={'request': request}).data)

class LessonListView(generics.ListAPIView):
    queryset = Lesson.objects.all()
    serializer_class = LessonSerializer
    permission_classes = [permissions.IsAuthenticated]

class LessonCompleteView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request, lesson_id):
        try:
            lesson = Lesson.objects.get(id=lesson_id)
        except Lesson.DoesNotExist:
            return Response({'error': 'Урок не найден'}, status=status.HTTP_404_NOT_FOUND)

        completion, created = UserLessonCompletion.objects.get_or_create(
            user=request.user,
            lesson=lesson
        )

        stats, _ = UserStats.objects.get_or_create(user=request.user)
        stats.record_activity()
        if created:
            stats.completed_lessons = F('completed_lessons') + 1
        stats.save()

        return Response({'completed': True, 'lesson': LessonSerializer(lesson, context={'request': request}).data})

class LessonExercisesView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request, lesson_id):
        try:
            lesson = Lesson.objects.get(id=lesson_id)
        except Lesson.DoesNotExist:
            return Response({'error': 'Урок не найден'}, status=status.HTTP_404_NOT_FOUND)

        exercises = LESSON_EXERCISES.get(lesson.title, [])
        if not exercises:
            return Response({'error': 'Для этого урока пока нет упражнений'}, status=status.HTTP_404_NOT_FOUND)

        limit = request.query_params.get('limit')
        try:
            limit = int(limit) if limit is not None else 12
        except ValueError:
            limit = 12

        selected = get_rotating_lesson_exercises(
            user=request.user,
            lesson=lesson,
            limit=limit,
        )

        return Response(selected)


class LanguageTestListView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request):
        queryset = LanguageTest.objects.filter(questions__isnull=False).distinct()
        if queryset.exists():
            serializer = LanguageTestSerializer(queryset, many=True)
            return Response(serializer.data)

        fallback_tests = []
        for lesson in Lesson.objects.all():
            exercises = LESSON_EXERCISES.get(lesson.title, [])
            if exercises:
                fallback_tests.append({
                    'id': lesson.id,
                    'title': lesson.title,
                    'description': lesson.subtitle or lesson.description,
                    'questions_count': len(exercises),
                })

        return Response(fallback_tests)


class LanguageTestQuestionsView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request, test_id):
        queryset = Question.objects.filter(test_id=test_id)
        if queryset.exists():
            questions = list(queryset)
            random.shuffle(questions)
            serializer = QuestionSerializer(questions, many=True)
            return Response(serializer.data)

        lesson = Lesson.objects.filter(id=test_id).first()
        if lesson is None:
            return Response({'error': 'Тест не найден'}, status=status.HTTP_404_NOT_FOUND)

        exercises = LESSON_EXERCISES.get(lesson.title, [])
        if not exercises:
            return Response({'error': 'Для этого теста пока нет вопросов'}, status=status.HTTP_404_NOT_FOUND)

        selected_exercises = get_rotating_lesson_exercises(
            user=request.user,
            lesson=lesson,
            limit=len(exercises),
        )

        questions = []
        for index, exercise in enumerate(selected_exercises, start=1):
            answers = list(exercise.get('options', []))
            answer = exercise.get('answer')
            try:
                correct_index = answers.index(answer)
            except ValueError:
                correct_index = 0

            questions.append({
                'id': index,
                'text': exercise.get('question', ''),
                'answers': answers,
                'correct_index': correct_index,
            })

        return Response(questions)

class LanguageTestCompleteView(APIView):
    """Save a finished test: the best score per test, counted once in the stats.

    Points are given only for answers above the previous best, so retaking
    the same test cannot be used to collect points.
    """

    permission_classes = [permissions.IsAuthenticated]

    def post(self, request, test_id):
        test = LanguageTest.objects.filter(id=test_id).first()
        if test is None:
            return Response({'error': 'Тест не найден'}, status=status.HTTP_404_NOT_FOUND)

        total = test.questions.count()
        correct = request.data.get('correct')
        if isinstance(correct, bool) or not isinstance(correct, int) or not 0 <= correct <= total:
            return Response({'correct': f'Целое число от 0 до {total}.'}, status=status.HTTP_400_BAD_REQUEST)

        completion, first_time = UserTestCompletion.objects.get_or_create(
            user=request.user, test=test, defaults={'score': 0},
        )
        improvement = max(0, correct - completion.score)
        if improvement:
            completion.score = correct
            completion.save(update_fields=['score'])

        stats, _ = UserStats.objects.get_or_create(user=request.user)
        stats.record_activity()
        stats.total_points = F('total_points') + improvement * POINTS_PER_CORRECT_ANSWER
        if first_time:
            stats.completed_tests = F('completed_tests') + 1
        stats.save()
        stats.refresh_from_db()

        return Response({
            'best_score': completion.score,
            'total': total,
            'points_earned': improvement * POINTS_PER_CORRECT_ANSWER,
            'stats': UserStatsSerializer(stats).data,
        })


class UserStatsView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request):
        stats, _ = UserStats.objects.get_or_create(user=request.user)
        return Response(UserStatsSerializer(stats).data)

    def post(self, request):
        points = request.data.get('points_earned', 0)
        # bool is a subclass of int, so it is rejected explicitly
        if isinstance(points, bool) or not isinstance(points, int) or not 0 <= points <= MAX_POINTS_PER_REQUEST:
            return Response(
                {'points_earned': f'Целое число от 0 до {MAX_POINTS_PER_REQUEST}.'},
                status=status.HTTP_400_BAD_REQUEST,
            )

        stats, _ = UserStats.objects.get_or_create(user=request.user)
        # F() expressions keep counters correct when two requests arrive at once
        stats.total_points = F('total_points') + points
        if request.data.get('completed_lesson'):
            stats.completed_lessons = F('completed_lessons') + 1
        if request.data.get('completed_test'):
            stats.completed_tests = F('completed_tests') + 1
        stats.save()
        stats.refresh_from_db()
        return Response(UserStatsSerializer(stats).data)

class UserPreferencesView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def patch(self, request):
        stats, created = UserStats.objects.get_or_create(user=request.user)

        if 'current_language' in request.data:
            stats.current_language = request.data['current_language']
        if 'learning_language' in request.data:
            stats.learning_language = request.data['learning_language']
        if 'level' in request.data:
            stats.level = request.data['level']

        stats.save()
        serializer = UserStatsSerializer(stats)
        return Response(serializer.data)
