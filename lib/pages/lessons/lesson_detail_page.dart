import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/lesson.dart';
import '../../providers/lesson_provider.dart';
import '../../widgets/error_view.dart';
import 'widgets/exercise_view.dart';
import 'widgets/lesson_header.dart';
import 'widgets/lesson_result_view.dart';

/// Opened with a [Lesson] as the route argument.
class LessonDetailPage extends StatelessWidget {
  const LessonDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final lesson = ModalRoute.of(context)?.settings.arguments;
    if (lesson is! Lesson) {
      return Scaffold(
        appBar: AppBar(title: const Text('Урок')),
        body: const Center(child: Text('Урок не найден')),
      );
    }

    return ChangeNotifierProvider(
      create: (context) =>
          LessonSession(lesson: lesson, api: context.read<LessonProvider>().api)
            ..load(),
      child: const _LessonView(),
    );
  }
}

class _LessonView extends StatefulWidget {
  const _LessonView();

  @override
  State<_LessonView> createState() => _LessonViewState();
}

class _LessonViewState extends State<_LessonView> {
  final _scroll = ScrollController();
  bool _collapsed = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      // The header is 320 px tall; past ~250 px only the toolbar is visible
      final collapsed = _scroll.offset > 250;
      if (collapsed != _collapsed) setState(() => _collapsed = collapsed);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<LessonSession>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      body: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            stretch: true,
            backgroundColor: Colors.transparent,
            leading: Container(
              margin: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.95),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: IconButton(
                tooltip: 'Назад',
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: Color(0xFF1A1A2E),
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            // The big header already shows the title; repeat it only once collapsed
            title: _collapsed ? Text(session.lesson.title) : null,
            flexibleSpace: FlexibleSpaceBar(
              background: LessonHeader(lesson: session.lesson),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 30,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: _body(session),
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(LessonSession session) {
    if (session.isLoading) {
      return const SizedBox(
        height: 280,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (session.error != null) {
      return ErrorView(
        message: session.error!,
        onRetry: session.load,
        icon: Icons.error_outline_rounded,
      );
    }
    if (session.exercises.isEmpty) {
      return const Text(
        'Для этого урока пока нет упражнений.',
        style: TextStyle(fontSize: 16, color: Color(0xFF6B7280)),
      );
    }
    if (session.isFinished) {
      return LessonResultView(
        session: session,
        onDone: () async {
          await session.complete();
          if (mounted) Navigator.pop(context, true);
        },
      );
    }
    return ExerciseView(session: session);
  }
}
