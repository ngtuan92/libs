import 'dart:convert';
import 'package:http/http.dart' as http;

class UserSession {
  final int    id;
  final String studentId;
  final String name;
  final String email;
  final String phone;
  final String gender;
  final String dob;
  final List<String> roles;
  final String primaryRole;

  UserSession({
    required this.id,
    required this.studentId,
    required this.name,
    required this.email,
    required this.phone,
    required this.gender,
    required this.dob,
    required this.roles,
    required this.primaryRole,
  });

  bool get isStudent => roles.contains('Student');
  bool get isTeacher => roles.contains('Teacher');
  bool get isAdmin   => roles.contains('Admin');

  factory UserSession.fromJson(Map<String, dynamic> json) => UserSession(
    id:          json['id']          ?? 0,
    studentId:   json['studentId']   ?? '',
    name:        json['name']        ?? '',
    email:       json['email']       ?? '',
    phone:       json['phone']       ?? '',
    gender:      json['gender']      ?? '',
    dob:         json['dob']         ?? '',
    roles:       List<String>.from(json['roles'] ?? ['Student']),
    primaryRole: json['primaryRole'] ?? 'Student',
  );
}

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:5000/api';
  static const String hubUrl = 'http://10.0.2.2:5000/chatHub';

  static UserSession? currentUser;

  // ── Auth ───────────────────────────────────────────
  static Future<Map<String, dynamic>> login(
      String phone, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': phone, 'password': password}),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        currentUser = UserSession.fromJson(data);
        return {'success': true, 'data': data};
      }
      return {'success': false, 'message': data['message'] ?? 'Đăng nhập thất bại'};
    } catch (e) {
      return {'success': false, 'message': 'Lỗi kết nối: $e'};
    }
  }

  static void logout() => currentUser = null;

  static Future<Map<String, dynamic>> sendOtp(String email) async {
    try {
      final response = await http
          .post(Uri.parse('$baseUrl/auth/send-otp'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': email}))
          .timeout(const Duration(seconds: 10));
      final data = jsonDecode(response.body);
      return response.statusCode == 200
          ? {'success': true}
          : {'success': false, 'message': data['message'] ?? 'Lỗi gửi OTP'};
    } catch (e) {
      return {'success': false, 'message': 'Lỗi kết nối: $e'};
    }
  }

  static Future<Map<String, dynamic>> verifyOtp(
      String email, String otp) async {
    try {
      final response = await http
          .post(Uri.parse('$baseUrl/auth/verify-otp'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': email, 'otp': otp}))
          .timeout(const Duration(seconds: 10));
      final data = jsonDecode(response.body);
      return response.statusCode == 200
          ? {'success': true}
          : {'success': false, 'message': data['message'] ?? 'OTP không hợp lệ'};
    } catch (e) {
      return {'success': false, 'message': 'Lỗi kết nối: $e'};
    }
  }

  static Future<Map<String, dynamic>> resetPassword(
      String email, String newPassword) async {
    try {
      final response = await http
          .post(Uri.parse('$baseUrl/auth/reset-password'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': email, 'newPassword': newPassword}))
          .timeout(const Duration(seconds: 10));
      final data = jsonDecode(response.body);
      return response.statusCode == 200
          ? {'success': true}
          : {'success': false, 'message': data['message'] ?? 'Lỗi đổi mật khẩu'};
    } catch (e) {
      return {'success': false, 'message': 'Lỗi kết nối: $e'};
    }
  }

  // ── Student ────────────────────────────────────────
  static Future<List<dynamic>> getGrades(String studentId) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/grade/$studentId'))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) return jsonDecode(response.body);
      throw Exception('Status: ${response.statusCode}');
    } catch (e) { throw Exception('Lỗi kết nối: $e'); }
  }

  static Future<List<dynamic>> getSchedule(String studentId) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/schedule/$studentId'))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) return jsonDecode(response.body);
      throw Exception('Status: ${response.statusCode}');
    } catch (e) { throw Exception('Lỗi kết nối: $e'); }
  }

  // ── Teacher ────────────────────────────────────────
  static Future<List<dynamic>> getTeacherClasses(int teacherId) async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/teacher/$teacherId/classes'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) return jsonDecode(res.body);
      throw Exception('Status: ${res.statusCode}');
    } catch (e) { throw Exception('Lỗi kết nối: $e'); }
  }

  static Future<List<dynamic>> getClassStudents(int classId) async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/teacher/classes/$classId/students'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) return jsonDecode(res.body);
      throw Exception('Status: ${res.statusCode}');
    } catch (e) { throw Exception('Lỗi kết nối: $e'); }
  }

  static Future<List<dynamic>> getTeacherSchedule(int teacherId) async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/teacher/$teacherId/schedule'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) return jsonDecode(res.body);
      throw Exception('Status: ${res.statusCode}');
    } catch (e) { throw Exception('Lỗi kết nối: $e'); }
  }

  static Future<Map<String, dynamic>> sendNotification(
      int teacherId, String title, String content, {int? classId}) async {
    try {
      final res = await http
          .post(Uri.parse('$baseUrl/teacher/notifications'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'teacherId': teacherId,
            'title':     title,
            'content':   content,
            'classId':   classId,
          }))
          .timeout(const Duration(seconds: 10));
      final data = jsonDecode(res.body);
      return res.statusCode == 200
          ? {'success': true}
          : {'success': false, 'message': data['message']};
    } catch (e) { return {'success': false, 'message': 'Lỗi kết nối: $e'}; }
  }

  static Future<List<dynamic>> getTeacherNotifications(int teacherId) async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/teacher/$teacherId/notifications'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) return jsonDecode(res.body);
      throw Exception('Status: ${res.statusCode}');
    } catch (e) { throw Exception('Lỗi kết nối: $e'); }
  }

  static Future<Map<String, dynamic>> importGradesExcel(
      String filePath, String semester) async {
    try {
      var request = http.MultipartRequest('POST',
          Uri.parse('$baseUrl/teacher/import-grades?semester=$semester'));
      request.files
          .add(await http.MultipartFile.fromPath('file', filePath));
      final streamed = await request.send()
          .timeout(const Duration(seconds: 30));
      final res  = await http.Response.fromStream(streamed);
      final data = jsonDecode(res.body);
      return res.statusCode == 200
          ? {'success': true, 'data': data}
          : {'success': false, 'message': data['message']};
    } catch (e) { return {'success': false, 'message': 'Lỗi: $e'}; }
  }

  static Future<Map<String, dynamic>> importStudentsExcel(
      String filePath, int classId) async {
    try {
      var request = http.MultipartRequest('POST',
          Uri.parse('$baseUrl/teacher/import-students?classId=$classId'));
      request.files
          .add(await http.MultipartFile.fromPath('file', filePath));
      final streamed = await request.send()
          .timeout(const Duration(seconds: 30));
      final res  = await http.Response.fromStream(streamed);
      final data = jsonDecode(res.body);
      return res.statusCode == 200
          ? {'success': true, 'data': data}
          : {'success': false, 'message': data['message']};
    } catch (e) { return {'success': false, 'message': 'Lỗi: $e'}; }
  }

  static Future<List<dynamic>> getMessages(
      int userId, int partnerId) async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/teacher/messages/$userId/$partnerId'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) return jsonDecode(res.body);
      throw Exception('Status: ${res.statusCode}');
    } catch (e) { throw Exception('Lỗi kết nối: $e'); }
  }

  static Future<List<dynamic>> getChatUsers(int userId) async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/teacher/chat-users/$userId'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) return jsonDecode(res.body);
      throw Exception('Status: ${res.statusCode}');
    } catch (e) { throw Exception('Lỗi kết nối: $e'); }
  }

  static Future<List<dynamic>> getStudentNotifications(int studentId) async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/Teacher/$studentId/studentnofi'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) return jsonDecode(res.body);
      throw Exception('Status: ${res.statusCode}');
    } catch (e) { throw Exception('Lỗi kết nối: $e'); }
  }
  // ── Admin ──────────────────────────────────────────
  static Future<Map<String, dynamic>> getAdminStats() async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/admin/stats'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) return jsonDecode(res.body);
      throw Exception('Status: ${res.statusCode}');
    } catch (e) { throw Exception('Lỗi kết nối: $e'); }
  }

  static Future<List<dynamic>> getAdminUsers() async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/admin/users'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) return jsonDecode(res.body);
      throw Exception('Status: ${res.statusCode}');
    } catch (e) { throw Exception('Lỗi kết nối: $e'); }
  }

  static Future<List<dynamic>> getAdminRoles() async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/admin/roles'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) return jsonDecode(res.body);
      throw Exception('Status: ${res.statusCode}');
    } catch (e) { throw Exception('Lỗi kết nối: $e'); }
  }

  static Future<Map<String, dynamic>> createAdminUser(
      Map<String, dynamic> body) async {
    try {
      final res = await http
          .post(Uri.parse('$baseUrl/admin/users'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body))
          .timeout(const Duration(seconds: 10));
      final data = jsonDecode(res.body);
      return res.statusCode == 200
          ? {'success': true, 'data': data}
          : {'success': false, 'message': data['message']};
    } catch (e) { return {'success': false, 'message': 'Lỗi kết nối: $e'}; }
  }

  static Future<Map<String, dynamic>> updateAdminUser(
      int id, Map<String, dynamic> body) async {
    try {
      final res = await http
          .put(Uri.parse('$baseUrl/admin/users/$id'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body))
          .timeout(const Duration(seconds: 10));
      final data = jsonDecode(res.body);
      return res.statusCode == 200
          ? {'success': true}
          : {'success': false, 'message': data['message']};
    } catch (e) { return {'success': false, 'message': 'Lỗi kết nối: $e'}; }
  }

  static Future<Map<String, dynamic>> deleteAdminUser(int id) async {
    try {
      final res = await http
          .delete(Uri.parse('$baseUrl/admin/users/$id'))
          .timeout(const Duration(seconds: 10));
      return res.statusCode == 200
          ? {'success': true}
          : {'success': false, 'message': 'Xóa thất bại'};
    } catch (e) { return {'success': false, 'message': 'Lỗi kết nối: $e'}; }
  }

  static Future<Map<String, dynamic>> assignAdminRoles(
      int userId, List<int> roleIds) async {
    try {
      final res = await http
          .post(Uri.parse('$baseUrl/admin/users/$userId/roles'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'roleIds': roleIds}))
          .timeout(const Duration(seconds: 10));
      final data = jsonDecode(res.body);
      return res.statusCode == 200
          ? {'success': true}
          : {'success': false, 'message': data['message']};
    } catch (e) { return {'success': false, 'message': 'Lỗi kết nối: $e'}; }
  }

  // ── Applications (Đơn từ) ──────────────────────────
  static Future<List<dynamic>> getTeachersForApplication(int studentId) async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/application/teachers/$studentId'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) return jsonDecode(res.body);
      throw Exception('Status: ${res.statusCode}');
    } catch (e) { throw Exception('Lỗi kết nối: $e'); }
  }

  static Future<List<dynamic>> getStudentApplications(int studentId) async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/application/student/$studentId'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) return jsonDecode(res.body);
      throw Exception('Status: ${res.statusCode}');
    } catch (e) { throw Exception('Lỗi kết nối: $e'); }
  }

  static Future<List<dynamic>> getTeacherApplications(int teacherId, {String? status}) async {
    try {
      String url = '$baseUrl/application/teacher/$teacherId';
      if (status != null && status.isNotEmpty) {
        url += '?status=$status';
      }
      final res = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) return jsonDecode(res.body);
      throw Exception('Status: ${res.statusCode}');
    } catch (e) { throw Exception('Lỗi kết nối: $e'); }
  }

  static Future<Map<String, dynamic>> createApplication(
      int studentId, int teacherId, String title, String type, String content) async {
    try {
      final res = await http
          .post(Uri.parse('$baseUrl/application'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'studentId': studentId,
            'teacherId': teacherId,
            'title': title,
            'type': type,
            'content': content
          }))
          .timeout(const Duration(seconds: 10));
      final data = jsonDecode(res.body);
      return (res.statusCode == 200 || res.statusCode == 201)
          ? {'success': true, 'data': data}
          : {'success': false, 'message': data['message'] ?? 'Lỗi khi tạo đơn'};
    } catch (e) { return {'success': false, 'message': 'Lỗi kết nối: $e'}; }
  }

  static Future<Map<String, dynamic>> updateApplicationStatus(int applicationId, String status) async {
    try {
      final res = await http
          .put(Uri.parse('$baseUrl/application/$applicationId/status'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'status': status}))
          .timeout(const Duration(seconds: 10));
      final data = jsonDecode(res.body);
      return res.statusCode == 200
          ? {'success': true, 'message': data['message']}
          : {'success': false, 'message': data['message'] ?? 'Lỗi cập nhật trạng thái'};
    } catch (e) { return {'success': false, 'message': 'Lỗi kết nối: $e'}; }
  }
}