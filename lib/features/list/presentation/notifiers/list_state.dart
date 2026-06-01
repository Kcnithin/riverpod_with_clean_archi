import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/item_entity.dart';

part 'list_state.freezed.dart';

@freezed
class ListState with _$ListState {
  const factory ListState({
    @Default([]) List<ItemEntity> items,
    @Default(true) bool isLoading,
    @Default(false) bool isFetchingMore,
    @Default(false) bool hasReachedMax,
    String? errorMessage,
  }) = _ListState;
}
