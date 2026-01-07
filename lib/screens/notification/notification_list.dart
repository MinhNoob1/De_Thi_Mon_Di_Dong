import 'package:flutter/material.dart';

class NotificationList extends StatelessWidget {
  final bool isDrawer;
  const NotificationList({super.key, this.isDrawer = false});

  // Dữ liệu giả lập
  static final List<Map<String, dynamic>> _notifications = [
    {
      'title': 'Đơn hàng #1023 giao thành công',
      'subtitle': 'Cảm ơn bạn đã mua sắm. Hãy đánh giá sản phẩm nhé!',
      'time': '10:30 AM',
      'isRead': true,
      'icon': Icons.check_circle,
      'color': Colors.green,
    },
    {
      'title': 'Freeship duy nhất hôm nay',
      'subtitle': 'Nhập mã FREE50K để được giảm phí vận chuyển.',
      'time': '09:00 AM',
      'isRead': false,
      'icon': Icons.local_shipping,
      'color': Colors.blue,
    },
    {
      'title': 'Cảnh báo bảo mật',
      'subtitle': 'Phát hiện đăng nhập lạ từ thiết bị mới.',
      'time': 'Hôm qua',
      'isRead': false,
      'icon': Icons.security,
      'color': Colors.red,
    },
     {
      'title': 'Giảm giá 50% đồ điện tử',
      'subtitle': 'Săn sale ngay kẻo lỡ!',
      'time': 'Hôm qua',
      'isRead': true,
      'icon': Icons.flash_on,
      'color': Colors.orange,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: _notifications.length,
      itemBuilder: (ctx, i) {
        final noti = _notifications[i];
        return Container(
          decoration: BoxDecoration(
            color: noti['isRead'] ? Colors.white : Colors.blue[50], // Tin chưa đọc có nền xanh nhạt
            border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: noti['color'].withOpacity(0.1),
              child: Icon(noti['icon'], color: noti['color']),
            ),
            title: Text(
              noti['title'],
              style: TextStyle(
                fontWeight: noti['isRead'] ? FontWeight.normal : FontWeight.bold,
                fontSize: 14,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  noti['subtitle'],
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  noti['time'],
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
            onTap: () {
              // Xử lý khi bấm vào thông báo (ví dụ: đánh dấu đã đọc)
            },
          ),
        );
      },
    );
  }
}