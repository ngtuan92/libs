import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../services/api_service.dart';

class TeacherStudentsScreen extends StatefulWidget {
  final int    classId;
  final String classCode;
  final String subjectName;
  final String semester;

  const TeacherStudentsScreen({
    super.key,
    required this.classId,
    required this.classCode,
    required this.subjectName,
    required this.semester,
  });

  @override
  State<TeacherStudentsScreen> createState() => _TeacherStudentsScreenState();
}

class _TeacherStudentsScreenState extends State<TeacherStudentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  List<dynamic> _students = [];
  bool _isLoading    = true;
  bool _isImporting  = false;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _loadStudents();
  }

  @override
  void dispose() { _tabCtrl.dispose(); super.dispose(); }

  Future<void> _loadStudents() async {
    try {
      final data = await ApiService.getClassStudents(widget.classId);
      setState(() { _students = data; _isLoading = false; });
    } catch (_) { setState(() => _isLoading = false); }
  }

  // Import danh sách SV từ Excel
  Future<void> _importStudents() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx', 'xls'],
    );
    if (result == null) return;

    setState(() => _isImporting = true);
    final res = await ApiService.importStudentsExcel(
        result.files.single.path!, widget.classId);
    setState(() => _isImporting = false);

    _showMsg(res['success']
        ? '✅ ${res['data']['message']}'
        : res['message'], isError: !res['success']);

    if (res['success']) _loadStudents();
  }

  // Import điểm từ Excel
  Future<void> _importGrades() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx', 'xls'],
    );
    if (result == null) return;

    setState(() => _isImporting = true);
    final res = await ApiService.importGradesExcel(
        result.files.single.path!, widget.semester);
    setState(() => _isImporting = false);

    final data = res['data'];
    _showMsg(res['success']
        ? '✅ Import ${data['imported']} điểm thành công'
        : res['message'], isError: !res['success']);

    // Hiển thị lỗi nếu có
    if (res['success'] && data['errors'] != null &&
        (data['errors'] as List).isNotEmpty) {
      _showErrorDialog(List<String>.from(data['errors']));
    }
  }

  void _showErrorDialog(List<String> errors) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Một số dòng bị lỗi'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: errors.map((e) =>
                Padding(padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text('• $e', style: const TextStyle(fontSize: 13)))
            ).toList(),
          ),
        ),
        actions: [TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'))],
      ),
    );
  }

  void _showMsg(String msg, {bool isError = false}) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red[400] : Colors.green[400],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFE8732A);
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.classCode,
              style: const TextStyle(color: Color(0xFF1C1C1E),
                  fontWeight: FontWeight.bold, fontSize: 16)),
          Text(widget.subjectName,
              style: TextStyle(color: Colors.grey[500], fontSize: 12)),
        ]),
        backgroundColor: Colors.white, elevation: 0,
        iconTheme: const IconThemeData(color: orange),
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: orange,
          unselectedLabelColor: Colors.grey,
          indicatorColor: orange,
          tabs: const [
            Tab(text: 'Danh sách HS'),
            Tab(text: 'Import Excel'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          // Tab 1: Danh sách SV
          _isLoading
              ? const Center(child: CircularProgressIndicator(color: orange))
              : RefreshIndicator(
            onRefresh: _loadStudents,
            child: _students.isEmpty
                ? const Center(child: Text('Chưa có học sinh'))
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _students.length,
              itemBuilder: (_, i) {
                final s = _students[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: orange.withOpacity(0.1),
                      child: Text(s['name'][0],
                          style: const TextStyle(
                              color: orange,
                              fontWeight: FontWeight.bold)),
                    ),
                    title: Text(s['name'],
                        style: const TextStyle(
                            fontWeight: FontWeight.w600)),
                    subtitle: Text(
                        '${s['studentId']}  •  ${s['email']}',
                        style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 12)),
                  ),
                );
              },
            ),
          ),

          // Tab 2: Import Excel
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(children: [

              // Import SV
              _ImportCard(
                title: 'Import danh sách học sinh',
                subtitle: 'File Excel cần có cột:\nA: StudentId',
                icon: Icons.people_outlined,
                color: orange,
                buttonLabel: 'Chọn file .xlsx',
                isLoading: _isImporting,
                onTap: _importStudents,
                template: [
                  ['StudentId'],
                  ['HE180001'],
                  ['HE180002'],
                ],
              ),
              const SizedBox(height: 16),

              // Import điểm
              _ImportCard(
                title: 'Import điểm hàng loạt',
                subtitle: 'File Excel cần có cột:\nA: StudentId  B: Subject  C: Score',
                icon: Icons.grade_outlined,
                color: Colors.blue,
                buttonLabel: 'Chọn file .xlsx',
                isLoading: _isImporting,
                onTap: _importGrades,
                template: [
                  ['StudentId', 'Subject', 'Score'],
                  ['HE180001', 'C# Programming', '8.5'],
                  ['HE180002', 'C# Programming', '7.0'],
                ],
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

class _ImportCard extends StatelessWidget {
  final String title, subtitle, buttonLabel;
  final IconData icon;
  final Color color;
  final bool isLoading;
  final VoidCallback onTap;
  final List<List<String>> template;

  const _ImportCard({
    required this.title,    required this.subtitle,
    required this.icon,     required this.color,
    required this.buttonLabel, required this.isLoading,
    required this.onTap,    required this.template,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05),
            blurRadius: 10)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 10),
          Text(title,
              style: TextStyle(fontWeight: FontWeight.bold,
                  fontSize: 15, color: color)),
        ]),
        const SizedBox(height: 10),
        Text(subtitle,
            style: TextStyle(color: Colors.grey[600], fontSize: 13)),
        const SizedBox(height: 14),

        // Preview template
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade200)),
          child: Column(
            children: template.asMap().entries.map((e) {
              final isHeader = e.key == 0;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: e.value.map((cell) => Expanded(
                    child: Text(cell,
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: isHeader
                                ? FontWeight.bold : FontWeight.normal,
                            color: isHeader
                                ? color : Colors.grey[700])),
                  )).toList(),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: isLoading ? null : onTap,
            icon: isLoading
                ? const SizedBox(width: 16, height: 16,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.upload_file_outlined),
            label: Text(isLoading ? 'Đang xử lý...' : buttonLabel),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              backgroundColor: color,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ]),
    );
  }
}