import '../models/android_raw_log.dart';
import 'mock_data_provider.dart';

/// 일주일 단위의 직장인 민수 원시 라이프 로그 배열을 취합 및 분석하여
/// LLM 및 UI 렌더링에 적합한 최종 주간 요약 통계 데이터로 가공하는 클래스입니다.
class WeeklyAggregator {
  static Map<String, dynamic> aggregateWeeklyLog(List<DailyAndroidLog> dailyLogs) {
    int totalScreenMin = 0;
    int totalNightMin = 0;
    Map<String, int> appUsageMap = {};
    
    int totalEvents = 0;
    int cancelledEvents = 0;
    List<Map<String, dynamic>> eventList = [];

    Map<String, double> locationMap = {};
    int newPlacesVisited = 0;
    List<Map<String, dynamic>> checkinSummary = [];

    for (var log in dailyLogs) {
      // 1. 화면 사용 시간 집계
      totalScreenMin += log.screenUsage.totalMin;
      totalNightMin += log.screenUsage.nightMin;
      for (var app in log.screenUsage.appStats) {
        appUsageMap[app.appName] = (appUsageMap[app.appName] ?? 0) + app.usageMin;
      }

      // 2. 캘린더 이벤트 집계 (위치 필드 포함)
      totalEvents += log.calendarEvents.length;
      for (var event in log.calendarEvents) {
        if (event.status == 'CANCELED') {
          cancelledEvents++;
        } else {
          eventList.add({
            'title': event.title,
            'location': event.location,
            'duration_min': event.durationMin,
          });
        }
      }

      // 3. 위치 머무름 정보 집계
      for (var stay in log.locationStays) {
        locationMap[stay.placeLabel] = (locationMap[stay.placeLabel] ?? 0.0) + stay.durationHours;
        if (stay.isNewPlace) {
          newPlacesVisited++;
        }
      }

      // 4. 데일리 나이트 체크인 정보 결합
      if (log.nightCheckin != null) {
        for (var checkin in log.nightCheckin!) {
          checkinSummary.add({
            'date': log.date,
            'question': checkin.question,
            'answer': checkin.answer,
          });
        }
      }
    }

    // 가장 많이 사용한 앱 Top 2 추출
    var sortedApps = appUsageMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    List<Map<String, dynamic>> topApps = sortedApps.take(2).map((e) => {
      'app_name': e.key,
      'min': e.value
    }).toList();

    // 장소 클러스터 리스트 포맷팅
    List<Map<String, dynamic>> clusters = locationMap.entries.map((e) => {
      'place_label': e.key,
      'duration_hours': double.parse(e.value.toStringAsFixed(1))
    }).toList();

    return {
      'user_alias': MockDataProvider.getUserAlias(),
      'week': '2026-W29',
      'screen': {
        'total_min': totalScreenMin,
        'night_min': totalNightMin,
        'top_apps': topApps,
        'night_change_pct': -14 // 4주 평균 대비 (민수 맞춤형 변화율)
      },
      'calendar': {
        'total_events': totalEvents,
        'cancelled_events': cancelledEvents,
        'events': eventList.take(4).toList() 
      },
      'location': {
        'clusters': clusters,
        'new_places_visited': newPlacesVisited
      },
      'night_checkin_summary': checkinSummary.take(6).toList() // 주요 체크인 내역 샘플링 제공
    };
  }
}
