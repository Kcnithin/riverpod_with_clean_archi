import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/item_entity.dart';

part 'item_model.freezed.dart';
part 'item_model.g.dart';

@freezed
class ItemModel with _$ItemModel {
  const factory ItemModel({
    required int id,
    required String title,
    required String body,
  }) = _ItemModel;

  factory ItemModel.fromJson(Map<String, dynamic> json) =>
      _$ItemModelFromJson(json);
}

extension ItemModelX on ItemModel {
  ItemEntity toEntity() {
    return ItemEntity(id: id, title: title, body: body);
  }
}
