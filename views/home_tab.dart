import 'package:flutter/material.dart';
import '../models/weekly_document.dart';

class HomeTab extends StatelessWidget {
  final bool isLoading;
  final WeeklyDocument? generatedDocument;
  final Map<String, dynamic>? aggregatedData;
  final VoidCallback onGenerate;
  
  // 하이쿠 데일리 코멘트 연동 속성
  final bool isHaikuLoading;
  final List<String> haikuQuestions;
  final List<String> currentAnswers;
  final double currentRating;
  final bool isCommentCompleted;
  final VoidCallback onStartCommentFlow;
  final VoidCallback onEditComment;

  const HomeTab({
    super.key,
    required this.isLoading,
    required this.generatedDocument,
    required this.aggregatedData,
    required this.onGenerate,
    required this.isHaikuLoading,
    required this.haikuQuestions,
    required this.currentAnswers,
    required this.currentRating,
    required this.isCommentCompleted,
    required this.onStartCommentFlow,
    required this.onEditComment,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column( 
        crossAxisAlignment: CrossAxisAlignment.stretch, 
        children: [
          if (generatedDocument == null) ...[
            Container(
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              decoration: BoxDecoration(
                color: const Color(0xFF15222E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF3083BC).withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  const Icon(Icons.movie_creation_outlined, size: 64, color: Color(0xFF72A2D0)),
                  const SizedBox(height: 16),
                  const Text(
                    '새로운 에피소드가 준비되었습니다',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFAFE0E1)),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '민준이의 일주일간 요일별 상세 라이프 로그 분석을 기반으로\n흐름이 끊기지 않는 한 편의 완결된 다큐멘터리 문장을 창조합니다.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 13, height: 1.5),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: isLoading ? null : onGenerate,
                    icon: isLoading
                        ? const SizedBox( 
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                          )
                        : const Icon(Icons.play_circle_fill),
                    label: Text(isLoading ? '다큐멘터리 생성 중...' : '이번 주 다큐멘터리 상영하기'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF72A2D0),
                      foregroundColor: const Color(0xFF0D151C),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      textStyle: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            _buildDocumentViewer(),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onGenerate,
              icon: const Icon(Icons.refresh, color: Color(0xFF72A2D0)),
              label: const Text('다큐멘터리 다시 생성하기', style: TextStyle(color: Color(0xFF72A2D0))),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF72A2D0)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ],
          const SizedBox(height: 16),
          ExpansionTile(
            title: const Text('📊 수집된 주간 원시 로그 분석 데이터셋 보기', style: TextStyle(fontSize: 13, color: Color(0xFFAFE0E1))),
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white10),
                ),
                child: Text(
                  aggregatedData.toString(),
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: Colors.grey),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(color: Colors.white10, height: 1),
          const SizedBox(height: 24),
          
          _buildDailyCommentWidget(context),
        ],
      ),
    );
  }

  Widget _buildDailyCommentWidget(BuildContext context) {
    final String userAlias = aggregatedData?['user_alias'] ?? '민수';
    final String todayLabel = "2026년 7월 13일 월요일"; // 실시간 수집 시뮬레이션 기준 오늘 날짜
    
    // 1. 코멘트 설문이 완결된 경우: 요약 카드 노출
    if (isCommentCompleted) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF15222E),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF4AB54E).withOpacity(0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(todayLabel, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 2),
                    const Text('📝 오늘의 데일리 코멘트', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFFAFE0E1))),
                  ],
                ),
                TextButton.icon(
                  onPressed: onEditComment,
                  icon: const Icon(Icons.edit_note, size: 18, color: Color(0xFF72A2D0)),
                  label: const Text('수정하기', style: TextStyle(color: Color(0xFF72A2D0), fontSize: 13)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...List.generate(haikuQuestions.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Q. ${haikuQuestions[index]}', style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('"${currentAnswers[index]}"', style: const TextStyle(fontSize: 13, color: Colors.white, fontStyle: FontStyle.italic)),
                  ],
                ),
              );
            }),
            const Divider(color: Colors.white10, height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('오늘 하루 나의 별점:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, color: Color(0xFFAFE0E1), size: 18),
                    const SizedBox(width: 4),
                    Text('$currentRating점', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF72A2D0))),
                  ],
                ),
              ],
            ),
          ],
        ),
      );
    }

    // 2. 답변을 이어서 작성할 수 있는 상태 (중간 임시저장)
    final bool hasDraft = currentAnswers.any((answer) => answer.trim().isNotEmpty);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF15222E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF3083BC).withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            todayLabel,
            style: const TextStyle(fontSize: 11, color: Color(0xFF72A2D0), fontWeight: FontWeight.bold, letterSpacing: 0.5),
          ),
          const SizedBox(height: 6),
          Text(
            '오늘 하루는 어땠나요, $userAlias님?',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFAFE0E1)),
          ),
          const SizedBox(height: 8),
          const Text(
            '스마트폰 이면의 따뜻한 순간과 감정을 조용히 기록해보세요.\nAI 에이전트가 오늘 일정을 바탕으로 꼭 맞는 화두를 던집니다.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.grey, height: 1.4),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isHaikuLoading ? null : onStartCommentFlow,
              icon: isHaikuLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                    )
                  : Icon(hasDraft ? Icons.edit : Icons.chat_bubble_outline),
              label: Text(
                isHaikuLoading 
                    ? '클로드 하이쿠 질문 생성 중...' 
                    : (hasDraft ? '데일리 코멘트 계속 작성하기' : '데일리 코멘트 작성하기')
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF72A2D0),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 12),
                textStyle: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentViewer() {
    return Card(
      color: const Color(0xFF111E29),
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Color(0xFF3083BC), width: 1.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding( 
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  generatedDocument!.episodeNumber,
                  style: const TextStyle( 
                    color: Color(0xFF72A2D0),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const Icon(Icons.videocam_rounded, color: Color(0xFF72A2D0)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              generatedDocument!.title,
              style: const TextStyle( 
                fontSize: 22, 
                fontWeight: FontWeight.bold,
                color: Color(0xFFAFE0E1),
                letterSpacing: -0.5,
              ),
            ),
            const Divider(height: 32, color: Colors.white12),
            
            Text(
              generatedDocument!.narration,
              style: const TextStyle(
                fontSize: 15,
                height: 1.8,
                color: Color(0xFFE2EFF8),
                letterSpacing: 0.1,
              ),
            ),
            
            const Divider(height: 32, color: Colors.white12),
            const SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF0B141C),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'CODA (오늘의 남겨진 문장)',
                    style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '"${generatedDocument!.oneLineCoda}"',
                    style: const TextStyle(
                      fontSize: 13, 
                      fontStyle: FontStyle.italic,
                      color: Color(0xFF72A2D0),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}