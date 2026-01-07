import 'package:dio/dio.dart';
import '../models/event_model.dart';

class ApiService {
  // SỬA Ở ĐÂY: 10.0.2.2 là bắt buộc cho Android Emulator
  final Dio _dio = Dio(BaseOptions(
    baseUrl: "http://10.0.2.2:1337/api",
    connectTimeout: const Duration(seconds: 5), // Thêm cái này để biết nếu server chết
    receiveTimeout: const Duration(seconds: 3),
  ));

  Future<List<EventModel>> fetchEvents(int page, int pageSize) async {
    try {
      final response = await _dio.get('/events', queryParameters: {
        'pagination[page]': page,
        'pagination[pageSize]': pageSize,
      });

      // Kiểm tra xem response có dữ liệu không
      if (response.data != null && response.data['data'] != null) {
        final List data = response.data['data'];
        return data.map((e) => EventModel.fromJson(e)).toList();
      }
      return [];
    } on DioException catch (e) {
      // Log lỗi chi tiết ra console để dễ debug
      print("LỖI DIO: ${e.message}");
      print("DATA LỖI: ${e.response?.data}");
      throw Exception("Không thể kết nối Strapi: ${e.message}");
    }
  }

  // Hàm này để giúp file Screen lấy Map dữ liệu (nếu bạn muốn xử lý meta)
  Future<Map<String, dynamic>> getRawResponse(int page, int pageSize) async {
    final response = await _dio.get('/events', queryParameters: {
      'pagination[page]': page,
      'pagination[pageSize]': pageSize,
    });
    return response.data;
  }

  Future<bool> registerEvent({
    required String name,
    required String email,
    required String phone,
    required int eventId,
  }) async {
    try {
      final response = await _dio.post('/registrations', data: {
        "data": {
          "FullName": name,
          "Email": email,
          "Phone": phone,
          "event": eventId
        }
      });
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("LỖI ĐĂNG KÝ: $e");
      return false;
    }
  }
}