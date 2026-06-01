import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../models/user_model.dart';

part 'auth_remote_data_source.g.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login(String email, String password);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;

  AuthRemoteDataSourceImpl(this.apiClient);

  @override
  Future<UserModel> login(String email, String password) async {
    // In a real application, you would hit the API
    // final response = await apiClient.post(ApiEndpoints.login, data: {'email': email, 'password': password});
    // final baseResponse = BaseResponse<UserModel>.fromJson(response.data, (json) => UserModel.fromJson(json as Map<String, dynamic>));
    // if(baseResponse.success && baseResponse.data != null) { return baseResponse.data!; }
    // throw DioException(requestOptions: RequestOptions(path: ApiEndpoints.login));

    // Mock response simulating network delay
    await Future.delayed(const Duration(seconds: 1));
    if (email == 'test@test.com' && password == 'password') {
      return const UserModel(
        id: '1',
        name: 'John Doe',
        email: 'test@test.com',
        token: 'mockToken123',
      );
    } else {
      throw DioException(
        requestOptions: RequestOptions(path: ApiEndpoints.login),
        response: Response(
          requestOptions: RequestOptions(path: ApiEndpoints.login),
          statusCode: 401,
          data: {'message': 'Invalid email or password'},
        ),
      );
    }
  }
}

@riverpod
AuthRemoteDataSource authRemoteDataSource(Ref ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AuthRemoteDataSourceImpl(apiClient);
}
