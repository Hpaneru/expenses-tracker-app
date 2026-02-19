import 'package:dio/dio.dart';
import '../models/ipo_result_response_model.dart';

abstract class IpoResultRemoteSource {
  Future<IpoResultResponse> fetchCompanyShares();
}

class IpoResultRemoteSourceImpl implements IpoResultRemoteSource {
  final Dio dio;

  IpoResultRemoteSourceImpl({required this.dio});

  @override
  Future<IpoResultResponse> fetchCompanyShares() async {
    try {
      final response = await dio.get(
        'https://iporesult.cdsc.com.np/result/companyShares/fileUploaded',
      );

      if (response.statusCode == 200) {
        return IpoResultResponse.fromJson(response.data);
      } else {
        throw Exception('Failed to fetch company shares');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}
