import 'package:flutter/material.dart';
import 'package:signalr_netcore/signalr_client.dart';
import '../services/api_service.dart';

class ChatScreen extends StatefulWidget {
  final int    currentUserId;
  final int    partnerUserId;
  final String partnerName;

  const ChatScreen({
    super.key,
    required this.currentUserId,
    required this.partnerUserId,
    required this.partnerName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _msgCtrl    = TextEditingController();
  final _scrollCtrl = ScrollController();
  List<Map<String, dynamic>> _messages = [];
  late HubConnection _hub;
  bool _isConnected = false;

  @override
  void initState() {
    super.initState();
    _loadHistory();
    _connectSignalR();
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    _hub.stop();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    try {
      final data = await ApiService.getMessages(
          widget.currentUserId, widget.partnerUserId);
      setState(() => _messages = List<Map<String, dynamic>>.from(data));
      _scrollToBottom();
    } catch (_) {}
  }

  Future<void> _connectSignalR() async {
    _hub = HubConnectionBuilder()
        .withUrl(
      '${ApiService.hubUrl}?userId=${widget.currentUserId}',
      options: HttpConnectionOptions(
          skipNegotiation: false,
          transport: HttpTransportType.WebSockets),
    )
        .withAutomaticReconnect()
        .build();

    // Nhận tin nhắn mới
    _hub.on('ReceiveMessage', (args) {
      if (args == null) return;
      final msg = Map<String, dynamic>.from(args[0] as Map);
      setState(() => _messages.add(msg));
      _scrollToBottom();
    });

    await _hub.start();
    setState(() => _isConnected = true);
  }

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || !_isConnected) return;

    _msgCtrl.clear();
    await _hub.invoke('SendMessage', args: [
      widget.currentUserId,
      widget.partnerUserId,
      text
    ]);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients)
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
    });
  }

  bool _isMe(Map msg) => msg['senderId'] == widget.currentUserId;

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFE8732A);
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        iconTheme: const IconThemeData(color: orange),
        title: Row(children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: orange.withOpacity(0.15),
            child: Text(widget.partnerName[0],
                style: const TextStyle(
                    color: orange, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.partnerName,
                style: const TextStyle(
                    color: Color(0xFF1C1C1E),
                    fontWeight: FontWeight.bold, fontSize: 15)),
            Text(_isConnected ? '🟢 Online' : '🔴 Đang kết nối...',
                style: TextStyle(color: Colors.grey[500], fontSize: 11)),
          ]),
        ]),
      ),
      body: Column(children: [
        // Messages
        Expanded(
          child: ListView.builder(
            controller: _scrollCtrl,
            padding: const EdgeInsets.all(16),
            itemCount: _messages.length,
            itemBuilder: (_, i) {
              final msg  = _messages[i];
              final isMe = _isMe(msg);
              return Align(
                alignment: isMe
                    ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.72),
                  decoration: BoxDecoration(
                    color: isMe ? orange : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: Radius.circular(isMe ? 18 : 4),
                      bottomRight: Radius.circular(isMe ? 4 : 18),
                    ),
                    boxShadow: [BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 6)],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(msg['content'],
                          style: TextStyle(
                              color: isMe ? Colors.white
                                  : const Color(0xFF1C1C1E),
                              fontSize: 14)),
                      const SizedBox(height: 4),
                      Text(
                        msg['sentAt'].toString().substring(11, 16),
                        style: TextStyle(
                            color: isMe ? Colors.white70 : Colors.grey[400],
                            fontSize: 10),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        // Input box
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _msgCtrl,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(
                  hintText: 'Nhập tin nhắn...',
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  filled: true, fillColor: const Color(0xFFF2F2F7),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _send,
              child: Container(
                width: 46, height: 46,
                decoration: BoxDecoration(
                    color: orange, shape: BoxShape.circle),
                child: const Icon(Icons.send_rounded,
                    color: Colors.white, size: 20),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}