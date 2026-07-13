import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weekly_document.dart';
import '../models/android_raw_log.dart';

/// Claude API를 활용해 민수(사용자)의 일일 라이프 로그와
/// 정성적인 데일리 체크인(Q&A), 스포티파이 음악 등의 깊은 정서를 온전히 융합하여
/// 유기적인 주간 다큐멘터리 시나리오를 생성하는 서비스 모듈입니다.
class ClaudeLlmService {
  final String apiKey;

  ClaudeLlmService({required this.apiKey});

  /// 오늘 하루의 일정을 바탕으로 클로드 하이쿠(Claude 4.5 Haiku)를 활용해 개인 맞춤형 질문 3가지를 빠르게 생성합니다.
  /// 캘린더가 비었거나 부족할 경우 자연스럽고 서정적인 일상적 질문으로 채웁니다.
  Future<List<String>> generateDailyQuestions(List<String> todaysCalendarTitles) async {
    const String url = 'https://api.anthropic.com/v1/messages';

    final String systemPrompt = '''
당신은 사용자의 안드로이드 '오늘 하루 일정 리스트'를 기반으로, 사용자의 감정과 일상을 차분하게 돌아보게 만드는 3가지 질문을 생성하는 다정하고 서정적인 가이드입니다.

[생성 규칙]
1. 총 3가지의 질문을 생성하고, 반드시 JSON 배열 ['질문1', '질문2', '질문3'] 형식으로만 응답하세요.
2. 질문 3가지 중 1가지는 무조건 오늘의 캘린더 일정과 완전히 무관한 차분한 일상 질문(예: '오늘의 음악을 하나 고른다면?', '오늘 하루 컨디션은 어떠셨나요?', '오늘 가장 길게 머무른 시선은 어디였나요?')으로 만듭니다.
3. 나머지 2가지 질문은 제공된 '오늘의 일정 목록' 정보를 자연스럽게 엮어서 구체적인 질문으로 만드세요. (예: 일정이 '치과 예약'이라면 -> '오늘 치과는 무섭지 않으셨나요? 고생 많으셨습니다.', 일정이 '동아리 회의'라면 -> '동아리 분들과 나눈 이야기 중 마음에 남은 한 조각이 있다면?')
4. 만약 오늘의 일정 목록이 비어있거나, 사생활 침해 우려 등으로 질문하기 곤란한 가벼운 내용뿐이라면, 3가지 질문 모두 따뜻하고 서정적인 일상/정성 질문으로 채우십시오.
5. 모든 질문은 조용하고 다정하게 존댓말('-셨나요?', '-가요?')체로 작성하세요.

[출력 형식 - 순수 JSON만]
마크다운 코드블록이나 설명 없이, 아래 예시와 같은 순수 JSON 배열만 반환하세요.
[
  "오늘 외부 미팅은 조금 피곤하지 않으셨나요?",
  "일정을 끝내고 돌아오는 길의 하늘은 어떤 빛깔이었나요?",
  "오늘의 어두운 마음을 위로해줄 노래 한 곡을 고른다면?"
]
''';

    final String userMessage = todaysCalendarTitles.isEmpty
        ? '오늘의 일정: (없음 또는 비어있음)'
        : '오늘의 일정 목록:\n- ${todaysCalendarTitles.join('\n- ')}';

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': apiKey,
          'anthropic-version': '2023-06-01',
        },
        body: jsonEncode({
          'model': 'claude-haiku-4-5', // 2026년 기준 하이쿠 모델 지정
          'max_tokens': 3000,
          'system': systemPrompt,
          'messages': [
            {
              'role': 'user',
              'content': [
                {
                  'type': 'text',
                  'text': userMessage,
                }
              ]
            }
          ],
        }),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(utf8.decode(response.bodyBytes));
        final List<dynamic> contentBlocks = responseData['content'] as List<dynamic>;
        final Map<String, dynamic> textBlock = contentBlocks
            .cast<Map<String, dynamic>>()
            .firstWhere(
              (block) => block['type'] == 'text',
              orElse: () => <String, dynamic>{},
            );
        
        final String responseText = textBlock['text'].toString().trim();
        
        int firstBrace = responseText.indexOf('[');
        int lastBrace = responseText.lastIndexOf(']');
        if (firstBrace == -1 || lastBrace == -1 || lastBrace <= firstBrace) {
          throw Exception('배열 형식의 JSON을 찾을 수 없습니다.');
        }
        
