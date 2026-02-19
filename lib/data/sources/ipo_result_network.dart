import 'package:dio/dio.dart';

class IpoResultNetwork {
  final Dio dio;

  IpoResultNetwork(this.dio);

  Future<Map<String, dynamic>> fetchIpoResult({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await dio.get(
      endpoint,
      queryParameters: queryParameters,
    );

    final data = response.data;
    if (data is Map<String, dynamic>) {
      return data;
    }

    return {'data': data};
  }
}
