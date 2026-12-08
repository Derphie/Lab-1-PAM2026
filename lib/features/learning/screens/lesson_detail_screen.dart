import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/learning_cubit.dart';

class LessonDetailScreen extends StatelessWidget {
  const LessonDetailScreen({super.key, required this.lessonId});
  final String lessonId;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detalii lecție')),
    body: BlocBuilder<LearningCubit, LearningState>(
      builder: (context, state) {
        final course = state.data;
        final matches = course?.lessons.where((e) => e.id == lessonId);
        if (course == null || matches == null || matches.isEmpty) {
          return const Center(child: Text('Lecția nu mai este disponibilă.'));
        }
        final lesson = matches.first;
        final favorite = state.favorites.contains(lesson.id);
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Container(
                  height: 190,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF0FF),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Icon(
                    lesson.locked
                        ? Icons.lock_outline
                        : Icons.play_lesson_outlined,
                    size: 72,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  course.courseTitle,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  lesson.title,
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(
                      avatar: const Icon(Icons.schedule, size: 18),
                      label: Text('${lesson.duration} min'),
                    ),
                    Chip(
                      label: Text(lesson.locked ? 'Blocată' : 'Disponibilă'),
                    ),
                    Chip(
                      label: Text(
                        lesson.completed ? 'Finalizată' : 'Nefinalizată',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'Despre lecție',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Text(
                  course.description.trim().isEmpty
                      ? 'Fișierul JSON nu include o descriere pentru acest curs sau pentru lecție.'
                      : course.description,
                ),
                const SizedBox(height: 16),
                Text(
                  lesson.locked
                      ? 'Lecția este marcată ca blocată în datele cursului.'
                      : 'Lecția este disponibilă. Fișierul furnizat nu conține un URL video, deci redarea video nu este disponibilă.',
                ),
                const SizedBox(height: 28),
                FilledButton.icon(
                  onPressed: state.savingFavorite
                      ? null
                      : () => context.read<LearningCubit>().toggleFavorite(
                          lesson.id,
                        ),
                  icon: Icon(favorite ? Icons.favorite : Icons.favorite_border),
                  label: Text(
                    favorite ? 'Elimină din favorite' : 'Adaugă la favorite',
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
