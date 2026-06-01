import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/repositories/list_repository_impl.dart';
import '../../domain/usecases/get_items_usecase.dart';
import 'list_state.dart';

part 'list_notifier.g.dart';

@riverpod
class ListNotifier extends _$ListNotifier {
  final int _limit = 10;
  int _currentPage = 1;

  @override
  ListState build() {
    _fetchInitial();
    return const ListState();
  }

  Future<void> _fetchInitial() async {
    _currentPage = 1;
    final repository = ref.read(listRepositoryProvider);
    final useCase = GetItemsUseCase(repository);

    final result = await useCase(page: _currentPage, limit: _limit);

    result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, errorMessage: failure.message);
      },
      (data) {
        state = state.copyWith(
          isLoading: false,
          items: data,
          hasReachedMax: data.length < _limit,
          errorMessage: null,
        );
      },
    );
  }

  Future<void> refresh() async {
    state = const ListState(isLoading: true);
    await _fetchInitial();
  }

  Future<void> fetchMore() async {
    if (state.isFetchingMore || state.hasReachedMax) return;

    state = state.copyWith(isFetchingMore: true);
    _currentPage++;

    final repository = ref.read(listRepositoryProvider);
    final useCase = GetItemsUseCase(repository);

    final result = await useCase(page: _currentPage, limit: _limit);

    result.fold(
      (failure) {
        state = state.copyWith(
          isFetchingMore: false,
          errorMessage: failure.message,
        );
      },
      (data) {
        state = state.copyWith(
          isFetchingMore: false,
          items: [...state.items, ...data],
          hasReachedMax: data.length < _limit,
          errorMessage: null,
        );
      },
    );
  }
}
