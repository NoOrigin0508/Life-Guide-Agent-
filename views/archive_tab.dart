import 'package:flutter/material.dart';

class ArchiveTab extends StatelessWidget {
  final Function(String, String) onPosterTap;

  const ArchiveTab({
    super.key,
    required this.onPosterTap,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('🏛️ 필모그래피 보관함 (아카이브)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFAFE0E1))),
          const SizedBox(height: 4),
          const Text('그동안 발행되었던 서정적인 인생 극본 포스터 모음집입니다.', style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.75, 
            children: [
              _buildDummyPoster('1화', '첫 걸음의 망설임', '2026-06-21', const Color(0xFF142735)), // 스틸블루 계열 베이스
              _buildDummyPoster('2화', '소음과 고요 사이', '2026-06-28', const Color(0xFF1E3547)),   // 아이스버그 계열 베이스
              _buildDummyPoster('3화', '카페인과 빛나는 터미널', '2026-07-05', const Color(0xFF122C17)), // 포레스트 그린 베이스
              _buildDummyPoster('4화', '새벽 두 시의 IDE', '2026-07-12', const Color(0xFF15222E)),   // 차분한 청록 표면 베이스
            ],
          ),
          const SizedBox(height: 24),
          const Text('📊 지난주 vs 이번주 데이터 정량 비교 (준비 중)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFFAFE0E1))),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF15222E),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white10),
            ),
            child: const Column(
              children: [
                Text(
                  '해당 기능은 3단계 마일스톤 고도화 개발 스펙에 편입되어 있습니다.\n실제 데이터 추이 기반 대시보드 비교 차트 연출이 반영될 예정입니다.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: Colors.grey, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDummyPoster(String ep, String title, String date, Color bgColor) {
    return InkWell(
      onTap: () => onPosterTap(ep, title),
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white10),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ep, style: const TextStyle(fontSize: 11, color: Color(0xFFAFE0E1), fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white), maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(date, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                const Icon(Icons.arrow_right_alt, size: 16, color: Colors.grey),
              ],
            ),
          ],
        ),
      ),
    );
  }
}