import 'package:flutter/material.dart';
import '../models/daily_comment.dart';

class DailyCommentTab extends StatefulWidget {
  final List<String> questions;
  final List<String> initialAnswers;
  final double initialRating;
  final Function(List<String> finalAnswers, double finalRating, bool isCompleted) onSaveProgress;
  final VoidCallback onCancel;

  const DailyCommentTab({
    super.key,
    required this.questions,
    required this.initialAnswers,
    required this.initialRating,
    required this.onSaveProgress,
    required this.onCancel,
  });

  @override
  State<DailyCommentTab> createState() => _DailyCommentTabState();
}

class _DailyCommentTabState extends State<DailyCommentTab> {
  int _currentStep = 0; // 0, 1, 2: 주관식 질문, 3: 별점 매기기, 4: 감사 완료 화면
  final List<TextEditingController> _controllers = [];
  double _rating = 3.0;
  bool _isFinished = false;

  @override
  void initState() {
    super.initState();
    _rating = widget.initialRating > 0 ? widget.initialRating : 3.0;
    for (int i = 0; i < widget.questions.length; i++) {
      String initialText = '';
      if (i < widget.initialAnswers.length) {
        initialText = widget.initialAnswers[i];
      }
      _controllers.add(TextEditingController(text: initialText));
    }
    
    // 이미 이전에 답변했던 진척도가 있다면 그 위치로 이동
    int filledCount = 0;
    for (var controller in _controllers) {
      if (controller.text.trim().isNotEmpty) {
        filledCount++;
      }
    }
    if (filledCount > 0 && filledCount < widget.questions.length) {
      _currentStep = filledCount;
    } else if (filledCount == widget.questions.length && widget.initialRating > 0) {
      _currentStep = 3;
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _saveCurrentProgress(bool isCompleted) {
    final answers = _controllers.map((c) => c.text.trim()).toList();
    widget.onSaveProgress(answers, _rating, isCompleted);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D151C),
      appBar: AppBar(
        title: const Text('✍️ 오늘의 데일리 코멘트', style: TextStyle(color: Color(0xFFAFE0E1), fontWeight: FontWeight.bold, fontSize: 16)),
        centerTitle: true,
        backgroundColor: const Color(0xFF0F1B24),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.grey),
          onPressed: () {
            _saveCurrentProgress(false);
            widget.onCancel();
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 진행 프로그레스 바
              if (_currentStep < 4) ...[
                LinearProgressIndicator(
                  value: (_currentStep + 1) / 4,
                  backgroundColor: Colors.white10,
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF72A2D0)),
                ),
                const SizedBox(height: 8),
                Text(
                  '단계 ${_currentStep + 1} / 4',
                  textAlign: TextAlign.end,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
                const SizedBox(height: 24),
              ],

              Expanded(
                child: SingleChildScrollView(
                  child: _buildStepContent(),
                ),
              ),

              const SizedBox(height: 16),
              _buildBottomButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    if (_currentStep < 3) {
      final question = widget.questions[_currentStep];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Q. $question',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFAFE0E1), height: 1.4),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _controllers[_currentStep],
            maxLines: 6,
            autofocus: true,
            style: const TextStyle(fontSize: 15, color: Colors.white, height: 1.5),
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: '이곳에 당신의 차분한 목소리를 적어주세요...',
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF72A2D0)),
              ),
            ),
          ),
        ],
      );
    } else if (_currentStep == 3) {
      return Column(
        children: [
          const Icon(Icons.star_outline, size: 64, color: Color(0xFF72A2D0)),
          const SizedBox(height: 16),
          const Text(
            '마지막 단계입니다.',
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          const Text(
            '오늘 하루를 평화롭게 돌아보며\n하루의 별점을 매겨보세요.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFAFE0E1), height: 1.4),
          ),
          const SizedBox(height: 32),
          Text(
            '$_rating점 / 5.0점',
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF72A2D0)),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              final starVal = index + 1.0;
              final halfVal = index + 0.5;
              
              IconData icon = Icons.star_border_rounded;
              if (_rating >= starVal) {
                icon = Icons.star_rounded;
              } else if (_rating >= halfVal) {
                icon = Icons.star_half_rounded;
              }

              return IconButton(
                icon: Icon(icon, size: 40, color: const Color(0xFFAFE0E1)),
                onPressed: () {
                  setState(() {
                    // 탭할 때마다 정수형 점수와 실수형 점수를 전환하는 직관적 세팅
                    if (_rating == starVal) {
                      _rating = halfVal;
                    } else {
                      _rating = starVal;
                    }
                  });
                },
              );
            }),
          ),
        ],
      );
    } else {
      return Column(
        children: const [
          Icon(Icons.check_circle_outline, size: 72, color: Color(0xFF4AB54E)),
          SizedBox(height: 24),
          Text(
            '기록이 안전하게 닫혔습니다.',
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
          SizedBox(height: 8),
          Text(
            '오늘의 소중한 감정 한 점을\n정성스레 서사 프레임워크에 추가했어요.\n답변해주셔서 진심으로 감사합니다.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFAFE0E1), height: 1.5),
          ),
        ],
      );
    }
  }

  Widget _buildBottomButtons() {
    if (_currentStep < 3) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                _saveCurrentProgress(false);
                widget.onCancel();
              },
              style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.grey)),
              child: const Text('조금 이따 대답할래요', style: TextStyle(color: Colors.grey)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                final text = _controllers[_currentStep].text.trim();
                if (text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('오늘의 성찰을 한 줄이라도 가볍게 기록해 주세요.'), backgroundColor: Color(0xFF3083BC)),
                  );
                  return;
                }
                setState(() {
                  _currentStep++;
                });
                _saveCurrentProgress(false);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF72A2D0),
                foregroundColor: Colors.black,
              ),
              child: const Text('다음 질문'),
            ),
          ),
        ],
      );
    } else if (_currentStep == 3) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                setState(() {
                  _currentStep = 2;
                });
              },
              style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.grey)),
              child: const Text('이전 질문으로', style: TextStyle(color: Colors.grey)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  _currentStep = 4;
                });
                _saveCurrentProgress(true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF30843E),
                foregroundColor: Colors.white,
              ),
              child: const Text('데일리 코멘트 완성하기'),
            ),
          ),
        ],
      );
    } else {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () {
            widget.onCancel();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF72A2D0),
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: const Text('홈 화면으로 돌아가기', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      );
    }
  }
}
