import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  final int userId;
  const ChatListScreen({super.key, required this.userId});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  List<dynamic> _users = [];
  bool _isLoading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final data = await ApiService.getChatUsers(widget.userId);
      setState(() { _users = data; _isLoading = false; });
    } catch (_) { setState(() => _isLoading = false); }
  }

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFE8732A);
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        title: const Text('Tin nhắn',
            style: TextStyle(color: Color(0xFF1C1C1E),
                fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white, elevation: 0,
        iconTheme: const IconThemeData(color: orange),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: orange))
          : ListView.builder(
        itemCount: _users.length,
        itemBuilder: (_, i) {
          final u = _users[i];
          final unread = u['unreadCount'] as int? ?? 0;
          final roleLabel = u['role'] == 'Teacher' ? '👨‍🏫 GV'
              : u['role'] == 'Admin' ? '🛠 Admin' : '🎓 HS';

          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 8),
            leading: Stack(children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: orange.withOpacity(0.15),
                child: Text(u['name'][0],
                    style: const TextStyle(
                        color: orange, fontWeight: FontWeight.bold,
                        fontSize: 18)),
              ),
              if (unread > 0)
                Positioned(right: 0, top: 0,
                  child: Container(
                    width: 18, height: 18,
                    decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle),
                    child: Center(
                      child: Text('$unread',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 10,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
            ]),
            title: Text(u['name'],
                style: TextStyle(
                    fontWeight: unread > 0
                        ? FontWeight.bold : FontWeight.normal)),
            subtitle: Text('$roleLabel  •  ${u['studentId']}',
                style: TextStyle(color: Colors.grey[500], fontSize: 12)),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => ChatScreen(
                  currentUserId:   widget.userId,
                  partnerUserId:   u['id'],
                  partnerName:     u['name'],
                ))),
          );
        },
      ),
    );
  }
}