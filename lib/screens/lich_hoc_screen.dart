import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../services/api_service.dart';

class LichHocScreen extends StatefulWidget {
  const LichHocScreen({super.key});
  @override
  State<LichHocScreen> createState() => _LichHocScreenState();
}

class _LichHocScreenState extends State<LichHocScreen> {
  late Future<List<dynamic>> _schedulesFuture;
  int _selectedDay = DateTime.now().weekday - 1;
  String _selectedSemester = 'FALL2025';

  final List<String> days = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
  final List<String> daysFull = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  final List<String> semesterOrder = [
    'FALL2023', 'SPRING2024', 'SUMMER2024',
    'FALL2024', 'SPRING2025', 'SUMMER2025',
    'FALL2025', 'SPRING2026', 'SUMMER2026',
  ];

  static const primaryColor = Color(0xFF2E7D32);

  Future<List<dynamic>> _fetchSchedules() async {
    final response = await http
        .get(Uri.parse('${ApiService.baseUrl}/schedule/${ApiService.currentUser?.studentId ?? ''}'))
        .timeout(const Duration(seconds: 10));
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Status: ${response.statusCode}');
  }

  @override
  void initState() {
    super.initState();
    _schedulesFuture = _fetchSchedules();
  }

  Color _subjectColor(String subject) {
    final colors = [
      const Color(0xFF1565C0), const Color(0xFF6A1B9A), const Color(0xFF00695C),
      const Color(0xFFE65100), const Color(0xFFC62828), const Color(0xFF37474F),
      const Color(0xFF558B2F), const Color(0xFF4527A0), const Color(0xFF00838F),
    ];
    return colors[subject.hashCode.abs() % colors.length];
  }

  String _formatTime(String time) {
    final parts = time.split(':');
    if (parts.length < 2) return time;
    final h = int.tryParse(parts[0]) ?? 0;
    final m = parts[1];
    // Mỗi slot 2.5 tiếng
    final endH = h + 2;
    final endM = int.tryParse(m) ?? 30;
    return '$time – ${endH.toString().padLeft(2, '0')}:${endM.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Lịch Học'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _schedulesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: primaryColor),
                  SizedBox(height: 16),
                  Text('Đang tải lịch học...'),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Container(
                margin: const EdgeInsets.all(24),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.red.shade300),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 52),
                    const SizedBox(height: 12),
                    const Text('Không thể kết nối API',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    Text(snapshot.error.toString(),
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                        textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => setState(() => _schedulesFuture = _fetchSchedules()),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Thử lại'),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor, foregroundColor: Colors.white),
                    ),
                  ],
                ),
              ),
            );
          }

          final allSchedules = snapshot.data!;

          // Lấy danh sách kỳ có trong dữ liệu
          final availableSemesters = allSchedules
              .map((s) => s['semester'] as String)
              .toSet()
              .toList()
            ..sort((a, b) => semesterOrder.indexOf(a).compareTo(semesterOrder.indexOf(b)));

          // Đảm bảo _selectedSemester hợp lệ
          if (!availableSemesters.contains(_selectedSemester) && availableSemesters.isNotEmpty) {
            _selectedSemester = availableSemesters.last;
          }

          // Lọc theo kỳ + ngày
          final semesterSchedules = allSchedules
              .where((s) => s['semester'] == _selectedSemester)
              .toList();

          final selectedDayName = daysFull[_selectedDay];
          final daySchedules = semesterSchedules
              .where((s) => s['dayOfWeek'] == selectedDayName)
              .toList()
            ..sort((a, b) => (a['startTime'] as String).compareTo(b['startTime'] as String));

          // Đếm môn theo từng ngày để hiện badge
          Map<int, int> countPerDay = {};
          for (int i = 0; i < daysFull.length; i++) {
            countPerDay[i] = semesterSchedules
                .where((s) => s['dayOfWeek'] == daysFull[i])
                .length;
          }

          return Column(
            children: [
              // Semester selector
              Container(
                color: primaryColor,
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: SizedBox(
                  height: 36,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: availableSemesters.length,
                    itemBuilder: (context, index) {
                      final sem = availableSemesters[index];
                      final isSelected = sem == _selectedSemester;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedSemester = sem),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.white : Colors.white24,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            sem,
                            style: TextStyle(
                              color: isSelected ? primaryColor : Colors.white,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Day selector
              Container(
                color: Colors.green.shade50,
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(7, (index) {
                    final isSelected = index == _selectedDay;
                    final count = countPerDay[index] ?? 0;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedDay = index),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: isSelected ? primaryColor : Colors.transparent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? primaryColor : Colors.transparent,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              days[index],
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.black87,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          if (count > 0)
                            Positioned(
                              top: -2,
                              right: -2,
                              child: Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: isSelected ? Colors.orange : primaryColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    '$count',
                                    style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                ),
              ),

              // Schedule list
              Expanded(
                child: daySchedules.isEmpty
                    ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.event_available, size: 72, color: Colors.grey[300]),
                      const SizedBox(height: 12),
                      Text(
                        'Không có lịch học',
                        style: TextStyle(color: Colors.grey[500], fontSize: 16),
                      ),
                      Text(
                        '${days[_selectedDay]} - $_selectedSemester',
                        style: TextStyle(color: Colors.grey[400], fontSize: 13),
                      ),
                    ],
                  ),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: daySchedules.length,
                  itemBuilder: (context, index) {
                    final item = daySchedules[index];
                    final subject = item['subjectName'] as String;
                    final color = _subjectColor(subject);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // Color bar
                          Container(
                            width: 5,
                            height: 80,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: const BorderRadius.horizontal(left: Radius.circular(14)),
                            ),
                          ),
                          const SizedBox(width: 14),
                          // Time column
                          Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  item['startTime'] as String,
                                  style: TextStyle(
                                    color: color,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 14),
                          // Content
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    subject,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: Color(0xFF1C1C1E),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Icon(Icons.room_outlined, size: 14, color: Colors.grey[500]),
                                      const SizedBox(width: 4),
                                      Text(
                                        item['room'] as String,
                                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}