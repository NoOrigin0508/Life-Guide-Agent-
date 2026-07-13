import 'package:flutter/material.dart';
import 'models/weekly_document.dart';
import 'models/android_raw_log.dart' as models;
import 'services/mock_data_provider.dart';
import 'services/weekly_aggregator.dart';
import 'services/claude_llm_service.dart';
import 'views/home_tab.dart';
import 'views/calendar_tab.dart';
import 'views/archive_tab.dart';
import 'views/mypage_tab.dart';
import 'views/daily_comment_tab.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ThemeData( 
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0D151C), // 깊은 물결 연못 분위기의 아주 어두운 베이스
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF72A2D0),     // 아이스버그 (연한 하늘색)
        secondary: Color(0xFFAFE0E1),   // 파우더 블루 (민트빛 하늘색)
        tertiary: Color(0xFF3083BC),    // 스틸 블루
        surface: Color(0xFF15222E),     // 차분한 청록색 도는 어두운 표면색
      ),
    ).toMaterialApp();
  }
}

extension on ThemeData {
  MaterialApp toMaterialApp() {
    return MaterialApp( 
      title: 'LIFE GUIDE AGENT - DEMO',
      debugShowCheckedModeBanner: false,
      theme: this,
      home: const MainNavigationScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  final TextEditingController _apiKeyController = TextEditingController(text: '');
  
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic>? _aggregatedData;
  WeeklyDocument? _generatedDocument;
  
  final List<Map<String, String>> _dummyEvents = [ 
    {'title': '2분기 실적보고 회의', 'date': '2026-07-13'},
    {'title': '광철, 진아랑 술약속', 'date': '2026-07-13'},
    {'title': '클라이언트 미팅 - (주)OO기획', 'date': '2026-07-15'},
    {'title': '분기 보고서 초안 마감', 'date': '2026-07-15'},
    {'title': '치과 예약 (스케일링)', 'date': '2026-07-16'},
    {'title': '주간 회고 미팅', 'date': '2026-07-17'},
    {'title': '팀 회식', 'date': '2026-07-17'},
  ];
  final TextEditingController _calendarController = TextEditingController();

  // 신규 데일리 코멘트 집중 설문용 상태
  bool _isCommentWritingActive = false;
  bool _isHaikuLoading = false;
  List<String> _haikuQuestions = [];
  List<String> _currentAnswers = [];
  double _currentRating = 0.0;
  bool _isCommentCompleted = false;
  
  final TextEditingController _answerController = TextEditingController();
  String? _savedAnswer;

  @override
  void initState() {
    super.initState();
    _loadMockData();
  }

  List<models.DailyAndroidLog> _rawLogs = [];

  void _loadMockData() {
    _rawLogs = MockDataProvider.getWeeklyMockLogs();
    _aggregatedData = WeeklyAggregator.aggregateWeeklyLog(_rawLogs);
  }

  /// 클로드 하이쿠 4.5를 기동하여 오늘의 캘린더 정보를 분석, 맞춤 질문 3가지를 생성한 뒤 집중 뷰어로 이동시킵니다.
  /// 이미 질문이 생성되어 있다면, 가짜 API 호출이나 로딩 없이 즉시 작성 뷰어로 이동시킵니다.
  Future<void> _startDailyCommentFlow() async {
    if (_haikuQuestions.isNotEmpty) {
      // 이미 질문이 생성되어 있는 경우 (임시저장 상태 포함) 로딩 없이 즉시 뷰어로 진입
      setState(() {
        _isCommentWritingActive = true;
      });
      return;
    }

    final apiKey = _apiKeyController.text.trim();
    if (apiKey.isEmpty) {
      _showErrorDialog('인증 필요', '마이페이지 [⚙️] 탭에서 API Key를 먼저 세팅해 주세요. 하이쿠 모델 구동에 필수적입니다.');
      return;
    }

    setState(() {
      _isHaikuLoading = true;
    });

    try {
      // 오늘 날짜(예제 로그 중 7월 13일 월요일 기준의 일정을 활용해 질문 추출)
      final String todayString = "2026-07-13"; 
      final todaysEvents = _dummyEvents
          .where((e) => e['date'] == todayString)
          .map((e) => e['title'] ?? '')
          .where((title) => title.isNotEmpty)
          .toList();

      final llmService = ClaudeLlmService(apiKey: apiKey);
      final questions = await llmService.generateDailyQuestions(todaysEvents);

      setState(() {
        _haikuQuestions = questions;
        _currentAnswers = List.generate(questions.length, (_) => '');
        _isCommentWritingActive = true;
      });
    } catch (e) {
      _showErrorDialog('질문 생성 실패', '클로드 하이쿠 엔진 연동 오류: $e');
    } finally {
      setState(() {
        _isHaikuLoading = false;
      });
    }
  }

  Future<void> _generateDoc() async { 
    final apiKey = _apiKeyController.text.trim();
    if (apiKey.isEmpty) {
      setState(() {
        _errorMessage = '마이페이지 [⚙️] 탭에서 Claude API Key를 먼저 설정해 주세요.';
      });
      _showErrorDialog('인증 필요', '마이페이지 탭에서 API Key를 입력하셔야 시네마틱 LLM 생성을 구동해 볼 수 있습니다.');
      return;
    }

    setState(() { 
      _isLoading = true;
      _errorMessage = null;
      _generatedDocument = null;
    });

    try {
      final llmService = ClaudeLlmService(apiKey: apiKey);
      final doc = await llmService.generateWeeklyDocument(_rawLogs);
      setState(() { 
        _generatedDocument = doc;
      });
    } catch (e) { 
      setState(() { 
        _errorMessage = e.toString();
      });
      _showErrorDialog('생성 실패', 'LLM 처리 중 오류 발생: $e');
    } finally { 
      setState(() { 
        _isLoading = false;
      });
    }
  }

  void _showErrorDialog(String title, String content) {
    showDialog( 
      context: context, 
      builder: (context) => AlertDialog( 
        backgroundColor: const Color(0xFF15222E),
        title: Text(title, style: const TextStyle(color: Color(0xFFAFE0E1))),
        content: Text(content),
        actions: [
          TextButton( 
            onPressed: () => Navigator.pop(context),
            child: const Text('확인', style: TextStyle(color: Color(0xFF72A2D0))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 집중형 데일리 코멘트 뷰어 활성화 상태인 경우 단독 오버레이 렌더링
    if (_isCommentWritingActive && _haikuQuestions.isNotEmpty) {
      return DailyCommentTab(
        questions: _haikuQuestions,
        initialAnswers: _currentAnswers,
        initialRating: _currentRating,
        onCancel: () {
          setState(() {
            _isCommentWritingActive = false;
          });
        },
        onSaveProgress: (answers, rating, isCompleted) {
          setState(() {
            _currentAnswers = answers;
            _currentRating = rating;
            _isCommentCompleted = isCompleted;
          });
        },
      );
    }

    return Scaffold( 
      appBar: AppBar( 
        title: Text( 
          _getAppBarTitle(),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFFAFE0E1)),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF0F1B24),
        elevation: 0,
      ),
      body: IndexedStack( 
        index: _currentIndex,
        children: [
          HomeTab( 
            isLoading: _isLoading,
            generatedDocument: _generatedDocument,
            aggregatedData: _aggregatedData,
            onGenerate: _generateDoc,
            isHaikuLoading: _isHaikuLoading,
            haikuQuestions: _haikuQuestions,
            currentAnswers: _currentAnswers,
            currentRating: _currentRating,
            isCommentCompleted: _isCommentCompleted,
            onStartCommentFlow: _startDailyCommentFlow,
            onEditComment: () {
              setState(() {
                _isCommentWritingActive = true;
              });
            },
          ),
          CalendarTab( 
            dummyEvents: _dummyEvents,
            calendarController: _calendarController,
            onAddEventWithDate: (title, date) {
              setState(() { 
                _dummyEvents.add({ 
                  'title': title,
                  'date': date
                });
                _calendarController.clear();
              });
              ScaffoldMessenger.of(context).showSnackBar( 
                SnackBar(content: Text('$date에 새로운 일정이 추가되었습니다!'), backgroundColor: const Color(0xFF3083BC)),
              );
            },
            onDeleteEvent: (index) {
              setState(() { 
                _dummyEvents.removeAt(index);
              });
            },
          ),
          ArchiveTab( 
            onPosterTap: (ep, title) {
              ScaffoldMessenger.of(context).showSnackBar( 
                SnackBar(content: Text('데모: [$ep - $title] 작품의 상세 씬 다시보기를 구동합니다.'), backgroundColor: const Color(0xFF3083BC)),
              );
            },
          ),
          MyPageTab( 
            apiKeyController: _apiKeyController,
            onSettingTap: (title, subtitle, icon) {
              ScaffoldMessenger.of(context).showSnackBar( 
                SnackBar(content: Text('데모: [$title] 상세 설정창으로 이동합니다.'), backgroundColor: const Color(0xFF3083BC)),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar( 
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() { 
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF0F1B24),
        selectedItemColor: const Color(0xFF72A2D0),
        unselectedItemColor: Colors.grey.shade500,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: '홈'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month_outlined), label: '캘린더'),
          BottomNavigationBarItem(icon: Icon(Icons.history_edu), label: '아카이브'),
          BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), label: '마이페이지'),
        ],
      ),
    );
  }

  String _getAppBarTitle() { 
    switch (_currentIndex) { 
      case 0:
        return '🎬 이번 주의 나 (LIFE GUIDE AGENT)';
      case 1:
        return '📅 데모 캘린더 (수동 기록 시뮬레이터)';
      case 2:
        return '🏛️ 필모그래피 & 아카이브';
      case 3:
        return '⚙️ 마이페이지 및 개발자 설정';
      default:
        return 'LIFE GUIDE AGENT';
    }
  }
}