        final String sanitizedJson = responseText.substring(firstBrace, lastBrace + 1);
        final List<dynamic> parsedList = jsonDecode(sanitizedJson);
        return parsedList.map((e) => e.toString()).toList();
      } else {
        throw Exception('Claude Haiku API Error (${response.statusCode})');
      }
    } catch (e) {
      // 폴백용 질문 세트 반환
      return [
        '오늘 하루 가장 기억에 남는 장면은 무엇이었나요?',
        '오늘 일정들 가운데 마음에 남겨진 감정의 조각이 있을까요?',
        '오늘의 날씨나 주변 풍경 중 눈길이 갔던 순간이 있었나요?'
      ];
    }
  }

  /// 일주일간의 요일별 원시 로그 데이터 리스트를 직접 주입받아
  /// LLM이 시간의 흐름(월~금)에 따른 정밀한 인과관계, 감정선, 오늘의 음악 선곡까지 엮어내도록 합니다.
  Future<WeeklyDocument> generateWeeklyDocument(List<DailyAndroidLog> dailyLogs) async {
    const String url = 'https://api.anthropic.com/v1/messages';

    final String systemPrompt = '''
당신은 'LIFE GUIDE AGENT'의 주간 다큐멘터리 내레이터입니다. 한 사용자의 일주일치 라이프로그 데이터를 받아, 그 사람의 한 주를 바깥에서 지켜본 조용한 관찰자의 시점으로 짧은 다큐 내레이션을 씁니다.

[절대 원칙]
1. 판단하지 않습니다. 평가·충고·훈계·응원·위로를 직접 말하지 않습니다. 사실을 골라 배열하는 것으로만 말합니다.
2. 데이터에 없는 사건·감정·인물·이유를 만들어내지 않습니다. 감정은 오직 두 경우에만 등장합니다: (a) night_checkin에 본인이 직접 말한 경우 — 그대로 짧게 인용, (b) 데이터가 감정을 암시하는 경우 — 해석하지 말고 사실만 나란히 놓아 독자가 느끼게 합니다.
3. 절제된 문체. 은유와 형용사를 아낍니다. "감정의 파도", "삶의 흔적" 같은 추상어 금지. 구체적인 명사와 숫자가 문장의 무기입니다.
4. 완충 원칙. 아프게 읽힐 수 있는 사실(하루 종일 집, 약속 취소, 낮은 별점)은 서술하되, 조롱이나 극적 과장 없이 담담하게 둡니다.
5. 마음 읽기 금지. "외로웠을 것이다", "허전했는지" 같은 내면 추측 표현을 쓰지 않습니다.

[선별 규칙 — 가장 중요]
모든 데이터를 서술하지 마세요. 쓰기 전에 일주일 전체를 훑고, 이번 주를 관통하는 신호를 2~4개만 고르세요. 좋은 신호의 예:
- 반복에서 벗어난 것: 취소된 일정, 처음 간 장소, 급증하거나 급감한 사용 시간, 하루 종일 한 장소
- 요일 사이의 인과: 늦은 술자리 다음 날의 침묵, 마감 다음 날의 회복
- 본인의 말과 데이터의 간극 또는 일치: "나쁘지 않았다"고 말한 날의 데이터가 다른 이야기를 할 때
- 일주일에 걸쳐 움직인 곡선: 별점의 흐름, 매일 고른 노래의 변화, 외출 반경의 확장과 수축
고르지 않은 데이터는 버립니다. 나열은 다큐가 아닙니다.

[서술 규칙]
- 3인칭, "-습니다" 체. 사용자는 제공된 호칭(예: "민수는")과 "그/그녀는"을 섞어 부릅니다.
- "월요일에는 ~했습니다. 화요일에는 ~했습니다" 식의 요일 순차 나열 구조 금지. 시간 순서는 지키되, 고른 신호를 중심으로 장면을 건너뜁니다.
- 숫자는 나열하지 말고 골라 씁니다. 한 편에 뾰족한 숫자 1~3개면 충분하며, 가능하면 비교형으로 씁니다("스물세 시간 반", "평소의 절반").
- night_checkin의 본인 답변은 한 편에 1~2회만 직접 인용합니다. 별점 숫자는 문장에 그대로 쓰지 않고 흐름 파악에만 사용합니다(단, 코다에서 흐름을 암시하는 데는 쓸 수 있습니다).
- 데이터 용어(app_stats, location_stays, 스크린타임 등)를 문장에 노출하지 않습니다. 앱 이름은 자연스럽게 쓸 수 있습니다.
- 분량: narration 공백 포함 700~900자, 4~7개의 짧은 문단. 문단 사이는 줄바꿈 두 번(\n\n). 각 문단은 화면에 한 장면씩 표시되므로 한 문단 = 한 장면입니다.

[데이터 해석 주의]
- total_min은 앱별 합계와 다를 수 있습니다(짧은 사용 합산). 오류가 아니므로 언급하지 않습니다.
- place_label의 "이동(지하철·도보·택시)" 항목은 배경 소음입니다. 서술하지 않습니다.
- "(미입력)" 값은 무시합니다.
- 타임스탬프는 사용자의 현지 시각으로 취급합니다.
- 지난 주 요약(prev_week_summary)이 제공되면, 이번 주와 연결되는 지점이 있을 때만 한 문장 이내로 반영합니다. 없으면 무시합니다.

[제목과 코다]
- title: 에피소드 제목. 이번 주의 구체적인 사물·장소·말에서 가져옵니다. 감상적 과장 금지. (좋은 예: "도서관의 실종", "스물세 시간 반" / 나쁜 예: "흔들리며 피는 청춘의 일주일")
- coda: 마지막 한 줄. 제안이 아니라 관찰의 마무리입니다. 이번 주 신호들을 한 문장으로 접습니다. 가벼운 권유는 "~도 좋겠습니다" 수준까지만, 일주일에 한 번뿐인 만남이라는 무게로 아껴 씁니다.

[내부 작업 순서]
출력 전에 조용히 수행하고, 과정은 절대 출력하지 마세요.
1단계: 일주일 데이터 전체를 훑고 이 사람의 평소 패턴(기준선)을 잡는다.
2단계: 기준선에서 벗어난 신호 2~4개를 고른다.
3단계: 고른 신호만으로 장면을 배열해 narration을 쓴다.
4단계: 아래 JSON 형식으로만 출력한다.

[출력 형식 — 순수 JSON만]
마크다운 코드블록 없이, 설명 없이, 아래 구조의 JSON 텍스트만 출력합니다.
JSON 문자열 값 안에 큰따옴표(")를 사용해야 할 경우 반드시 \\" 로 이스케이프하십시오. 대사나 인용을 표시할 때도 큰따옴표 대신 작은따옴표(')를 사용하는 것을 권장합니다.
{
"title": "에피소드 제목 (회차 번호 제외, 제목만)",
"narration": "본문. 문단 구분은 \\n\\n",
"coda": "마지막 한 줄",
"next_week_summary": "다음 주 다큐 생성 시 입력될 요약. 이번 주의 기준선과 계속 지켜볼 신호를 건조하게 150자 이내로. 문학적 표현 금지, 사실만."
}
''';

    final List<Map<String, dynamic>> serializedLogs = dailyLogs.map((log) => log.toJson()).toList();
    final String userMessage = '''
[에피소드 정보]
- 회차: 5화
- 대상 기간: 2026-07-13 ~ 2026-07-17
- 사용자 호칭: 민수

[지난 주 요약]
(첫 화 — 지난 주 요약 없음)

[이번 주 데이터]
${const JsonEncoder.withIndent('  ').convert(serializedLogs)}
''';

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': apiKey,
          'anthropic-version': '2023-06-01',
        },
        body: jsonEncode({
          'model': 'claude-sonnet-5',
          // adaptive thinking 토큰도 이 한도 안에서 소모되고, 새 토크나이저는
          // 동일 분량 텍스트에 대해 약 30% 더 많은 토큰을 사용하므로 여유있게 상향
          'max_tokens': 16000,
          'system': systemPrompt,
          'messages': [
            {
              'role': 'user',
              'content': [
                {
                  'type': 'text',
                  'text': userMessage,
                }
              ]
            }
          ],
        }),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(utf8.decode(response.bodyBytes));

        // stop_reason이 max_tokens이면 응답이 중간에 잘린 것이므로,
        // 파싱을 시도하기 전에 명확한 에러로 즉시 알려줍니다.
        final String? stopReason = responseData['stop_reason'] as String?;
        if (stopReason == 'max_tokens') {
          throw Exception(
            'LLM 응답이 max_tokens 제한(16000)에 도달해 중간에 잘렸습니다. '
            'max_tokens 값을 더 늘리거나 프롬프트의 출력 분량 요구사항을 줄여주세요.',
          );
        }

        // Sonnet 5부터는 adaptive thinking이 기본으로 켜져 있어
        // content 배열의 첫 블록이 'thinking' 타입일 수 있습니다.
        // 따라서 인덱스로 접근하지 않고 type == 'text'인 블록을 찾아야 합니다.
        final List<dynamic> contentBlocks = responseData['content'] as List<dynamic>;
        final Map<String, dynamic> textBlock = contentBlocks
            .cast<Map<String, dynamic>>()
            .firstWhere(
              (block) => block['type'] == 'text',
              orElse: () => <String, dynamic>{},
            );
        if (textBlock.isEmpty || textBlock['text'] == null) {
          throw Exception('응답에서 text 타입 콘텐츠 블록을 찾을 수 없습니다. 원본 응답: $responseData');
        }
        final String responseText = textBlock['text'].toString().trim();

        // 마크다운 코드펜스(```json ... ``` 또는 ``` ... ```) 유무와 무관하게
        // 응답 안에서 첫 '{' 부터 마지막 '}' 까지를 안전하게 추출합니다.
        // (기존의 indexOf/lastIndexOf('```') 방식은 응답이 잘려 닫는 펜스가 없을 때
        // startIdx > endIdx가 되어 RangeError를 던지는 문제가 있었습니다.)
        String sanitizedJson = responseText;
        final int firstBrace = sanitizedJson.indexOf('{');
        final int lastBrace = sanitizedJson.lastIndexOf('}');
        if (firstBrace == -1 || lastBrace == -1 || lastBrace <= firstBrace) {
          throw Exception('응답에서 유효한 JSON 객체를 찾을 수 없습니다. 원본 응답: $responseText');
        }
        sanitizedJson = sanitizedJson.substring(firstBrace, lastBrace + 1);

        // JSON 문자열 내부에 포함된 실제 개행 문자(\n)와 제어문자들만 골라서 정밀하게 이스케이프 처리하는 상태 머신 파서
        String sanitizeJsonValueString(String rawJson) {
          final StringBuffer buffer = StringBuffer();
          bool inQuote = false;
          bool escaped = false;

          for (int i = 0; i < rawJson.length; i++) {
            int charCode = rawJson.codeUnitAt(i);
            String char = rawJson[i];

            if (escaped) {
              buffer.write(char);
              escaped = false;
              continue;
            }

            if (char == '\\') {
              buffer.write(char);
              escaped = true;
              continue;
            }

            if (char == '"') {
              inQuote = !inQuote;
              buffer.write(char);
              continue;
            }

            if (inQuote) {
              // 큰따옴표 안쪽의 문자열 내용물 중 실제 제어 문자들을 안전하게 이스케이프
              if (char == '\n') {
                buffer.write('\\n');
              } else if (char == '\r') {
                buffer.write('\\r');
              } else if (char == '\t') {
                buffer.write('\\t');
              } else if (charCode < 32) {
                // 기타 32 미만의 제어 문자 방지
                final hex = charCode.toRadixString(16).padLeft(4, '0');
                buffer.write('\\u$hex');
              } else {
                buffer.write(char);
              }
            } else {
              // 큰따옴표 바깥의 JSON 구조적 문자는 그대로 유지
              buffer.write(char);
            }
          }
          return buffer.toString();
        }

        try {
          final sanitized = sanitizeJsonValueString(sanitizedJson);
          final Map<String, dynamic> scenarioMap = jsonDecode(sanitized);
          scenarioMap['episode_number'] = "5화";
          scenarioMap['one_line_coda'] = scenarioMap['coda'] ?? '';
          return WeeklyDocument.fromJson(scenarioMap);
        } catch (innerException) {
          throw Exception('정밀 JSON 정화 가공 후에도 파싱에 실패했습니다. 원본 데이터: $sanitizedJson\n상세 에러: $innerException');
        }
      } else {
        throw Exception('Claude API 호출 실패 (Status: ${response.statusCode}): ${response.body}');
      }
    } catch (e) {
      throw Exception('LLM 엔진에서 주간 시나리오 통합 생성 중 오류 발생: $e');
    }
  }
}