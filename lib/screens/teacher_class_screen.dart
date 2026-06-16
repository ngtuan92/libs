import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'teacher_students_screen.dart';

class TeacherClassScreen extends StatefulWidget {
  final int teacherId;
  const TeacherClassScreen({super.key, required this.teacherId});

  @override
  State<TeacherClassScreen> createState() => _TeacherClassScreenState();
}

class _TeacherClassScreenState extends State<TeacherClassScreen> {
  List<dynamic> _classes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadClasses();
  }

  Future<void> _loadClasses() async {
    try {
      final data = await ApiService.getTeacherClasses(widget.teacherId);
      setState(() { _classes = data; _isLoading = false; });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFE8732A);
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        title: const Text('Danh sách lớp',
            style: TextStyle(color: Color(0xFF1C1C1E),
                fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white, elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFFE8732A)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: orange))
          : _classes.isEmpty
          ? const Center(child: Text('Không có lớp nào'))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _classes.length,
        itemBuilder: (_, i) {
          final c = _classes[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TeacherStudentsScreen(
                    classId:     (c['classId'] ?? c['id'] ?? 0) as int,
                    classCode:   c['classCode'] ?? '',
                    subjectName: c['subjectName'] ?? '',
                    semester:    c['semester'] ?? '',
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  Container(
                    width: 52, height: 52,
                    decoration: BoxDecoration(
                        color: orange,
                        borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.class_outlined,
                        color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c['classCode'],
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15)),
                        const SizedBox(height: 4),
                        Text(c['subjectName'],
                            style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 13)),
                        const SizedBox(height: 4),
                        Row(children: [
                          Icon(Icons.people_outline,
                              size: 14, color: Colors.grey[500]),
                          const SizedBox(width: 4),
                          Text('${c['studentCount']} học sinh',
                              style: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 12)),
                          const SizedBox(width: 12),
                          Icon(Icons.calendar_today_outlined,
                              size: 14, color: Colors.grey[500]),
                          const SizedBox(width: 4),
                          Text(c['semester'],
                              style: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 12)),
                        ]),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right,
                      color: Color(0xFFE8732A)),
                ]),
              ),
            ),
          );
        },
      ),
    );
  }
}