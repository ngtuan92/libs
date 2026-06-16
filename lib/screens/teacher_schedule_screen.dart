import 'package:flutter/material.dart';
import '../services/api_service.dart';

class TeacherScheduleScreen extends StatefulWidget {
  final int teacherId;
  const TeacherScheduleScreen({super.key, required this.teacherId});

  @override
  State<TeacherScheduleScreen> createState() => _TeacherScheduleScreenState();
}

class _TeacherScheduleScreenState extends State<TeacherScheduleScreen> {
  List<dynamic> _schedule = [];
  bool _isLoading = true;

  final _dayOrder = ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'];
  final _dayVN    = {'Monday':'Thứ 2','Tuesday':'Thứ 3','Wednesday':'Thứ 4',
    'Thursday':'Thứ 5','Friday':'Thứ 6','Saturday':'Thứ 7','Sunday':'CN'};

  @override
  void initState() {
    super.initState();
    _loadSchedule();
  }

  Future<void> _loadSchedule() async {
    try {
      final data = await ApiService.getTeacherSchedule(widget.teacherId);
      setState(() { _schedule = data; _isLoading = false; });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFE8732A);

    // Nhóm theo ngày
    final Map<String, List<dynamic>> grouped = {};
    for (var s in _schedule) {
      final day = s['dayOfWeek'] ?? 'Unknown';
      grouped.putIfAbsent(day, () => []).add(s);
    }
    final sortedDays = grouped.keys.toList()
      ..sort((a, b) => _dayOrder.indexOf(a) - _dayOrder.indexOf(b));

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        title: const Text('Lịch dạy',
            style: TextStyle(
                color: Color(0xFF1C1C1E), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white, elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFFE8732A)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: orange))
          : _schedule.isEmpty
          ? const Center(child: Text('Không có lịch dạy'))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: sortedDays.length,
        itemBuilder: (_, i) {
          final day = sortedDays[i];
          final slots = grouped[day]!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                        color: orange,
                        borderRadius: BorderRadius.circular(20)),
                    child: Text(_dayVN[day] ?? day,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13)),
                  ),
                ]),
              ),
              ...slots.map((s) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(children: [
                    Container(
                      width: 52, height: 52,
                      decoration: BoxDecoration(
                          color: orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12)),
                      child: Icon(Icons.book_outlined,
                          color: orange, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s['subjectName'],
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14)),
                        const SizedBox(height: 4),
                        Row(children: [
                          Icon(Icons.access_time,
                              size: 13, color: Colors.grey[500]),
                          const SizedBox(width: 4),
                          Text(s['startTime'] ?? '',
                              style: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 12)),
                          const SizedBox(width: 12),
                          Icon(Icons.room_outlined,
                              size: 13, color: Colors.grey[500]),
                          const SizedBox(width: 4),
                          Text(s['room'] ?? '',
                              style: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 12)),
                        ]),
                      ],
                    )),
                  ]),
                ),
              )),
              const SizedBox(height: 4),
            ],
          );
        },
      ),
    );
  }
}