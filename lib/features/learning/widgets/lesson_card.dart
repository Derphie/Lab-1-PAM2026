import 'package:material_ui/material_ui.dart';

import '../models/learning_data.dart';

class LessonCard extends StatelessWidget {
  const LessonCard({
    super.key,
    required this.lesson,
    required this.index,
    required this.favorite,
    required this.onTap,
    required this.onFavorite,
  });
  final Lesson lesson;
  final int index;
  final bool favorite;
  final VoidCallback onTap;
  final VoidCallback? onFavorite;
  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 12),
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: const Color(0xFFEEF0FF),
        child: lesson.locked
            ? const Icon(Icons.lock_outline, size: 20)
            : Text(index.toString().padLeft(2, '0')),
      ),
      title: Text(
        lesson.title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${lesson.duration} min · ${lesson.locked
            ? 'Blocată'
            : lesson.completed
            ? 'Finalizată'
            : 'Disponibilă'}',
      ),
      trailing: IconButton(
        tooltip: favorite ? 'Elimină din favorite' : 'Adaugă la favorite',
        onPressed: onFavorite,
        icon: Icon(
          favorite ? Icons.favorite : Icons.favorite_border,
          color: favorite ? const Color(0xFFE66A82) : null,
        ),
      ),
    ),
  );
}
