import 'package:flutter/material.dart';
import '../services/api_service.dart';

class TeacherNotificationScreen extends StatefulWidget {
  final int teacherId;
  const TeacherNotificationScreen({super.key, required this.teacherId});

  @override
  State<TeacherNotificationScreen> createState() =>
      _TeacherNotificationScreenState();
}

class _TeacherNotificationScreenState
    extends State<TeacherNotificationScreen> {
  List<dynamic> _classes = [];
  List<dynamic> _notifications = [];
  bool _isLoading = true;
  bool _isSending = false;

  int? _selectedClassId;
  final _titleCtrl   = TextEditingController();
  final _contentCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final classes = await ApiService.getTeacherClasses(widget.teacherId);
      final notifs  = await ApiService.getTeacherNotifications(widget.teacherId);
      setState(() {
        _classes       = classes;
        _notifications = notifs;
        _isLoading     = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _send() async {
    if (_titleCtrl.text.trim().isEmpty || _contentCtrl.text.trim().isEmpty) {
      _showMsg('Vui lòng điền đầy đủ tiêu đề và nội dung', isError: true);
      return;
    }
    setState(() => _isSending = true);
    final result = await ApiService.sendNotification(
      widget.teacherId,
      _titleCtrl.text.trim(),
      _contentCtrl.text.trim(),
      classId: _selectedClassId,
    );
    setState(() => _isSending = false);

    if (result['success']) {
      _titleCtrl.clear();
      _contentCtrl.clear();
      _showMsg('Gửi thông báo thành công!');
      _loadData();
    } else {
      _showMsg(result['message'], isError: true);
    }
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
        title: const Text('Thông báo',
            style: TextStyle(
                color: Color(0xFF1C1C1E), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white, elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFFE8732A)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: orange))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Form gửi thông báo
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10)]),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Gửi thông báo mới',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Color(0xFF1C1C1E))),
                  const SizedBox(height: 16),

                  // Chọn lớp
                  const Text('Gửi đến lớp',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: orange)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int?>(
                    value: _selectedClassId,
                    decoration: InputDecoration(
                      filled: true, fillColor: const Color(0xFFF2F2F7),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none),
                    ),
                    items: [
                      const DropdownMenuItem(
                          value: null, child: Text('📢 Tất cả lớp')),
                      ..._classes.map((c) => DropdownMenuItem(
                          value: c['id'] as int,
                          child: Text(c['classCode']))),
                    ],
                    onChanged: (v) =>
                        setState(() => _selectedClassId = v),
                  ),
                  const SizedBox(height: 14),

                  // Tiêu đề
                  const Text('Tiêu đề',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: orange)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _titleCtrl,
                    decoration: InputDecoration(
                      hintText: 'Nhập tiêu đề thông báo',
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      filled: true, fillColor: const Color(0xFFF2F2F7),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Nội dung
                  const Text('Nội dung',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: orange)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _contentCtrl,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Nhập nội dung thông báo...',
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      filled: true, fillColor: const Color(0xFFF2F2F7),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isSending ? null : _send,
                      icon: _isSending
                          ? const SizedBox(width: 16, height: 16,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.send_outlined),
                      label: Text(_isSending ? 'Đang gửi...' : 'Gửi thông báo'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: orange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Lịch sử thông báo
            const Text('Đã gửi',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF1C1C1E))),
            const SizedBox(height: 12),
            ..._notifications.map((n) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.notifications_outlined,
                          color: orange, size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(n['title'],
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14))),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                            color: orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20)),
                        child: Text(n['className'],
                            style: const TextStyle(
                                color: orange, fontSize: 11,
                                fontWeight: FontWeight.w600)),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    Text(n['content'],
                        style: TextStyle(
                            color: Colors.grey[600], fontSize: 13)),
                    const SizedBox(height: 6),
                    Text(n['createdAt'].toString().substring(0, 10),
                        style: TextStyle(
                            color: Colors.grey[400], fontSize: 11)),
                  ],
                ),
              ),
            )),
          ],
        ),
      ),
    );
  }
}