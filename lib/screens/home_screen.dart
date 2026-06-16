import 'package:flutter/material.dart';
import 'list_diem_hk_screen.dart';
import 'lich_hoc_screen.dart';
import 'su_kien_screen.dart';
import 'don_tu_screen.dart';
import 'clb_screen.dart';
import 'login_screen.dart';
import 'chat_list_screen.dart';
import '../services/api_service.dart';

class HomeScreen extends StatefulWidget {
  final String studentId;
  final String name;
  const HomeScreen({super.key, required this.studentId, required this.name});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _notifCount = 0;

  @override
  void initState() {
    super.initState();
    _loadNotifCount();
  }

  Future<void> _loadNotifCount() async {
    try {
      final id   = ApiService.currentUser?.id ?? 0;
      final data = await ApiService.getStudentNotifications(id);
      setState(() => _notifCount = data.length);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    const primaryOrange = Color(0xFFE8732A);
    const lightOrangeBg = Color(0xFFFFF8F3);

    // Lấy numeric Id từ session (dùng cho ChatListScreen)
    final int numericId = ApiService.currentUser?.id ?? 0;

    final List<Map<String, dynamic>> menuItems = [
      {
        'title': 'Điểm học kỳ',
        'subtitle': 'Xem điểm số và kết quả học tập theo từng học kỳ',
        'icon': Icons.school_outlined,
        'screen': const ListDiemHKScreen(),
      },
      {
        'title': 'Lịch học',
        'subtitle': 'Kiểm tra lịch học và thời khóa biểu của bạn',
        'icon': Icons.calendar_month_outlined,
        'screen': const LichHocScreen(),
      },
      {
        'title': 'Thông báo',
        'subtitle': 'Nhận thông báo từ giảng viên',
        'icon': Icons.notifications_outlined,
        'screen': const SuKienScreen(),
      },
      {
        'title': 'Đơn từ',
        'subtitle': 'Gửi và theo dõi các đơn từ, yêu cầu',
        'icon': Icons.description_outlined,
        'screen': const DonTuScreen(),
      },
      {
        'title': 'Câu lạc bộ',
        'subtitle': 'Khám phá và tham gia các câu lạc bộ',
        'icon': Icons.groups_outlined,
        'screen': const CLBScreen(),
      },
      {
        'title': 'Tin nhắn',
        'subtitle': 'Chat với giáo viên & học sinh khác',
        'icon': Icons.chat_bubble_outline,
        'screen': ChatListScreen(userId: numericId),
      },
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: Colors.black12,
        titleSpacing: 16,
        title: Row(children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
                color: primaryOrange,
                borderRadius: BorderRadius.circular(10)),
            child: const Center(
              child: Text('SP',
                  style: TextStyle(color: Colors.white,
                      fontWeight: FontWeight.bold, fontSize: 14)),
            ),
          ),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Student Portal',
                style: TextStyle(color: primaryOrange,
                    fontSize: 16, fontWeight: FontWeight.bold)),
            Text('Cổng thông tin học sinh',
                style: TextStyle(color: Colors.grey[500],
                    fontSize: 11, fontWeight: FontWeight.normal)),
          ]),
        ]),
        actions: [
          // Notification bell với badge
          Stack(children: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined,
                  color: Colors.black87, size: 26),
              onPressed: () async {
                await Navigator.push(context,
                    MaterialPageRoute(
                        builder: (_) => const SuKienScreen()));
                _loadNotifCount();
              },
            ),
            if (_notifCount > 0)
              Positioned(
                right: 8, top: 8,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                      color: Colors.red, shape: BoxShape.circle),
                  child: Text('$_notifCount',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 9,
                          fontWeight: FontWeight.bold)),
                ),
              ),
          ]),

          // Logout button
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () {
                ApiService.logout();
                Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()));
              },
              child: Container(
                width: 38, height: 38,
                decoration: BoxDecoration(
                    color: primaryOrange, shape: BoxShape.circle),
                child: const Icon(Icons.logout_outlined,
                    color: Colors.white, size: 22),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              color: lightOrangeBg,
              padding: const EdgeInsets.symmetric(
                  vertical: 48, horizontal: 24),
              child: Column(children: [
                Text(
                  'Xin chào, ${widget.name} 👋',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.bold,
                      color: Color(0xFF1C1C1E), height: 1.3),
                ),
                const SizedBox(height: 10),
                Text(
                  'Quản lý học tập và hoạt động của bạn một cách dễ dàng',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: Colors.grey[600]),
                ),
              ]),
            ),

            // Menu Cards — 2 cột, 3 hàng (6 cards)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _MenuCard(
                          item: menuItems[0], primaryOrange: primaryOrange)),
                      const SizedBox(width: 12),
                      Expanded(child: _MenuCard(
                          item: menuItems[1], primaryOrange: primaryOrange)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _MenuCard(
                          item: menuItems[2], primaryOrange: primaryOrange)),
                      const SizedBox(width: 12),
                      Expanded(child: _MenuCard(
                          item: menuItems[3], primaryOrange: primaryOrange)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _MenuCard(
                          item: menuItems[4], primaryOrange: primaryOrange)),
                      const SizedBox(width: 12),
                      Expanded(child: _MenuCard(
                          item: menuItems[5], primaryOrange: primaryOrange)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final Color primaryOrange;
  const _MenuCard({required this.item, required this.primaryOrange});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => item['screen'] as Widget)),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEEEEEE)),
          boxShadow: [BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10, offset: const Offset(0, 2))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(
                  color: primaryOrange,
                  borderRadius: BorderRadius.circular(14)),
              child: Icon(item['icon'] as IconData,
                  color: Colors.white, size: 26),
            ),
            const SizedBox(height: 14),
            Text(item['title'] as String,
                style: const TextStyle(fontWeight: FontWeight.bold,
                    fontSize: 15, color: Color(0xFF1C1C1E))),
            const SizedBox(height: 6),
            Text(item['subtitle'] as String,
                style: TextStyle(fontSize: 12,
                    color: Colors.grey[600], height: 1.4)),
            const SizedBox(height: 14),
            Row(children: [
              Text('Truy cập',
                  style: TextStyle(fontSize: 13, color: primaryOrange,
                      fontWeight: FontWeight.w600)),
              const SizedBox(width: 4),
              Icon(Icons.arrow_forward, size: 14, color: primaryOrange),
            ]),
          ],
        ),
      ),
    );
  }
}