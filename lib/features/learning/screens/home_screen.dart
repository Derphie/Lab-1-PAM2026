import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/widgets/feedback_panel.dart';
import '../cubit/learning_cubit.dart';
import '../models/learning_data.dart';
import '../widgets/progress_card.dart';
import 'course_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(
    BuildContext context,
  ) => BlocListener<LearningCubit, LearningState>(
    listenWhen: (before, after) =>
        before.notice != after.notice && after.notice != null,
    listener: (context, state) =>
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(state.notice!))),
    child: Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.auto_stories_rounded),
            SizedBox(width: 10),
            Text('Learnspace'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Reîncarcă datele',
            onPressed: () => context.read<LearningCubit>().load(),
            icon: const Icon(Icons.refresh),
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
                icon: Icons.cloud_off_outlined,
                title: 'Încărcarea a eșuat',
                message: state.error ?? 'Nu există date.',
                actionLabel: 'Încearcă din nou',
                onAction: context.read<LearningCubit>().load,
              ),
            );
          }
          final data = state.data!;
          return RefreshIndicator(
            onRefresh: context.read<LearningCubit>().load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 780),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'SPAȚIUL TĂU DE ÎNVĂȚARE',
                          style: TextStyle(
                            letterSpacing: 2,
                            color: Color(0xFF697080),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          data.greeting,
                          style: Theme.of(context).textTheme.headlineLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          data.subtitle,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: Colors.blueGrey),
                        ),
                        const SizedBox(height: 24),
                        ProgressCard(
                          title: 'Ai învățat astăzi',
                          caption:
                              '${data.learnedMinutes} min din obiectivul de ${data.goalMinutes} min',
                          progress: data.dailyProgress,
                        ),
                        const SizedBox(height: 28),
                        Text(
                          'Continuă să înveți',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 14),
                        _CourseCard(
                          data: data,
                          onTap: () => _openCourse(context, false),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () => _openCourse(context, true),
                          icon: const Icon(Icons.favorite_border),
                          label: Text(
                            'Lecții favorite (${state.favorites.length})',
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          'Planul de învățare',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        ...data.plans.map(
                          (plan) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: ProgressCard(
                              title: plan.title,
                              caption:
                                  '${plan.completed} / ${plan.total} activități',
                              progress: plan.progress,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Date încărcate asincron din lab_v4.json',
                          style: TextStyle(
                            color: Colors.blueGrey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
  void _openCourse(BuildContext context, bool favorites) {
    final cubit = context.read<LearningCubit>();
    cubit.resetFilters();
    cubit.showFavorites(favorites);
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const CourseScreen()));
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.data, required this.onTap});
  final LearningData data;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    elevation: 0,
    color: const Color(0xFF5265DC),
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 170,
            width: double.infinity,
            child: Image.network(
              data.imageUrl,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => const ColoredBox(
                color: Color(0xFFDEE3FF),
                child: Center(
                  child: Icon(
                    Icons.school_outlined,
                    size: 64,
                    color: Color(0xFF5265DC),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.priceLabel.toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFFD8DEFF),
                    letterSpacing: 2,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  data.courseTitle,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${data.duration}  ·  ${data.lessons.length} lecții disponibile  ·  ★ ${data.rating}',
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 18),
                const Row(
                  children: [
                    Text(
                      'Explorează cursul',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Spacer(),
                    Icon(Icons.arrow_forward, color: Colors.white),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
