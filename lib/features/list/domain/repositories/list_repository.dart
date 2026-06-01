import 'package:dartz/dartz.dart';
import '../../../../core/network/failure.dart';
import '../entities/item_entity.dart';

abstract class ListRepository {
  Future<Either<Failure, List<ItemEntity>>> getItems({
    required int page,
    required int limit,
  });
}
