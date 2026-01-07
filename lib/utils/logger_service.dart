import 'package:logger/logger.dart';

// Khởi tạo logger với cấu hình PrettyPrinter (in đẹp, có màu)
final logger = Logger(
  printer: PrettyPrinter(
    methodCount: 0, // Số lượng ngăn xếp phương thức hiển thị (0 để gọn)
    errorMethodCount: 5, // Số lượng ngăn xếp khi có lỗi
    lineLength: 50, // Độ dài dòng
    colors: true, // In màu
    printEmojis: true, // In emoji
    dateTimeFormat: DateTimeFormat.none, // In thời gian
  ),
);