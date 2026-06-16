import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AdminRolesScreen extends StatefulWidget {
  const AdminRolesScreen({super.key});

  @override
  State<AdminRolesScreen> createState() => _AdminRolesScreenState();
}

class _AdminRolesScreenState extends State<AdminRolesScreen> {
  List<dynamic> _users    = [];
  List<dynamic> _filtered = [];
  List<dynamic> _roles    = [];
  bool _isLoading = true;
  final _searchCtrl = TextEditingController();
  String _filterRole = '';

  @override
  void initState() {
    super.initState();
    _loadAll();
    _searchCtrl.addListener(_filter);
  }

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  Future<void> _loadAll() async {
    try {
      final results = await Future.wait([
        ApiService.getAdminUsers(),
        ApiService.getAdminRoles(),
      ]);
      setState(() {
        _users    = results[0];
        _filtered = results[0];
        _roles    = results[1];
        _isLoading = false;
      });
    } catch (_) { setState(() => _isLoading = false); }
  }

  void _filter() {
    final q = _searchCtrl.text.toLowerCase();
    setState(() {
      _filtered = _users.where((u) {
        final matchQ = q.isEmpty ||
            (u['name']      ?? '').toLowerCase().contains(q) ||
            (u['email']     ?? '').toLowerCase().contains(q) ||
            (u['studentId'] ?? '').toLowerCase().contains(q);
        final matchR = _filterRole.isEmpty ||
            List<String>.from(u['roles'] ?? []).contains(_filterRole);
        return matchQ && matchR;
      }).toList();
    });
  }

  void _showMsg(String msg, {bool isError = false}) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red[400] : Colors.green[400],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));

  void _showRoleDialog(Map<String, dynamic> u) {
    final currentRoles = List<String>.from(u['roles'] ?? []);
    List<int> selected = _roles
        .where((r) => currentRoles.contains(r['name']))
        .map<int>((r) => r['id'] as int)
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setS) =>
          Padding(
            padding: EdgeInsets.only(
                left: 20, right: 20, top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  CircleAvatar(
                    backgroundColor: const Color(0xFFE8732A).withOpacity(0.1),
                    child: Text((u['name'] ?? '?')[0].toUpperCase(),
                        style: const TextStyle(
                            color: Color(0xFFE8732A),
                            fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 12),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(u['name'] ?? '',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15)),
                    Text(u['email'] ?? '',
                        style: TextStyle(
                            color: Colors.grey[500], fontSize: 12)),
                  ]),
                ]),
                const SizedBox(height: 6),
                Text('Thay đổi sẽ ghi đè toàn bộ role hiện tại',
                    style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                const SizedBox(height: 16),
                const Text('Chọn roles:',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                ..._roles.map((r) {
                  final checked = selected.contains(r['id'] as int);
                  return GestureDetector(
                    onTap: () => setS(() => checked
                        ? selected.remove(r['id'] as int)
                        : selected.add(r['id'] as int)),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: checked
                            ? const Color(0xFFFFF4ED)
                            : const Color(0xFFF2F2F7),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: checked
                                ? const Color(0xFFE8732A)
                                : Colors.transparent),
                      ),
                      child: Row(children: [
                        Icon(
                          checked
                              ? Icons.check_box
                              : Icons.check_box_outline_blank,
                          color: checked
                              ? const Color(0xFFE8732A) : Colors.grey,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Text(r['name'],
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: checked
                                    ? const Color(0xFFE8732A)
                                    : const Color(0xFF1C1C1E))),
                      ]),
                    ),
                  );
                }),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE8732A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () async {
                      Navigator.pop(ctx);
                      final res = await ApiService.assignAdminRoles(
                          u['id'], selected);
                      if (res['success']) {
                        _showMsg('Cập nhật quyền thành công ✓');
                        _loadAll();
                      } else {
                        _showMsg(res['message'] ?? 'Có lỗi xảy ra',
                            isError: true);
                      }
                    },
                    child: const Text('Lưu phân quyền',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
      ),
    );
  }

  Widget _roleBadge(String role) {
    final colors = {
      'Student': [const Color(0xFFEFF6FF), const Color(0xFF2563EB)],
      'Teacher': [const Color(0xFFFFF4ED), const Color(0xFFE8732A)],
      'Admin':   [const Color(0xFFFDF4FF), const Color(0xFF9333EA)],
    };
    final c = colors[role] ?? [Colors.grey.shade100, Colors.grey];
    return Container(
      margin: const EdgeInsets.only(right: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
          color: c[0], borderRadius: BorderRadius.circular(20)),
      child: Text(role,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
              color: c[1])),
    );
  }

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFE8732A);
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        title: const Text('Phân quyền',
            style: TextStyle(color: Color(0xFF1C1C1E),
                fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: Colors.white, elevation: 0,
        iconTheme: const IconThemeData(color: orange),
      ),
      body: Column(children: [
        // Search + filter
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(children: [
            TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Tìm theo tên, email, mã SV...',
                hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                prefixIcon: Icon(Icons.search, color: Colors.grey[400], size: 20),
                filled: true,
                fillColor: const Color(0xFFF2F2F7),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                _FilterChip('Tất cả', '', _filterRole, (v) {
                  setState(() => _filterRole = v);
                  _filter();
                }),
                ..._roles.map((r) => _FilterChip(
                    r['name'], r['name'], _filterRole, (v) {
                  setState(() => _filterRole = v);
                  _filter();
                })),
              ]),
            ),
          ]),
        ),

        // List
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: orange))
              : RefreshIndicator(
            color: orange,
            onRefresh: _loadAll,
            child: _filtered.isEmpty
                ? const Center(child: Text('Không tìm thấy kết quả'))
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _filtered.length,
              itemBuilder: (_, i) {
                final u = _filtered[i];
                final roles = List<String>.from(u['roles'] ?? []);
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 1,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6),
                    leading: CircleAvatar(
                      backgroundColor: orange.withOpacity(0.1),
                      child: Text(
                        (u['name'] ?? '?')[0].toUpperCase(),
                        style: const TextStyle(
                            color: orange,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(u['name'] ?? '',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(u['studentId'] ?? '',
                            style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 12)),
                        if (roles.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Row(children: roles
                              .map(_roleBadge).toList()),
                        ] else
                          Text('Chưa có role',
                              style: TextStyle(
                                  color: Colors.grey[400],
                                  fontSize: 12,
                                  fontStyle: FontStyle.italic)),
                      ],
                    ),
                    trailing: TextButton(
                      onPressed: () => _showRoleDialog(u),
                      child: const Text('Phân quyền',
                          style: TextStyle(
                              color: orange,
                              fontWeight: FontWeight.w600,
                              fontSize: 13)),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ]),
    );
  }
}

Widget _FilterChip(String label, String value, String current,
    void Function(String) onTap) {
  final selected = current == value;
  return GestureDetector(
    onTap: () => onTap(value),
    child: Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFFE8732A) : const Color(0xFFF2F2F7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 13, fontWeight: FontWeight.w600,
              color: selected ? Colors.white : Colors.grey[600])),
    ),
  );
}