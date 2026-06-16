import 'package:flutter/material.dart';
import 'package:wellcomeapp/screens/shared_role_widgets.dart';
import 'admin_dashboard_screen.dart';
import 'admin_users_screen.dart';
import 'admin_roles_screen.dart';
import 'chat_list_screen.dart';
import '../services/api_service.dart';

class AdminScreen extends StatelessWidget {
  final String name;
  const AdminScreen({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    const primaryOrange = Color(0xFFE8732A);
    final int numericId = ApiService.currentUser?.id ?? 0;

    final menuItems = [
      {
        'title':    'Quản lý User',
        'subtitle': 'Thêm, sửa, xóa tài khoản',
        'icon':     Icons.manage_accounts_outlined,
        'screen':   const AdminUsersScreen(),
      },
      {
        'title':    'Phân quyền',
        'subtitle': 'Gán role cho tài khoản',
        'icon':     Icons.admin_panel_settings_outlined,
        'screen':   const AdminRolesScreen(),
      },
      {
        'title':    'Thống kê',
        'subtitle': 'Báo cáo và số liệu hệ thống',
        'icon':     Icons.bar_chart_outlined,
        'screen':   const AdminDashboardScreen(),
      },
      {
        'title':    'Cài đặt',
        'subtitle': 'Cấu hình hệ thống',
        'icon':     Icons.settings_outlined,
        'screen':   const AdminDashboardScreen(), // placeholder
      },
      {
        'title':    'Tin nhắn',
        'subtitle': 'Chat với users',
        'icon':     Icons.chat_bubble_outline,
        'screen':   ChatListScreen(userId: numericId),
      },
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: buildAppBar(context, primaryOrange, 'Admin'),
      body: SingleChildScrollView(
        child: Column(children: [
          buildBanner(
            primaryOrange,
            'Xin chào, $name 🛠️',
            'Quản lý toàn bộ hệ thống Student Portal',
            Icons.dashboard,
          ),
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
                primaryOrange: primaryOrange,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => menuItems[i]['screen'] as Widget,
                  ),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}