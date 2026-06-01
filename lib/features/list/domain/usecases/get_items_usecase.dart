import 'package:dartz/dartz.dart';
import '../../../../core/network/failure.dart';
import '../entities/item_entity.dart';
import '../repositories/list_repository.dart';

class GetItemsUseCase {
  final ListRepository repository;

  GetItemsUseCase(this.repository);

  Future<Either<Failure, List<ItemEntity>>> call({
    required int page,
    int limit = 10,
  }) async {
    return await repository.getItems(page: page, limit: limit);
  }
}
