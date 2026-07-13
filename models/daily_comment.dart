/// 사용자가 오늘 완성한 데일리 코멘트 세트 모델
class DailyComment {
  final List<String> questions;
  final List<String> answers;
  final double rating; // 0.5 ~ 5.0
  final bool isCompleted;

  DailyComment({
    required this.questions,
    required this.answers,
    required this.rating,
    required this.isCompleted,
  });

  Map<String, dynamic> toJson() => {
        'questions': questions,
        'answers': answers,
        'rating': rating,
        'is_completed': isCompleted,
      };

  factory DailyComment.fromJson(Map<String, dynamic> json) {
    return DailyComment(
      questions: List<String>.from(json['questions'] ?? []),
      answers: List<String>.from(json['answers'] ?? []),
      rating: (json['rating'] ?? 0.0).toDouble(),
      isCompleted: json['is_completed'] ?? false,
    );
  }
}
