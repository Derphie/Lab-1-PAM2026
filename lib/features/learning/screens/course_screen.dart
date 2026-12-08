import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/widgets/feedback_panel.dart';
import '../cubit/learning_cubit.dart';
import '../widgets/lesson_card.dart';
import '../widgets/lesson_controls.dart';
import 'lesson_detail_screen.dart';

class CourseScreen extends StatelessWidget {
  const CourseScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Lecțiile cursului'),
      actions: [
        IconButton(
          tooltip: 'Resetează filtrele',
          onPressed: context.read<LearningCubit>().resetFilters,
          icon: const Icon(Icons.filter_alt_off_outlined),
        ),
      ],
    ),
    body: BlocBuilder<LearningCubit, LearningState>(
      builder: (context, state) {
        if (state.status == LoadStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.status == LoadStatus.error || state.data == null) {
          return Center(
            child: FeedbackPanel(
              icon: Icons.error_outline,
              title: 'Date indisponibile',
              message: state.error ?? 'Nu există date.',
              actionLabel: 'Reîncearcă',
              onAction: context.read<LearningCubit>().load,
            ),
          );
        }
        final data = state.data!;
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data.courseTitle,
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${data.duration} · ★ ${data.rating} · ${data.priceLabel}',
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${data.declaredLessonCount} lecții în sumarul cursului; ${data.lessons.length} incluse în fișierul JSON.',
                          style: const TextStyle(
                            color: Colors.blueGrey,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 24),
                        const LessonControls(),
                        const SizedBox(height: 16),
                        Text(
                          '${state.visibleLessons.length} din ${data.lessons.length} lecții',
                          style: const TextStyle(color: Colors.blueGrey),
                        ),
                      ],
                    ),
                  ),
                ),
                if (state.status == LoadStatus.empty)
                  SliverToBoxAdapter(
                    child: FeedbackPanel(
                      icon: Icons.search_off,
                      title: 'Nicio lecție găsită',
                      message: data.lessons.isEmpty
                          ? 'Fișierul nu conține lecții.'
                          : 'Schimbă căutarea sau filtrele. Poți adăuga lecții la favorite folosind inima.',
                      actionLabel: 'Resetează filtrele',
                      onAction: context.read<LearningCubit>().resetFilters,
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList.builder(
                      itemCount: state.visibleLessons.length,
                      itemBuilder: (context, index) {
                        final lesson = state.visibleLessons[index];
                        final cubit = context.read<LearningCubit>();
                        return LessonCard(
                          lesson: lesson,
                          index: data.lessons.indexOf(lesson) + 1,
                          favorite: state.favorites.contains(lesson.id),
                          onFavorite: state.savingFavorite
                              ? null
                              : () => cubit.toggleFavorite(lesson.id),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  LessonDetailScreen(lessonId: lesson.id),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ),
          ),
        );
      },
    ),
  );
}
