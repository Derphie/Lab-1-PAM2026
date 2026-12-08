/// Typed models for the original lab v4 JSON. No extra lessons are fabricated.
class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.duration,
    required this.durationSeconds,
    required this.completed,
    required this.locked,
  });
  final String id, title, duration;
  final int durationSeconds;
  final bool completed, locked;
  factory Lesson.fromJson(Map<String, dynamic> json) => Lesson(
    id: json['id'] as String,
    title: json['title'] as String,
    duration: json['duration'] as String,
    durationSeconds: json['durationSeconds'] as int,
    completed: json['completed'] as bool,
    locked: json['locked'] as bool,
  );
}

class LearningPlan {
  const LearningPlan({
    required this.title,
    required this.completed,
    required this.total,
  });
  final String title;
  final int completed, total;
  double get progress => total == 0 ? 0 : (completed / total).clamp(0, 1);
  factory LearningPlan.fromJson(Map<String, dynamic> json) => LearningPlan(
    title: json['title'] as String,
    completed: json['completed'] as int,
    total: json['total'] as int,
  );
}

class LearningData {
  const LearningData({
    required this.greeting,
    required this.subtitle,
    required this.learnedMinutes,
    required this.goalMinutes,
    required this.plans,
    required this.courseId,
    required this.courseTitle,
    required this.duration,
    required this.declaredLessonCount,
    required this.rating,
    required this.imageUrl,
    required this.description,
    required this.lessons,
    required this.priceLabel,
  });
  final String greeting,
      subtitle,
      courseId,
      courseTitle,
      duration,
      imageUrl,
      description,
      priceLabel;
  final int learnedMinutes, goalMinutes, declaredLessonCount;
  final double rating;
  final List<LearningPlan> plans;
  final List<Lesson> lessons;
  double get dailyProgress =>
      goalMinutes == 0 ? 0 : (learnedMinutes / goalMinutes).clamp(0, 1);
  factory LearningData.fromJson(Map<String, dynamic> json) {
    final home = json['homePage'] as Map<String, dynamic>;
    final overview = json['courseOverviewPage'] as Map<String, dynamic>;
    final course = overview['course'] as Map<String, dynamic>;
    final lessons = (course['lessons'] as List)
        .map((e) => Lesson.fromJson(e as Map<String, dynamic>))
        .toList();
    if (lessons.map((e) => e.id).toSet().length != lessons.length) {
      throw const FormatException('ID-uri de lecții duplicate.');
    }
    return LearningData(
      greeting: home['header']['greeting'] as String,
      subtitle: home['header']['subtitle'] as String,
      learnedMinutes: home['learnedToday']['learnedMinutes'] as int,
      goalMinutes: home['learnedToday']['goalMinutes'] as int,
      plans: List.unmodifiable(
        (home['learningPlan']['items'] as List).map(
          (e) => LearningPlan.fromJson(e as Map<String, dynamic>),
        ),
      ),
      courseId: course['id'] as String,
      courseTitle: course['title'] as String,
      duration: course['duration'] as String,
      declaredLessonCount: course['lessonCount'] as int,
      rating: (course['rating'] as num).toDouble(),
      imageUrl: course['hero']['imageUrl'] as String,
      description: course['description']['text'] as String,
      lessons: List.unmodifiable(lessons),
      priceLabel: overview['actions']['price']['label'] as String,
    );
  }
}
