import 'package:flutter/material.dart';

class CLBScreen extends StatelessWidget {
  const CLBScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final clubs = [
      {
        'name': 'CLB Lập trình',
        'members': 120,
        'desc': 'Nơi giao lưu, học hỏi về lập trình và công nghệ phần mềm.',
        'icon': Icons.code,
        'color': Colors.blue,
        'joined': true,
      },
      {
        'name': 'CLB Âm nhạc',
        'members': 85,
        'desc': 'Dành cho những bạn đam mê âm nhạc và nghệ thuật biểu diễn.',
        'icon': Icons.music_note,
        'color': Colors.pink,
        'joined': false,
      },
      {
        'name': 'CLB Thể thao',
        'members': 200,
        'desc': 'Hoạt động thể thao đa dạng: bóng đá, bóng rổ, cầu lông.',
        'icon': Icons.sports_soccer,
        'color': Colors.green,
        'joined': true,
      },
      {
        'name': 'CLB Tiếng Anh',
        'members': 150,
        'desc': 'Luyện kỹ năng tiếng Anh thông qua các hoạt động thực tế.',
        'icon': Icons.language,
        'color': Colors.orange,
        'joined': false,
      },
      {
        'name': 'CLB Tình nguyện',
        'members': 300,
        'desc': 'Hoạt động tình nguyện vì cộng đồng và xã hội.',
        'icon': Icons.volunteer_activism,
        'color': Colors.red,
        'joined': false,
      },
      {
        'name': 'CLB Nghiên cứu khoa học',
        'members': 60,
        'desc': 'Nghiên cứu và công bố các đề tài khoa học của học sinh.',
        'icon': Icons.science,
        'color': Colors.teal,
        'joined': false,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Câu Lạc Bộ'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: clubs.length,
        itemBuilder: (context, index) {
          final club = clubs[index];
          final color = club['color'] as Color;
          final joined = club['joined'] as bool;
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(club['icon'] as IconData, color: color, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                club['name'] as String,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                            ),
                            if (joined)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'Đã tham gia',
                                  style: TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(children: [
                          Icon(Icons.people_outline, size: 14, color: Colors.grey[500]),
                          const SizedBox(width: 4),
                          Text('${club['members']} thành viên', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                        ]),
                        const SizedBox(height: 6),
                        Text(club['desc'] as String, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: joined
                              ? OutlinedButton(
                            onPressed: () {},
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.grey,
                              side: const BorderSide(color: Colors.grey),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                            ),
                            child: const Text('Xem chi tiết'),
                          )
                              : ElevatedButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Đã gửi yêu cầu tham gia ${club['name']}')),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: color,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                            ),
                            child: const Text('Tham gia'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}