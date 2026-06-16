import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  List<dynamic> _users = [];
  List<dynamic> _filtered = [];
  List<dynamic> _roles = [];
  bool _isLoading = true;
  final _searchCtrl = TextEditingController();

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
      _filtered = q.isEmpty
          ? _users
          : _users.where((u) =>
      (u['name']      ?? '').toLowerCase().contains(q) ||
          (u['email']     ?? '').toLowerCase().contains(q) ||
          (u['studentId'] ?? '').toLowerCase().contains(q)).toList();
    });
  }

  void _showMsg(String msg, {bool isError = false}) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red[400] : Colors.green[400],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));

  // ── Create ──────────────────────────────────────────
  void _showCreateDialog() {
    final sidCtrl  = TextEditingController();
    final nameCtrl = TextEditingController();
    final emailCtrl= TextEditingController();
    final passCtrl = TextEditingController();
    final phoneCtrl= TextEditingController();
    String? gender;
    List<int> selectedRoles = [];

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
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Thêm người dùng',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                  const SizedBox(height: 16),
                  _Field('Mã SV / GV *', sidCtrl,  hint: 'HE180001'),
                  _Field('Họ tên *',      nameCtrl, hint: 'Nguyễn Văn A'),
                  _Field('Email *',       emailCtrl, hint: 'example@fpt.edu.vn'),
                  _Field('Mật khẩu',     passCtrl,  hint: 'Mặc định: 123456', obscure: true),
                  _Field('SĐT',          phoneCtrl, hint: '0901234567'),
                  const SizedBox(height: 8),
                  const Text('Giới tính',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: gender,
                    decoration: _inputDeco(''),
                    items: const [
                      DropdownMenuItem(value: 'Nam', child: Text('Nam')),
                      DropdownMenuItem(value: 'Nữ', child: Text('Nữ')),
                    ],
                    onChanged: (v) => setS(() => gender = v),
                  ),
                  const SizedBox(height: 12),
                  const Text('Roles',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  ..._roles.map((r) => CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    activeColor: const Color(0xFFE8732A),
                    title: Text(r['name'], style: const TextStyle(fontSize: 14)),
                    value: selectedRoles.contains(r['id']),
                    onChanged: (v) => setS(() => v!
                        ? selectedRoles.add(r['id'])
                        : selectedRoles.remove(r['id'])),
                  )),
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
                        if (sidCtrl.text.isEmpty || nameCtrl.text.isEmpty || emailCtrl.text.isEmpty) {
                          _showMsg('Vui lòng điền đầy đủ thông tin bắt buộc', isError: true);
                          return;
                        }
                        Navigator.pop(ctx);
                        final res = await ApiService.createAdminUser({
                          'studentId': sidCtrl.text.trim(),
                          'name':      nameCtrl.text.trim(),
                          'email':     emailCtrl.text.trim(),
                          'password':  passCtrl.text.isEmpty ? '123456' : passCtrl.text,
                          'phone':     phoneCtrl.text.isEmpty ? null : phoneCtrl.text,
                          'gender':    gender,
                          'roleIds':   selectedRoles,
                        });
                        if (res['success']) {
                          _showMsg('Tạo user thành công ✓');
                          _loadAll();
                        } else {
                          _showMsg(res['message'] ?? 'Có lỗi xảy ra', isError: true);
                        }
                      },
                      child: const Text('Tạo user',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ),
    );
  }

  // ── Edit ────────────────────────────────────────────
  void _showEditDialog(Map<String, dynamic> u) {
    final nameCtrl  = TextEditingController(text: u['name']);
    final phoneCtrl = TextEditingController(text: u['phone'] ?? '');
    final passCtrl  = TextEditingController();
    String? gender  = u['gender'];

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
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Sửa: ${u['name']}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 17)),
                  const SizedBox(height: 16),
                  _Field('Họ tên',  nameCtrl),
                  _Field('SĐT',     phoneCtrl, hint: '0901234567'),
                  _Field('Mật khẩu mới', passCtrl,
                      hint: 'Để trống nếu không đổi', obscure: true),
                  const SizedBox(height: 8),
                  const Text('Giới tính',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: gender,
                    decoration: _inputDeco(''),
                    items: const [
                      DropdownMenuItem(value: 'Nam', child: Text('Nam')),
                      DropdownMenuItem(value: 'Nữ',  child: Text('Nữ')),
                    ],
                    onChanged: (v) => setS(() => gender = v),
                  ),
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
                        final res = await ApiService.updateAdminUser(u['id'], {
                          'name':     nameCtrl.text,
                          'phone':    phoneCtrl.text.isEmpty ? null : phoneCtrl.text,
                          'gender':   gender,
                          'password': passCtrl.text.isEmpty ? null : passCtrl.text,
                        });
                        if (res['success']) {
                          _showMsg('Cập nhật thành công ✓');
                          _loadAll();
                        } else {
                          _showMsg(res['message'] ?? 'Có lỗi xảy ra', isError: true);
                        }
                      },
                      child: const Text('Lưu',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ),
    );
  }

  // ── Delete ──────────────────────────────────────────
  void _confirmDelete(Map<String, dynamic> u) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Xác nhận xóa'),
        content: Text('Xóa user "${u['name']}"? Hành động này không thể hoàn tác.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final res = await ApiService.deleteAdminUser(u['id']);
              if (res['success']) {
                _showMsg('Đã xóa user ✓');
                _loadAll();
              } else {
                _showMsg('Xóa thất bại', isError: true);
              }
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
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
        title: const Text('Quản lý User',
            style: TextStyle(color: Color(0xFF1C1C1E),
                fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: Colors.white, elevation: 0,
        iconTheme: const IconThemeData(color: orange),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: orange,
        onPressed: _showCreateDialog,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(children: [
        // Search bar
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: TextField(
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
        ),

        // User list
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
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(children: [
                      CircleAvatar(
                        backgroundColor:
                        orange.withOpacity(0.1),
                        child: Text(
                          (u['name'] ?? '?')[0].toUpperCase(),
                          style: const TextStyle(
                              color: orange,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(u['name'] ?? '',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14)),
                              const SizedBox(height: 2),
                              Text(
                                  '${u['studentId']}  •  ${u['email']}',
                                  style: TextStyle(
                                      color: Colors.grey[500],
                                      fontSize: 12)),
                              if (roles.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Row(children: roles
                                    .map(_roleBadge).toList()),
                              ],
                            ]),
                      ),
                      PopupMenuButton<String>(
                        icon: Icon(Icons.more_vert,
                            color: Colors.grey[400]),
                        onSelected: (v) {
                          if (v == 'edit')   _showEditDialog(u);
                          if (v == 'delete') _confirmDelete(u);
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'edit',
                              child: Row(children: [
                                Icon(Icons.edit_outlined, size: 16),
                                SizedBox(width: 8),
                                Text('Sửa'),
                              ])),
                          PopupMenuItem(value: 'delete',
                              child: Row(children: [
                                Icon(Icons.delete_outline,
                                    size: 16, color: Colors.red),
                                SizedBox(width: 8),
                                Text('Xóa',
                                    style: TextStyle(color: Colors.red)),
                              ])),
                        ],
                      ),
                    ]),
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

InputDecoration _inputDeco(String hint) => InputDecoration(
  hintText: hint,
  hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
  filled: true,
  fillColor: const Color(0xFFF2F2F7),
  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
);

Widget _Field(String label, TextEditingController ctrl,
    {String? hint, bool obscure = false}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      TextField(
        controller: ctrl,
        obscureText: obscure,
        decoration: _inputDeco(hint ?? ''),
        style: const TextStyle(fontSize: 14),
      ),
    ]),
  );
}