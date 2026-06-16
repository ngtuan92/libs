import 'package:flutter/material.dart';
import 'shared_role_widgets.dart';
import 'teacher_class_screen.dart';
import 'teacher_schedule_screen.dart';
import 'teacher_notification_screen.dart';
import '../services/api_service.dart';
import 'chat_list_screen.dart';
import 'don_tu_screen.dart';

class TeacherScreen extends StatelessWidget {
  final String teacherId;   // StudentId dạng string "GV001"
  final String name;

  const TeacherScreen({super.key, required this.teacherId, required this.name});

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFE8732A);

    // Lấy numeric Id từ session
    final int numericId = ApiService.currentUser != null
        ? (ApiService.currentUser!.id) : 0;

    final menuItems = [
      {
        'title': 'Quản lý lớp',
        'subtitle': 'Xem danh sách lớp đang dạy',
        'icon': Icons.class_outlined,
        'screen': TeacherClassScreen(teacherId: numericId),
      },
      {
        'title': 'Lịch dạy',
        'subtitle': 'Xem thời khóa biểu giảng dạy',
        'icon': Icons.calendar_month_outlined,
        'screen': TeacherScheduleScreen(teacherId: numericId),
      },
      {
        'title': 'Thông báo',
        'subtitle': 'Gửi thông báo đến học sinh',
        'icon': Icons.campaign_outlined,
        'screen': TeacherNotificationScreen(teacherId: numericId),
      },
      {
        'title':    'Tin nhắn',
        'subtitle': 'Chat với học sinh & giáo viên',
        'icon':     Icons.chat_bubble_outline,
        'screen':   ChatListScreen(userId: numericId),
      },
      {
        'title': 'Đơn từ',
        'subtitle': 'Duyệt các đơn do học sinh gửi',
        'icon': Icons.description_outlined,
        'screen': const DonTuScreen(),
      },
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: buildAppBar(context, orange, 'Giáo viên'),
      body: SingleChildScrollView(
        child: Column(children: [
          buildBanner(orange, 'Xin chào, $name 👋',
              'Quản lý lớp học và học sinh của bạn', Icons.school),
          Padding(
            padding: const EdgeInsets.all(20),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, crossAxisSpacing: 12,
                mainAxisSpacing: 12, childAspectRatio: 0.85,
              ),
              itemCount: menuItems.length,
              itemBuilder: (_, i) => RoleMenuCard(
                item: menuItems[i],
                primaryOrange: orange,
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(
                        builder: (_) => menuItems[i]['screen'] as Widget)),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}