import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/network/failure.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/item_entity.dart';
import '../../domain/repositories/list_repository.dart';
import '../data_sources/list_remote_data_source.dart';
import '../models/item_model.dart';

part 'list_repository_impl.g.dart';

class ListRepositoryImpl implements ListRepository {
  final ListRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  ListRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<ItemEntity>>> getItems({
    required int page,
    required int limit,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final models = await remoteDataSource.getItems(page, limit);
        return Right(models.map((e) => e.toEntity()).toList());
      } on DioException catch (e) {
        return Left(
          ServerFailure(
            e.message ?? 'Server ERROR',
            statusCode: e.response?.statusCode,
          ),
        );
      } catch (e) {
        return const Left(UnknownFailure('Unknown server error occurred'));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }
}

@riverpod
ListRepository listRepository(ListRepositoryRef ref) {
  final remoteDataSource = ref.watch(listRemoteDataSourceProvider);
  final networkInfo = ref.watch(networkInfoProvider);
  return ListRepositoryImpl(
    remoteDataSource: remoteDataSource,
    networkInfo: networkInfo,
  );
}
