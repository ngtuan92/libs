import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool _isLoading = true;
  Map<String, dynamic> _stats = {};

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final data = await ApiService.getAdminStats();
      setState(() { _stats = data; _isLoading = false; });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFE8732A);
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        title: const Text('Thống kê hệ thống',
            style: TextStyle(color: Color(0xFF1C1C1E),
                fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: Colors.white, elevation: 0,
        iconTheme: const IconThemeData(color: orange),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_outlined, color: orange),
            onPressed: () {
              setState(() => _isLoading = true);
              _loadStats();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: orange))
          : RefreshIndicator(
        color: orange,
        onRefresh: _loadStats,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stat Cards
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.4,
                children: [
                  _StatCard(
                    label: 'Tổng người dùng',
                    value: '${_stats['totalUsers'] ?? 0}',
                    icon: Icons.people_outline,
                    color: const Color(0xFF2563EB),
                    bg: const Color(0xFFEFF6FF),
                  ),
                  _StatCard(
                    label: 'Học sinh',
                    value: '${_stats['totalStudents'] ?? 0}',
                    icon: Icons.school_outlined,
                    color: const Color(0xFF16A34A),
                    bg: const Color(0xFFF0FDF4),
                  ),
                  _StatCard(
                    label: 'Giảng viên',
                    value: '${_stats['totalTeachers'] ?? 0}',
                    icon: Icons.cast_for_education_outlined,
                    color: orange,
                    bg: const Color(0xFFFFF4ED),
                  ),
                  _StatCard(
                    label: 'Quản trị viên',
                    value: '${_stats['totalAdmins'] ?? 0}',
                    icon: Icons.admin_panel_settings_outlined,
                    color: const Color(0xFF9333EA),
                    bg: const Color(0xFFFDF4FF),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Role distribution
              const Text('Phân bố theo role',
                  style: TextStyle(fontWeight: FontWeight.bold,
                      fontSize: 15, color: Color(0xFF1C1C1E))),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEEEEEE)),
                  boxShadow: [BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10)],
                ),
                child: Column(
                  children: [
                    for (final r in (_stats['roleDistribution'] ?? []))
                      _RoleBar(
                        role: r['role'] ?? '',
                        count: r['count'] ?? 0,
                        total: _stats['totalUsers'] ?? 1,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color, bg;
  const _StatCard({required this.label, required this.value,
    required this.icon, required this.color, required this.bg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEEEE)),
        boxShadow: [BoxShadow(
            color: Colors.black.withOpacity(0.04), blurRadius: 10)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 20),
        ),
        const Spacer(),
        Text(value, style: TextStyle(fontSize: 24,
            fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ]),
    );
  }
}

class _RoleBar extends StatelessWidget {
  final String role;
  final int count, total;
  const _RoleBar({required this.role, required this.count, required this.total});

  Color get color {
    switch (role) {
      case 'Student': return const Color(0xFF2563EB);
      case 'Teacher': return const Color(0xFFE8732A);
      case 'Admin':   return const Color(0xFF9333EA);
      default:        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? count / total : 0.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(role, style: const TextStyle(
              fontWeight: FontWeight.w600, fontSize: 13)),
          Text('$count người',
              style: TextStyle(fontSize: 12, color: Colors.grey[500])),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: pct.toDouble(),
            minHeight: 8,
            backgroundColor: const Color(0xFFF3F4F6),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
        const SizedBox(height: 4),
        Text('${(pct * 100).round()}%',
            style: TextStyle(fontSize: 11, color: Colors.grey[500])),
      ]),
    );
  }
}