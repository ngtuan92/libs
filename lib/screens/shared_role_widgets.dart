import 'package:flutter/material.dart';
import 'login_screen.dart';

// ✅ Bỏ dấu _ để export được sang file khác

PreferredSizeWidget buildAppBar(
    BuildContext context, Color primaryOrange, String roleLabel) {
  return AppBar(
    backgroundColor: Colors.white,
    elevation: 0,
    titleSpacing: 16,
    title: Row(
      children: [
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
          Text(roleLabel,
              style: TextStyle(color: Colors.grey[500],
                  fontSize: 11, fontWeight: FontWeight.normal)),
        ]),
      ],
    ),
    actions: [
      Padding(
        padding: const EdgeInsets.only(right: 12),
        child: GestureDetector(
          onTap: () => Navigator.pushReplacement(context,
              MaterialPageRoute(builder: (_) => const LoginScreen())),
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
  );
}

Widget buildBanner(Color primaryOrange, String title,
    String subtitle, IconData icon) {
  return Container(
    width: double.infinity,
    color: const Color(0xFFFFF8F3),
    padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
    child: Column(children: [
      Icon(icon, size: 56, color: primaryOrange),
      const SizedBox(height: 16),
      Text(title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold,
              color: Color(0xFF1C1C1E), height: 1.3)),
      const SizedBox(height: 8),
      Text(subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: Colors.grey[600])),
    ]),
  );
}

class RoleMenuCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final Color primaryOrange;
  final VoidCallback? onTap;

  const RoleMenuCard({
    super.key,
    required this.item,
    required this.primaryOrange,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ?? () {},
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
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(color: primaryOrange,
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
        ]),
      ),
    );
  }
}