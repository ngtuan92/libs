import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'package:intl/intl.dart';

class DonTuScreen extends StatefulWidget {
  const DonTuScreen({super.key});

  @override
  State<DonTuScreen> createState() => _DonTuScreenState();
}

class _DonTuScreenState extends State<DonTuScreen> {
  bool isLoading = true;
  List<dynamic> applications = [];
  List<dynamic> teachers = [];

  final loaiDon = [
    {'icon': Icons.credit_card_outlined, 'type': 'CardReissuance', 'title': 'Xin cấp lại thẻ học sinh', 'color': Colors.blue},
    {'icon': Icons.pause_circle_outline, 'type': 'StudyReservation', 'title': 'Xin bảo lưu kết quả học tập', 'color': Colors.orange},
    {'icon': Icons.swap_horiz, 'type': 'ClassTransfer', 'title': 'Xin chuyển lớp', 'color': Colors.teal},
    {'icon': Icons.help_outline, 'type': 'Other', 'title': 'Khác', 'color': Colors.grey},
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => isLoading = true);
    try {
      final user = ApiService.currentUser;
      if (user == null) return;

      if (user.isStudent) {
        final apps = await ApiService.getStudentApplications(user.id);
        final tchs = await ApiService.getTeachersForApplication(user.id);
        setState(() {
          applications = apps;
          teachers = tchs;
        });
      } else if (user.isTeacher) {
        final apps = await ApiService.getTeacherApplications(user.id);
        setState(() {
          applications = apps;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi tải dữ liệu: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void _showCreateDialog(Map<String, dynamic> loaiInfo) {
    if (teachers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Không tìm thấy giáo viên nào để gửi hệ thống')));
      return;
    }
    int? selectedTeacherId = teachers[0]['id'];
    final TextEditingController titleController = TextEditingController(text: 'Đơn ${loaiInfo['title']}');
    final TextEditingController contentController = TextEditingController();
    bool isSubmitting = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Tạo đơn mới'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Loại: ${loaiInfo['title']}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<int>(
                      value: selectedTeacherId,
                      decoration: const InputDecoration(labelText: 'Gửi cho Giáo viên', border: OutlineInputBorder()),
                      items: teachers.map((t) {
                        return DropdownMenuItem<int>(
                          value: t['id'],
                          child: Text('${t['name']} - ${t['phone'] ?? ''}'),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setDialogState(() => selectedTeacherId = val);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(labelText: 'Tiêu đề đơn', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: contentController,
                      maxLines: 4,
                      decoration: const InputDecoration(labelText: 'Nội dung chi tiết', border: OutlineInputBorder()),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting ? null : () => Navigator.pop(context),
                  child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
                  onPressed: isSubmitting ? null : () async {
                    if (titleController.text.trim().isEmpty || contentController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng nhập đầy đủ tiêu đề và nội dung')));
                      return;
                    }
                    
                    setDialogState(() => isSubmitting = true);
                    final res = await ApiService.createApplication(
                        ApiService.currentUser!.id,
                        selectedTeacherId!,
                        titleController.text.trim(),
                        loaiInfo['type'].toString(),
                        contentController.text.trim());
                        
                    setDialogState(() => isSubmitting = false);
                    if (res['success']) {
                      if (context.mounted) Navigator.pop(context);
                      _loadData();
                      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã gửi đơn thành công!')));
                    } else {
                      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'])));
                    }
                  },
                  child: isSubmitting ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Gửi Đơn'),
                ),
              ],
            );
          }
        );
      }
    );
  }

  Future<void> _updateStatus(int id, String status) async {
    final res = await ApiService.updateApplicationStatus(id, status);
    if (res['success']) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'])));
      _loadData();
    } else {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'])));
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Approved': return Colors.green;
      case 'Rejected': return Colors.red;
      default: return Colors.orange;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'Approved': return 'Đã duyệt';
      case 'Rejected': return 'Từ chối';
      default: return 'Đang chờ';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isStudent = ApiService.currentUser?.isStudent ?? false;
    final isTeacher = ApiService.currentUser?.isTeacher ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(isTeacher ? 'Đơn Học Sinh Gửi' : 'Đơn Từ Của Tôi'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
      ),
      body: isLoading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
          onRefresh: _loadData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isStudent) ...[
                  const Text('Gửi Đơn Mới', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 2.5,
                    ),
                    itemCount: loaiDon.length,
                    itemBuilder: (context, index) {
                      final item = loaiDon[index];
                      return InkWell(
                        onTap: () => _showCreateDialog(item),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          decoration: BoxDecoration(
                            color: (item['color'] as Color).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: (item['color'] as Color).withOpacity(0.3)),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          child: Row(
                            children: [
                              Icon(item['icon'] as IconData, color: item['color'] as Color, size: 22),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  item['title'] as String,
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                                  maxLines: 2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                ],
                const Text('Lịch sử đơn từ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                if (applications.isEmpty)
                  const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('Không có đơn nào', style: TextStyle(color: Colors.grey)))),
                ...applications.map((item) {
                  final statusRaw = item['status'] as String? ?? 'Pending';
                  DateTime? dt;
                  try {
                    dt = DateTime.parse(item['createdAt']);
                  } catch (e) {
                    dt = null;
                  }
                  
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(child: Text(item['title'] ?? 'Đơn', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(statusRaw).withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  _getStatusText(statusRaw),
                                  style: TextStyle(color: _getStatusColor(statusRaw), fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('Nội dung: ${item['content']}', style: TextStyle(color: Colors.grey[700], fontSize: 13)),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.person, size: 14, color: Colors.grey),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(isTeacher ? 'Người gửi: ${item['studentName']} (${item['studentCode']})' : 'Giáo viên duyệt: ${item['teacherName']}', 
                                  style: const TextStyle(fontSize: 12, color: Colors.grey)
                                )
                              ),
                              const Icon(Icons.access_time, size: 14, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text(dt != null ? DateFormat('dd/MM/yyyy HH:mm').format(dt.toLocal()) : '', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                          if (isTeacher && statusRaw == 'Pending') ...[
                            const Divider(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                OutlinedButton(
                                  onPressed: () => _updateStatus(item['id'], 'Rejected'),
                                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red, side: const BorderSide(color: Colors.red)),
                                  child: const Text('Từ chối'),
                                ),
                                const SizedBox(width: 10),
                                ElevatedButton(
                                  onPressed: () => _updateStatus(item['id'], 'Approved'),
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                                  child: const Text('Duyệt'),
                                ),
                              ],
                            )
                          ]
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
    );
  }
}