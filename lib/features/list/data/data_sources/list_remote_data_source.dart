import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/network/api_client.dart';
import '../models/item_model.dart';
import '../../../../core/constants/api_endpoints.dart';

part 'list_remote_data_source.g.dart';

abstract class ListRemoteDataSource {
  Future<List<ItemModel>> getItems(int page, int limit);
}

class ListRemoteDataSourceImpl implements ListRemoteDataSource {
  final ApiClient apiClient;

  ListRemoteDataSourceImpl(this.apiClient);

  @override
  Future<List<ItemModel>> getItems(int page, int limit) async {
    // We will use the free mock API JSONPlaceholder
    // The path is defined conceptually as /items or /posts in typical use, but here we can just target /posts
    try {
      final response = await apiClient.get(
        '/posts',
        queryParameters: {'_page': page, '_limit': limit},
      );
      return (response.data as List)
          .map((e) => ItemModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      rethrow;
    }
  }
}

@riverpod
ListRemoteDataSource listRemoteDataSource(ListRemoteDataSourceRef ref) {
  return ListRemoteDataSourceImpl(ref.watch(apiClientProvider));
}
