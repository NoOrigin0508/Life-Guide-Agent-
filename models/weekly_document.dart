/// UI 담당자 협업용 가이드:
/// 이 모델 클래스는 LLM이 생성한 주간 다큐멘터리 데이터를 담고 있습니다.
/// 씬 구분을 없애고 흐름이 부드럽게 이어지는 하나의 단락(narration) 형식으로 최적화되었습니다.
class WeeklyDocument {
  final String episodeNumber; // 예: "4화"
  final String title;         // 예: "새벽 두 시의 IDE"
  final String narration;     // 한 편의 완성된 다큐멘터리 서사 내레이션
  final String oneLineCoda;   // 마지막 핵심 한 줄 요약 (공유하기 카드용)

  WeeklyDocument({
    required this.episodeNumber,
    required this.title,
    required this.narration,
    required this.oneLineCoda,
  });

  factory WeeklyDocument.fromJson(Map<String, dynamic> json) {
    return WeeklyDocument(
      episodeNumber: json['episode_number'] ?? '',
      title: json['title'] ?? '',
      narration: json['narration'] ?? '',
      oneLineCoda: json['one_line_coda'] ?? '',
    );
  }
}
