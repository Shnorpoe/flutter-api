import 'package:dio/dio.dart';
import 'package:flapi/models/student.dart';

class AuthRepository {
  Future<Map<String, dynamic>> createUser({
    required String nama,
    required String username,
    required String password,
  }) async {
    final Dio dio = Dio();

    final Map<String, dynamic> body = {
      // server expects "nama"
      'nama': nama,
      'username': username,
      'password': password,
    };

    try {
      final response = await dio.post(
        'https://news-rpl-api.vercel.app/api/users',
        data: body,
      );

      // debug: lihat struktur full response di console
      // ignore: avoid_print
      print('CreateUser response: ${response.statusCode} -> ${response.data}');

      final dataResponse = response.data;
      // beberapa API mengembalikan objek user di root, beberapa di field `data`
      final dataUsers =
          (dataResponse is Map && dataResponse.containsKey('data'))
              ? dataResponse['data']
              : dataResponse;

      if (dataUsers == null || dataUsers is! Map) {
        throw Exception(
            'Unexpected response format, expected user object but got: $dataResponse');
      }

      final mapped = {
        'id': (dataUsers['id'] ?? '').toString(),
        'nama': dataUsers['nama'] ?? dataUsers['name'] ?? '',
        'username': dataUsers['username'] ?? '',
        'password': dataUsers['password'] ?? '',
        'profileImageUrl':
            dataUsers['profileImageUrl'] ?? dataUsers['profile_image_url'],
      };

      return {
        'dataUser': Student.fromJson(mapped),
      };
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final respBody = e.response?.data;
      // ignore: avoid_print
      print('Dio error: $status -> $respBody');
      throw Exception('Request failed: $status — $respBody');
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
