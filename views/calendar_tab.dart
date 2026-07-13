import 'package:flutter/material.dart';

class CalendarTab extends StatefulWidget {
  final List<Map<String, String>> dummyEvents;
  final TextEditingController calendarController;
  final Function(String, String) onAddEventWithDate;
  final Function(int) onDeleteEvent;

  const CalendarTab({
    super.key,
    required this.dummyEvents,
    required this.calendarController,
    required this.onAddEventWithDate,
    required this.onDeleteEvent,
  });

  @override
  State<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<CalendarTab> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    _focusedDay = DateTime(2026, 7, 13);
    _selectedDay = DateTime(2026, 7, 13);
  }

  String _getFormattedDate(DateTime date) {
    final year = date.year;
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  void _prevMonth() {
    setState(() {
      _focusedDay = DateTime(_focusedDay.year, _focusedDay.month - 1, 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _focusedDay = DateTime(_focusedDay.year, _focusedDay.month + 1, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentFormattedDate = _getFormattedDate(_selectedDay);
    final activeEvents = widget.dummyEvents
        .where((e) => e['date'] == currentFormattedDate)
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Card(
            color: Color(0xFF15222E),
            child: Padding(
              padding: EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_month,
                    color: Color(0xFFAFE0E1),
                    size: 20,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '실제 달력 날짜를 탭하여 해당 날짜의 일정을 확인하거나 새로운 이벤트를 추가할 수 있습니다.',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF15222E),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF3083BC).withOpacity(0.3)),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton( 
                      icon: const Icon(Icons.chevron_left, color: Colors.grey),
                      onPressed: _prevMonth,
                    ),
                    Text(
                      '${_focusedDay.year}년 ${_focusedDay.month}월',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFAFE0E1),
                      ),
                    ),
                    IconButton( 
                      icon: const Icon(Icons.chevron_right, color: Colors.grey),
                      onPressed: _nextMonth,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: const [
                    _WeekdayHeader(label: '일', color: Colors.redAccent),
                    _WeekdayHeader(label: '월'),
                    _WeekdayHeader(label: '화'),
                    _WeekdayHeader(label: '수'),
                    _WeekdayHeader(label: '목'),
                    _WeekdayHeader(label: '금'),
                    _WeekdayHeader(label: '토', color: Color(0xFF72A2D0)),
                  ],
                ),
                const Divider(color: Colors.white10, height: 16),
                _buildCalendarGrid(),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '📅 $currentFormattedDate 일정 목록',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white70,
                ),
              ),
              TextButton.icon(
                onPressed: () =>
                    _showAddEventDialog(context, currentFormattedDate),
                icon: const Icon(Icons.add, size: 16, color: Color(0xFF72A2D0)),
                label: const Text(
                  '일정 추가',
                  style: TextStyle(color: Color(0xFF72A2D0), fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (activeEvents.isEmpty) ...[
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: const Color(0xFF15222E),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                children: [
                  Icon(Icons.event_note, color: Colors.white24, size: 40),
                  SizedBox(height: 8),
                  Text(
                    '등록된 일정이 없습니다. 새로운 일정을 추가해 보세요.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ] else ...[
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: activeEvents.length,
              itemBuilder: (context, index) { 
                final item = activeEvents[index];
                final originalIndex = widget.dummyEvents.indexWhere(
                  (element) =>
                      element['title'] == item['title'] &&
                      element['date'] == item['date'],
                );

                return Card(
                  color: const Color(0xFF1B2E3C),
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(
                      Icons.circle,
                      size: 10,
                      color: Color(0xFF4AB54E),
                    ),
                    title: Text(
                      item['title']!,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 18,
                        color: Colors.redAccent,
                      ),
                      onPressed: () => widget.onDeleteEvent(originalIndex),
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCalendarGrid() {
    final year = _focusedDay.year;
    final month = _focusedDay.month;

    final firstDayOfMonth = DateTime(year, month, 1);
    final lastDayOfMonth = DateTime(year, month + 1, 0);

    final int daysInMonth = lastDayOfMonth.day;
    final int startWeekday = firstDayOfMonth.weekday % 7;

    final List<Widget> dayTiles = [];

    for (int i = 0; i < startWeekday; i++) {
      dayTiles.add(const SizedBox());
    }

    for (int day = 1; day <= daysInMonth; day++) {
      final currentDay = DateTime(year, month, day);
      final isSelected = 
          _selectedDay.year == currentDay.year &&
          _selectedDay.month == currentDay.month &&
          _selectedDay.day == currentDay.day;

      final formattedDayStr = _getFormattedDate(currentDay);
      final dayEvents = widget.dummyEvents
          .where((e) => e['date'] == formattedDayStr) 
          .toList();

      dayTiles.add(
        GestureDetector(
          onTap: () {
            setState(() {
              _selectedDay = currentDay;
            });
          },
          child: Container(
            height: 68,
            alignment: Alignment.topLeft,
            padding: const EdgeInsets.all(4.0),
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFF1E3547)
                  : const Color(0xFF111C24),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF72A2D0)
                    : (dayEvents.isNotEmpty
                          ? const Color(0xFF4AB54E).withOpacity(0.5)
                          : Colors.white10),
                width: isSelected ? 1.5 : 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$day',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: isSelected
                        ? const Color(0xFFAFE0E1)
                        : (currentDay.weekday == DateTime.sunday
                              ? Colors.redAccent
                              : (currentDay.weekday == DateTime.saturday
                                    ? const Color(0xFF72A2D0)
                                    : Colors.white70)),
                  ),
                ),
                const SizedBox(height: 4),
                ...dayEvents
                    .take(2)
                    .map(
                      (e) => Container(
                        margin: const EdgeInsets.only(bottom: 2),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 2,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4AB54E).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Text(
                          e['title']!,
                          style: const TextStyle(
                            fontSize: 8,
                            color: Color(0xFFAFE0E1),
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ),
                if (dayEvents.length > 2)
                  const Icon(Icons.more_horiz, size: 8, color: Colors.grey),
              ],
            ),
          ),
        ),
      );
    }

    final List<Widget> rows = [];
    for (int i = 0; i < dayTiles.length; i += 7) {
      final List<Widget> rowChildren = [];
      for (int j = 0; j < 7; j++) {
        if (i + j < dayTiles.length) {
          rowChildren.add(Expanded(child: dayTiles[i + j]));
        } else {
          rowChildren.add(const Expanded(child: SizedBox()));
        }
      }
      rows.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: rowChildren),
        ),
      );
    }

    return Column(children: rows);
  }

  void _showAddEventDialog(BuildContext context, String targetDate) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF15222E),
        title: Text(
          '📅 $targetDate 일정 추가',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFAFE0E1)),
        ),
        content: TextField(
          controller: widget.calendarController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: '예: 오후 3시 팀 회의',
            border: OutlineInputBorder(),
            focusedBorder: OutlineInputBorder( 
              borderSide: BorderSide(color: Color(0xFF72A2D0)),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              widget.calendarController.clear();
              Navigator.pop(context);
            },
            child: const Text('취소', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () { 
              final text = widget.calendarController.text.trim();
              if (text.isNotEmpty) {
                widget.onAddEventWithDate(text, targetDate);
              }
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF72A2D0),
              foregroundColor: Colors.black,
            ),
            child: const Text('추가'),
          ),
        ],
      ),
    );
  }
}

class _WeekdayHeader extends StatelessWidget {
  final String label;
  final Color color;

  const _WeekdayHeader({required this.label, this.color = Colors.grey});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }
}