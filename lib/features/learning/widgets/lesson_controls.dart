import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/learning_cubit.dart';

class LessonControls extends StatefulWidget {
  const LessonControls({super.key});
  @override
  State<LessonControls> createState() => _LessonControlsState();
}

class _LessonControlsState extends State<LessonControls> {
  late final TextEditingController _search;
  @override
  void initState() {
    super.initState();
    _search = TextEditingController(
      text: context.read<LearningCubit>().state.query,
    );
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<LearningCubit, LearningState>(
        listenWhen: (previous, next) => previous.query != next.query,
        listener: (context, state) {
          if (_search.text != state.query) {
            _search.value = TextEditingValue(
              text: state.query,
              selection: TextSelection.collapsed(offset: state.query.length),
            );
          }
        },
        builder: (context, state) {
          final cubit = context.read<LearningCubit>();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _search,
                onChanged: cubit.search,
                decoration: InputDecoration(
                  hintText: 'Caută o lecție',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: state.query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Șterge căutarea',
                          icon: const Icon(Icons.close),
                          onPressed: () => cubit.search(''),
                        ),
                ),
              ),
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final filter in LessonFilter.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(switch (filter) {
                            LessonFilter.all => 'Toate',
                            LessonFilter.available => 'Disponibile',
                            LessonFilter.locked => 'Blocate',
                            LessonFilter.completed => 'Finalizate',
                          }),
                          selected: state.filter == filter,
                          onSelected: (_) => cubit.setFilter(filter),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FilterChip(
                    avatar: const Icon(Icons.favorite_border, size: 17),
                    label: const Text('Doar favorite'),
                    selected: state.favoritesOnly,
                    onSelected: cubit.showFavorites,
                  ),
                  DropdownButton<LessonSort>(
                    value: state.sort,
                    underline: const SizedBox.shrink(),
                    onChanged: (value) {
                      if (value != null) cubit.setSort(value);
                    },
                    items: const [
                      DropdownMenuItem(
                        value: LessonSort.original,
                        child: Text('Ordine originală'),
                      ),
                      DropdownMenuItem(
                        value: LessonSort.title,
                        child: Text('Titlu A–Z'),
                      ),
                      DropdownMenuItem(
                        value: LessonSort.shortest,
                        child: Text('Durată crescătoare'),
                      ),
                      DropdownMenuItem(
                        value: LessonSort.longest,
                        child: Text('Durată descrescătoare'),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          );
        },
      );
}
