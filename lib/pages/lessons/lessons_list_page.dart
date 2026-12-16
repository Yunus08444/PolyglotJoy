import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/lesson_provider.dart';
import '../../widgets/error_view.dart';
import 'widgets/lesson_card.dart';

class LessonListPage extends StatefulWidget {
  const LessonListPage({super.key});

  @override
  State<LessonListPage> createState() => _LessonListPageState();
}

class _LessonListPageState extends State<LessonListPage> {
  @override
  void initState() {
    super.initState();
    // Load after the first frame: notifying listeners during build is not allowed
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<LessonProvider>().loadLessons(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LessonProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFF04225D),
      appBar: AppBar(
        title: const Text(
          'Мои уроки',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 24,
            letterSpacing: -0.5,
          ),
        ),
        backgroundColor: Colors.transparent,
        centerTitle: false,
      ),
      body: _body(provider),
    );
  }

  Widget _body(LessonProvider provider) {
    if (provider.isLoading && provider.lessons.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF818CF8)),
      );
    }
    if (provider.error != null) {
      return ErrorView(
        message: provider.error!,
        onRetry: provider.loadLessons,
        textColor: Colors.white70,
      );
    }
    if (provider.lessons.isEmpty) {
      return const Center(
        child: Text(
          'Пока нет доступных уроков',
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: provider.loadLessons,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: provider.lessons.length,
        itemBuilder: (context, index) {
          final lesson = provider.lessons[index];
          return LessonCard(
            lesson: lesson,
            onTap: () async {
              final completed = await Navigator.pushNamed(
                context,
                '/lesson_detail',
                arguments: lesson,
              );
              if (completed == true) provider.loadLessons();
            },
          );
        },
      ),
    );
  }
}
