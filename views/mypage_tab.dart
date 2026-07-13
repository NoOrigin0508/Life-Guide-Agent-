import 'package:flutter/material.dart';

class MyPageTab extends StatelessWidget {
  final TextEditingController apiKeyController;
  final Function(String, String, IconData) onSettingTap;

  const MyPageTab({
    super.key,
    required this.apiKeyController,
    required this.onSettingTap,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Card(
            color: Color(0xFF15222E),
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Color(0xFF72A2D0),
                    child: Icon(Icons.person, size: 36, color: Color(0xFF0D151C)),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('임시 데모 계정', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFAFE0E1))),
                        SizedBox(height: 4),
                        Text('구독 모델: 데모 프리미엄 패스', style: TextStyle(fontSize: 12, color: Color(0xFF72A2D0))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: const Color(0xFF15222E),
            shape: RoundedRectangleBorder(
              side: const BorderSide(color: Color(0xFF3083BC), width: 1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.vpn_key_outlined, color: Color(0xFFAFE0E1)),
                      SizedBox(width: 8),
                      Text(
                        'Claude API Key 설정',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFFAFE0E1)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: apiKeyController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'sk-ant-api03-...',
                      helperText: 'Claude Console에서 발급받은 API 키를 임시 세팅해 주세요.',
                      helperStyle: TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('환경 설정 (더미)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 8),
          _buildDummyListTile('알림 설정', '매주 일요일 저녁 9시 다큐 발행 알림', Icons.notifications_none),
          _buildDummyListTile('연동된 기기 데이터 소스', 'UsageStats / Calendar / GPS', Icons.phonelink_setup),
          _buildDummyListTile('다큐멘터리 연출 음악 테마', '시네마틱 서정적 Lo-Fi (기본)', Icons.music_note_outlined),
          _buildDummyListTile('서비스 약관 및 오픈소스 라이선스', 'Veritas 1.0.0 Stable Demo', Icons.info_outline),
        ],
      ),
    );
  }

  Widget _buildDummyListTile(String title, String subtitle, IconData icon) {
    return Card(
      color: const Color(0xFF15222E),
      child: ListTile(
        leading: Icon(icon, color: Colors.grey),
        title: Text(title, style: const TextStyle(fontSize: 13, color: Colors.white70)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        trailing: const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
        onTap: () => onSettingTap(title, subtitle, icon),
      ),
    );
  }
}