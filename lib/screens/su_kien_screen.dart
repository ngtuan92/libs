import 'package:flutter/material.dart';
import '../services/api_service.dart';

class SuKienScreen extends StatefulWidget {
  const SuKienScreen({super.key});

  @override
  State<SuKienScreen> createState() => _SuKienScreenState();
}

class _SuKienScreenState extends State<SuKienScreen> {
  List<dynamic> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final id   = ApiService.currentUser?.id ?? 0;
      final data = await ApiService.getStudentNotifications(id);
      setState(() { _notifications = data; _isLoading = false; });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  String _formatDate(String raw) {
    try {
      final dt = DateTime.parse(raw).toLocal();
      return '${dt.day.toString().padLeft(2,'0')}/'
          '${dt.month.toString().padLeft(2,'0')}/'
          '${dt.year}  '
          '${dt.hour.toString().padLeft(2,'0')}:'
          '${dt.minute.toString().padLeft(2,'0')}';
    } catch (_) { return raw; }
  }

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFE8732A);
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        title: const Text('Thông báo',
            style: TextStyle(color: Color(0xFF1C1C1E),
                fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white, elevation: 0,
        iconTheme: const IconThemeData(color: orange),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: orange))
          : RefreshIndicator(
        onRefresh: _load,
        child: _notifications.isEmpty
            ? const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.notifications_off_outlined,
                  size: 64, color: Colors.grey),
              SizedBox(height: 12),
              Text('Chưa có thông báo nào',
                  style: TextStyle(color: Colors.grey)),
            ],
          ),
        )
            : ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _notifications.length,
          itemBuilder: (_, i) {
            final n = _notifications[i];
            return _NotificationCard(
              n: n,
              formatDate: _formatDate,
              orange: orange,
            );
          },
        ),
      ),
    );
  }
}

class _NotificationCard extends StatefulWidget {
  final Map<String, dynamic> n;
  final String Function(String) formatDate;
  final Color orange;

  const _NotificationCard({
    required this.n,
    required this.formatDate,
    required this.orange,
  });

  @override
  State<_NotificationCard> createState() => _NotificationCardState();
}

class _NotificationCardState extends State<_NotificationCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final n      = widget.n;
    final orange = widget.orange;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() => _expanded = !_expanded),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                // Icon
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                      color: orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12)),
                  child: Icon(Icons.campaign_outlined,
                      color: orange, size: 24),
                ),
                const SizedBox(width: 12),

                // Title + class badge
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(n['title'] ?? '',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Color(0xFF1C1C1E))),
                      const SizedBox(height: 4),
                      Row(children: [
                        // Class badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                              color: orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20)),
                          child: Text(n['className'] ?? '',
                              style: TextStyle(
                                  color: orange, fontSize: 11,
                                  fontWeight: FontWeight.w600)),
                        ),
                        const SizedBox(width: 8),
                        // Teacher name
                        Text('GV: ${n['teacherName'] ?? ''}',
                            style: TextStyle(
                                color: Colors.grey[500], fontSize: 11)),
                      ]),
                    ],
                  ),
                ),

                // Expand arrow
                Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: Colors.grey[400],
                ),
              ]),

              // Nội dung (ẩn/hiện khi bấm)
              if (_expanded) ...[
                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFEEEEEE)),
                const SizedBox(height: 12),
                Text(n['content'] ?? '',
                    style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 13, height: 1.5)),
                const SizedBox(height: 8),
                Row(children: [
                  Icon(Icons.access_time,
                      size: 13, color: Colors.grey[400]),
                  const SizedBox(width: 4),
                  Text(widget.formatDate(n['createdAt'] ?? ''),
                      style: TextStyle(
                          color: Colors.grey[400], fontSize: 11)),
                ]),
              ],
            ],
          ),
        ),
      ),
    );
  }
}