import '../models/android_raw_log.dart';

/// 직장인 '민수'의 실전 5일치 라이프 로그 및 정성적 체크인 데이터를 완벽하게 시뮬레이션하는 새로운 데이터 프로바이더입니다.
class MockDataProvider {
  static String getUserAlias() => "민수";

  static List<DailyAndroidLog> getWeeklyMockLogs() {
    return [
      // 월요일: 실적 회의 및 오랜만의 술약속
      DailyAndroidLog(
        date: "2026-07-13",
        screenUsage: DailyScreenUsage(
          totalMin: 355,
          nightMin: 15,
          appStats: [
            AppUsageStats(appName: "인스타그램", usageMin: 54),
            AppUsageStats(appName: "카카오톡", usageMin: 39),
            AppUsageStats(appName: "클래시로얄", usageMin: 22),
            AppUsageStats(appName: "은행앱", usageMin: 19),
            AppUsageStats(appName: "유튜브", usageMin: 29),
            AppUsageStats(appName: "스포티파이", usageMin: 167),
          ],
        ),
        calendarEvents: [
          DailyCalendarEvent(
            title: "2분기 실적보고 회의",
            location: "제2회의실",
            startTime: "2026-07-13T15:00:00Z",
            durationMin: 60,
            status: "CONFIRMED",
          ),
          DailyCalendarEvent(
            title: "광철, 진아랑 술약속",
            location: "(미입력)",
            startTime: "2026-07-13T21:00:00Z",
            durationMin: 120,
            status: "CONFIRMED",
          ),
        ],
        locationStays: [
          DailyLocationStay(placeLabel: "집", durationHours: 7.8, isNewPlace: false),
          DailyLocationStay(placeLabel: "이동(지하철·도보)", durationHours: 0.83, isNewPlace: false),
          DailyLocationStay(placeLabel: "메가커피 판교 하이펙스점", durationHours: 0.17, isNewPlace: true),
          DailyLocationStay(placeLabel: "회사", durationHours: 3.2, isNewPlace: false),
          DailyLocationStay(placeLabel: "판교 식당가", durationHours: 1.0, isNewPlace: false),
          DailyLocationStay(placeLabel: "회사", durationHours: 6.0, isNewPlace: false),
          DailyLocationStay(placeLabel: "판교역", durationHours: 1.0, isNewPlace: false),
          DailyLocationStay(placeLabel: "집", durationHours: 1.0, isNewPlace: false),
          DailyLocationStay(placeLabel: "집 근처 술집", durationHours: 2.0, isNewPlace: false),
          DailyLocationStay(placeLabel: "집", durationHours: 1.0, isNewPlace: false),
        ],
        nightCheckin: [
          DailyNightCheckin(question: "오늘 회의 어떠셨나요?", answer: "나쁘진 않은데, 그냥 암울하다"),
          DailyNightCheckin(question: "오늘의 음악을 하나 고른다면?", answer: "새소년 - 자유"),
          DailyNightCheckin(question: "술약속 재미있으셨나요?", answer: "오랜만에 보던 친구들이라 재밌었어"),
          DailyNightCheckin(question: "하루의 별점을 매긴다면?", answer: "3.5"),
        ],
      ),
      // 화요일: 최악의 컨디션, 재택근무 및 침대 정적
      DailyAndroidLog(
        date: "2026-07-14",
        screenUsage: DailyScreenUsage(
          totalMin: 204,
          nightMin: 32,
          appStats: [
            AppUsageStats(appName: "인스타그램", usageMin: 27),
            AppUsageStats(appName: "카카오톡", usageMin: 34),
            AppUsageStats(appName: "유튜브", usageMin: 66),
            AppUsageStats(appName: "스포티파이", usageMin: 43),
            AppUsageStats(appName: "네이버", usageMin: 16),
          ],
        ),
        calendarEvents: [
          DailyCalendarEvent(
            title: "주간 팀 싱크 (온라인)",
            location: "Zoom",
            startTime: "2026-07-14T10:00:00Z",
            durationMin: 30,
            status: "CONFIRMED",
          ),
          DailyCalendarEvent(
            title: "1:1 미팅 - 팀장님",
            location: "Zoom",
            startTime: "2026-07-14T16:00:00Z",
            durationMin: 30,
            status: "CONFIRMED",
          ),
        ],
        locationStays: [
          DailyLocationStay(placeLabel: "집", durationHours: 19.0, isNewPlace: false),
          DailyLocationStay(placeLabel: "집 근처 편의점", durationHours: 0.5, isNewPlace: false),
          DailyLocationStay(placeLabel: "집", durationHours: 4.5, isNewPlace: false),
        ],
        nightCheckin: [
          DailyNightCheckin(question: "오늘 하루 컨디션은 어떠셨나요?", answer: "최악, 계속 누워있었음"),
          DailyNightCheckin(question: "오늘의 음악을 하나 고른다면?", answer: "잔나비 - 주저하는 연인들을 위해"),
          DailyNightCheckin(question: "특별히 기억에 남는 순간이 있었나요?", answer: "딱히... 그냥 침대에서 넷플릭스만 봄"),
          DailyNightCheckin(question: "하루의 별점을 매긴다면?", answer: "2.5"),
        ],
      ),
      // 수요일: 강남 외근 및 타이트한 보고서 야근 마감
      DailyAndroidLog(
        date: "2026-07-15",
        screenUsage: DailyScreenUsage(
          totalMin: 161,
          nightMin: 14,
          appStats: [
            AppUsageStats(appName: "카카오톡", usageMin: 49),
            AppUsageStats(appName: "슬랙", usageMin: 37),
            AppUsageStats(appName: "노션", usageMin: 23),
            AppUsageStats(appName: "인스타그램", usageMin: 17),
            AppUsageStats(appName: "유튜브", usageMin: 21),
          ],
        ),
        calendarEvents: [
          DailyCalendarEvent(
            title: "클라이언트 미팅 - (주)OO기획",
            location: "강남 클라이언트 사무실",
            startTime: "2026-07-15T11:00:00Z",
            durationMin: 90,
            status: "CONFIRMED",
          ),
          DailyCalendarEvent(
            title: "분기 보고서 초안 마감",
            location: "회사",
            startTime: "2026-07-15T18:00:00Z",
            durationMin: 180,
            status: "CONFIRMED",
          ),
        ],
        locationStays: [
          DailyLocationStay(placeLabel: "집", durationHours: 8.0, isNewPlace: false),
          DailyLocationStay(placeLabel: "회사", durationHours: 2.5, isNewPlace: false),
          DailyLocationStay(placeLabel: "이동(지하철)", durationHours: 0.5, isNewPlace: false),
          DailyLocationStay(placeLabel: "강남 클라이언트 사무실", durationHours: 1.5, isNewPlace: true),
          DailyLocationStay(placeLabel: "이동(지하철)", durationHours: 0.5, isNewPlace: false),
          DailyLocationStay(placeLabel: "회사", durationHours: 8.0, isNewPlace: false),
          DailyLocationStay(placeLabel: "이동(지하철)", durationHours: 0.5, isNewPlace: false),
          DailyLocationStay(placeLabel: "집", durationHours: 2.5, isNewPlace: false),
        ],
        nightCheckin: [
          DailyNightCheckin(question: "오늘 외부 미팅은 어떠셨나요?", answer: "클라이언트가 예상보다 깐깐해서 진 좀 뺐다"),
          DailyNightCheckin(question: "오늘의 음악을 하나 고른다면?", answer: "혁오 - TOMBOY"),
          DailyNightCheckin(question: "야근하느라 힘들진 않으셨나요?", answer: "피곤한데 마감 쳐내서 후련하기도 함"),
          DailyNightCheckin(question: "하루의 별점을 매긴다면?", answer: "3.0"),
        ],
      ),
      // 목요일: 스케일링 치과 공포와 작은 카페에서의 도피
      DailyAndroidLog(
        date: "2026-07-16",
        screenUsage: DailyScreenUsage(
          totalMin: 216,
          nightMin: 16,
          appStats: [
            AppUsageStats(appName: "카카오톡", usageMin: 46),
            AppUsageStats(appName: "인스타그램", usageMin: 40),
            AppUsageStats(appName: "스포티파이", usageMin: 54),
            AppUsageStats(appName: "카카오맵", usageMin: 17),
            AppUsageStats(appName: "유튜브", usageMin: 40),
          ],
        ),
        calendarEvents: [
          DailyCalendarEvent(
            title: "주간 팀 회의",
            location: "제1회의실",
            startTime: "2026-07-16T10:00:00Z",
            durationMin: 45,
            status: "CONFIRMED",
          ),
          DailyCalendarEvent(
            title: "치과 예약 (스케일링)",
            location: "OO치과 판교점",
            startTime: "2026-07-16T18:30:00Z",
            durationMin: 40,
            status: "CONFIRMED",
          ),
        ],
        locationStays: [
          DailyLocationStay(placeLabel: "집", durationHours: 8.0, isNewPlace: false),
          DailyLocationStay(placeLabel: "회사", durationHours: 10.0, isNewPlace: false),
          DailyLocationStay(placeLabel: "이동(도보)", durationHours: 0.33, isNewPlace: false),
          DailyLocationStay(placeLabel: "OO치과 판교점", durationHours: 0.67, isNewPlace: true),
          DailyLocationStay(placeLabel: "카페 마당집", durationHours: 2.0, isNewPlace: true),
          DailyLocationStay(placeLabel: "이동(도보)", durationHours: 0.33, isNewPlace: false),
          DailyLocationStay(placeLabel: "집", durationHours: 2.67, isNewPlace: false),
        ],
        nightCheckin: [
          DailyNightCheckin(question: "오늘 하루는 어떠셨나요?", answer: "치과 좀 무서웠는데 그거 빼곤 평범했어"),
          DailyNightCheckin(question: "오늘의 음악을 하나 고른다면?", answer: "유다빈밴드 - 향수"),
          DailyNightCheckin(question: "오랜만에 친구는 잘 만나셨나요?", answer: "오랜만이라 좋았음, 다음에 또 보기로 함"),
          DailyNightCheckin(question: "하루의 별점을 매긴다면?", answer: "3.8"),
        ],
      ),
      // 금요일: 주간 회고와 홀가분한 팀 회식, 그리고 코노 폭발
      DailyAndroidLog(
        date: "2026-07-17",
        screenUsage: DailyScreenUsage(
          totalMin: 315,
          nightMin: 35,
          appStats: [
            AppUsageStats(appName: "카카오톡", usageMin: 74),
            AppUsageStats(appName: "인스타그램", usageMin: 38),
            AppUsageStats(appName: "유튜브", usageMin: 102),
            AppUsageStats(appName: "클래시로얄", usageMin: 28),
            AppUsageStats(appName: "스포티파이", usageMin: 26),
            AppUsageStats(appName: "쿠팡", usageMin: 14),
          ],
        ),
        calendarEvents: [
          DailyCalendarEvent(
            title: "주간 회고 미팅",
            location: "제2회의실",
            startTime: "2026-07-17T16:00:00Z",
            durationMin: 40,
            status: "CONFIRMED",
          ),
          DailyCalendarEvent(
            title: "팀 회식",
            location: "판교 고기집 연탄불도가",
            startTime: "2026-07-17T19:00:00Z",
            durationMin: 150,
            status: "CONFIRMED",
          ),
        ],
        locationStays: [
          DailyLocationStay(placeLabel: "집", durationHours: 8.0, isNewPlace: false),
          DailyLocationStay(placeLabel: "회사", durationHours: 11.0, isNewPlace: false),
          DailyLocationStay(placeLabel: "판교 고기집 연탄불도가", durationHours: 2.5, isNewPlace: true),
          DailyLocationStay(placeLabel: "코인노래방", durationHours: 1.5, isNewPlace: true),
          DailyLocationStay(placeLabel: "이동(택시)", durationHours: 0.33, isNewPlace: false),
          DailyLocationStay(placeLabel: "집", durationHours: 0.67, isNewPlace: false),
        ],
        nightCheckin: [
          DailyNightCheckin(question: "이번 주 마무리 소감은?", answer: "다사다난했는데 그래도 잘 버텼다"),
          DailyNightCheckin(question: "오늘의 음악을 하나 고른다면?", answer: "적재 - 별 보러 가자"),
          DailyNightCheckin(question: "회식은 재밌으셨나요?", answer: "오랜만에 팀원들이랑 웃고 떠들어서 좋았음, 근데 목소리 다 쉼"),
          DailyNightCheckin(question: "하루의 별점을 매긴다면?", answer: "4.0"),
        ],
      ),
    ];
  }
}
