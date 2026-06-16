import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'package:http/http.dart' as http;

class ListDiemHKScreen extends StatefulWidget {
  const ListDiemHKScreen({super.key});

  @override
  State<ListDiemHKScreen> createState() => _ListDiemHKScreenState();
}

class _ListDiemHKScreenState extends State<ListDiemHKScreen> {
  late Future<List<dynamic>> _gradesFuture;
  String _selectedSemester = 'TẤT CẢ';

  Future<List<dynamic>> _fetchGrades() async {
    final response = await http
        .get(Uri.parse('${ApiService.baseUrl}/grade/${ApiService.currentUser?.studentId ?? ''}'))
        .timeout(const Duration(seconds: 10));
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Status: ${response.statusCode}');
  }

  @override
  void initState() {
    super.initState();
    _gradesFuture = _fetchGrades();
  }

  Color _getScoreColor(double score) {
    if (score >= 9.0) return const Color(0xFF2E7D32);
    if (score >= 8.0) return const Color(0xFF1565C0);
    if (score >= 7.0) return const Color(0xFFE8732A);
    return Colors.red;
  }

  String _getGrade(double score) {
    if (score >= 9.0) return 'A+';
    if (score >= 8.5) return 'A';
    if (score >= 8.0) return 'B+';
    if (score >= 7.0) return 'B';
    if (score >= 6.0) return 'C+';
    if (score >= 5.0) return 'C';
    return 'F';
  }

