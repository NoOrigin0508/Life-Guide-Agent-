/// 안드로이드 OS에서 실제로 수집될 법한 일일 원시 라이프 로그 스펙 데이터 모델
/// 민수의 신규 데이터 명세 스펙(location, night_checkin, user_alias 등)을 전격 수용하여 확장했습니다.
class DailyAndroidLog {
  final String date; // "2026-07-06"
  final DailyScreenUsage screenUsage;
  final List<DailyCalendarEvent> calendarEvents;
  final List<DailyLocationStay> locationStays;
  final List<DailyNightCheckin>? nightCheckin; // 신규 추가된 일일 회고 답변 세트

  DailyAndroidLog({
    required this.date,
    required this.screenUsage,
    required this.calendarEvents,
    required this.locationStays,
    this.nightCheckin,
  });

  Map<String, dynamic> toJson() => {
        'date': date,
        'screen_usage': screenUsage.toJson(),
        'calendar_events': calendarEvents.map((e) => e.toJson()).toList(),
        'location_stays': locationStays.map((l) => l.toJson()).toList(),
        if (nightCheckin != null)
          'night_checkin': nightCheckin!.map((n) => n.toJson()).toList(),
      };
}

class DailyScreenUsage {
  final int totalMin;
  final int nightMin; // 새벽 0시 ~ 6시 사용량
  final List<AppUsageStats> appStats;

  DailyScreenUsage({
    required this.totalMin,
    required this.nightMin,
    required this.appStats,
  });

  Map<String, dynamic> toJson() => {
        'total_min': totalMin,
        'night_min': nightMin,
        'app_stats': appStats.map((a) => a.toJson()).toList(),
      };
}

class AppUsageStats {
  final String appName;      // 앱 노출명 (한글/영문)
  final int usageMin;

  AppUsageStats({
    required this.appName,
    required this.usageMin,
  });

  Map<String, dynamic> toJson() => {
        'app_name': appName,
        'usage_min': usageMin,
      };
}

class DailyCalendarEvent {
  final String title;
  final String location; // 확장 신규 필드: 장소 정보
  final String startTime; // ISO 8601 ("2026-07-06T14:00:00Z")
  final int durationMin;
  final String status; // "CONFIRMED" 또는 "CANCELED"

  DailyCalendarEvent({
    required this.title,
    required this.location,
    required this.startTime,
    required this.durationMin,
    required this.status,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'location': location,
        'start_time': startTime,
        'duration_min': durationMin,
        'status': status,
      };
}

class DailyLocationStay {
  final String placeLabel; // 집, 회사, 식당 등
  final double durationHours; // 실수형 시간 지원
  final bool isNewPlace;

  DailyLocationStay({
    required this.placeLabel,
    required this.durationHours,
    required this.isNewPlace,
  });

  Map<String, dynamic> toJson() => {
        'place_label': placeLabel,
        'duration_hours': durationHours,
        'is_new_place': isNewPlace,
      };
}

class DailyNightCheckin {
  final String question;
  final String answer;

  DailyNightCheckin({
    required this.question,
    required this.answer,
  });

  Map<String, dynamic> toJson() => {
        'question': question,
        'answer': answer,
      };
}