  @override
  Widget build(BuildContext context) {
    const primaryOrange = Color(0xFFE8732A);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Bảng điểm học sinh'),
        backgroundColor: primaryOrange,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _gradesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Color(0xFFE8732A)),
                  SizedBox(height: 16),
                  Text('Đang tải dữ liệu...'),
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
                      onPressed: () => setState(() => _gradesFuture = _fetchGrades()),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Thử lại'),
                      style: ElevatedButton.styleFrom(backgroundColor: primaryOrange, foregroundColor: Colors.white),
                    ),
                  ],
                ),
              ),
            );
          }

          final allGrades = snapshot.data!;

          // Lấy danh sách kỳ học (đã sắp xếp)
          final semesterOrder = ['FALL2023','SPRING2024','SUMMER2024','FALL2024',
            'SPRING2025','SUMMER2025','FALL2025','SPRING2026','SUMMER2026'];
          final semesters = allGrades
              .map((g) => g['semester'] as String)
              .toSet()
              .toList()
            ..sort((a, b) => semesterOrder.indexOf(b).compareTo(semesterOrder.indexOf(a)));

          // Lọc dữ liệu theo kỳ được chọn
          final filtered = _selectedSemester == 'TẤT CẢ'
              ? allGrades
              : allGrades.where((g) => g['semester'] == _selectedSemester).toList();

          // Nhóm theo kỳ nếu xem tất cả
          final Map<String, List<dynamic>> groupedBySemester = {};
          for (final g in filtered) {
            final sem = g['semester'] as String;
            groupedBySemester.putIfAbsent(sem, () => []).add(g);
          }

          // Tính GPA cho từng kỳ
          Map<String, double> semesterGPA = {};
          for (final entry in groupedBySemester.entries) {
            final scores = entry.value.map((g) => (g['score'] as num).toDouble()).toList();
            semesterGPA[entry.key] = scores.reduce((a, b) => a + b) / scores.length;
          }

          // Tính GPA tổng
          final allScores = filtered.map((g) => (g['score'] as num).toDouble()).toList();
          final totalGPA = allScores.isEmpty ? 0.0 : allScores.reduce((a, b) => a + b) / allScores.length;
          final xepLoai = totalGPA >= 9.0 ? 'Xuất sắc'
              : totalGPA >= 8.0 ? 'Giỏi'
              : totalGPA >= 7.0 ? 'Khá'
              : totalGPA >= 5.0 ? 'Trung bình' : 'Yếu';
          final xepLoaiColor = totalGPA >= 9.0 ? const Color(0xFF2E7D32)
              : totalGPA >= 8.0 ? const Color(0xFF1565C0)
              : totalGPA >= 7.0 ? primaryOrange : Colors.red;

          return Column(
            children: [
              // GPA Summary Card
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE8732A), Color(0xFFFF9A5C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.orange.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(children: [
                      const Text('GPA', style: TextStyle(color: Colors.white70, fontSize: 13)),
                      Text(totalGPA.toStringAsFixed(2),
                          style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                    ]),
                    Container(width: 1, height: 40, color: Colors.white38),
                    Column(children: [
                      const Text('Xếp loại', style: TextStyle(color: Colors.white70, fontSize: 13)),
                      Text(xepLoai,
                          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold,
                              shadows: [Shadow(color: xepLoaiColor.withOpacity(0.5), blurRadius: 4)])),
                    ]),
                    Container(width: 1, height: 40, color: Colors.white38),
                    Column(children: [
                      const Text('Môn học', style: TextStyle(color: Colors.white70, fontSize: 13)),
                      Text('${filtered.length}',
                          style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                    ]),
                  ],
                ),
              ),

              // Semester Filter Tabs
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: semesters.length + 1,
                  itemBuilder: (context, index) {
                    final label = index == 0 ? 'TẤT CẢ' : semesters[index - 1];
                    final isSelected = _selectedSemester == label;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedSemester = label),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? primaryOrange : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: isSelected ? primaryOrange : Colors.grey.shade300),
                          boxShadow: isSelected ? [BoxShadow(color: primaryOrange.withOpacity(0.3), blurRadius: 6)] : [],
                        ),
                        child: Text(
                          label,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.grey[700],
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 12),

              // Grade Table
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    // Nếu xem TẤT CẢ → nhóm theo kỳ
                    if (_selectedSemester == 'TẤT CẢ')
                      ...semesterOrder
                          .where((sem) => groupedBySemester.containsKey(sem))
                          .map((sem) => _buildSemesterGroup(
                        sem,
                        groupedBySemester[sem]!,
                        semesterGPA[sem]!,
                        primaryOrange,
                      ))
                    else ...[
                      _buildTableHeader(primaryOrange),
                      ...filtered.asMap().entries.map((entry) =>
                          _buildTableRow(entry.key, entry.value, primaryOrange)),
                      const SizedBox(height: 12),
                      _buildSemesterGPACard(
                          _selectedSemester, semesterGPA[_selectedSemester] ?? 0, primaryOrange),
                    ],
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSemesterGroup(String semester, List<dynamic> grades, double gpa, Color primaryOrange) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Semester header
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 6),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: primaryOrange,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(semester,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
              ),
              const SizedBox(width: 8),
              Text('GPA: ${gpa.toStringAsFixed(2)}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            ],
          ),
        ),
        _buildTableHeader(primaryOrange),
        ...grades.asMap().entries.map((entry) =>
            _buildTableRow(entry.key, entry.value, primaryOrange)),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildTableHeader(Color primaryOrange) {
    return Container(
      decoration: BoxDecoration(
        color: primaryOrange,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
      ),
      child: const Row(
        children: [
          Expanded(flex: 3, child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Text('Môn học', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
          )),
          Expanded(child: Padding(
            padding: EdgeInsets.all(10),
            child: Text('Điểm', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13), textAlign: TextAlign.center),
          )),
          Expanded(child: Padding(
            padding: EdgeInsets.all(10),
            child: Text('Hạng', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13), textAlign: TextAlign.center),
          )),
        ],
      ),
    );
  }

  Widget _buildTableRow(int index, dynamic g, Color primaryOrange) {
    final score = (g['score'] as num).toDouble();
    final color = _getScoreColor(score);
    return Container(
      decoration: BoxDecoration(
        color: index % 2 == 0 ? Colors.grey.shade50 : Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200),
          left: BorderSide(color: Colors.grey.shade200),
          right: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Row(
        children: [
          Expanded(flex: 3, child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Text(g['subject'] ?? '', style: const TextStyle(fontSize: 13)),
          )),
          Expanded(child: Padding(
            padding: const EdgeInsets.all(10),
            child: Text(score.toStringAsFixed(1),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
          )),
          Expanded(child: Padding(
            padding: const EdgeInsets.all(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(_getGrade(score),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildSemesterGPACard(String semester, double gpa, Color primaryOrange) {
    final xepLoai = gpa >= 9.0 ? 'Xuất sắc' : gpa >= 8.0 ? 'Giỏi' : gpa >= 7.0 ? 'Khá' : 'Trung bình';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Column(children: [
            const Text('GPA kỳ này', style: TextStyle(color: Colors.grey, fontSize: 12)),
            Text(gpa.toStringAsFixed(2),
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryOrange)),
          ]),
          Column(children: [
            const Text('Xếp loại', style: TextStyle(color: Colors.grey, fontSize: 12)),
            Text(xepLoai,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green)),
          ]),
        ],
      ),
    );
  }
}