import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/common_widgets/loading_widget.dart';
import '../../../../core/common_widgets/error_widget.dart';
import '../../../../l10n/app_localizations.dart';
import '../notifiers/list_notifier.dart';

class ItemsScreen extends ConsumerStatefulWidget {
  const ItemsScreen({super.key});

  @override
  ConsumerState<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends ConsumerState<ItemsScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(listNotifierProvider.notifier).fetchMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(listNotifierProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.listFeatureTitle)),
      body: Builder(
        builder: (context) {
          if (state.isLoading) {
            return const CommonLoadingWidget();
          }

          if (state.errorMessage != null && state.items.isEmpty) {
            return CommonErrorWidget(
              message: state.errorMessage,
              onRetry: () => ref.read(listNotifierProvider.notifier).refresh(),
            );
          }

          if (state.items.isEmpty) {
            return Center(child: Text(l10n.emptyList));
          }

          return RefreshIndicator(
            onRefresh: () => ref.read(listNotifierProvider.notifier).refresh(),
            child: ListView.builder(
              controller: _scrollController,
              itemCount: state.items.length + (state.isFetchingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index < state.items.length) {
                  final item = state.items[index];
                  return ListTile(
                    title: Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      item.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    leading: CircleAvatar(child: Text(item.id.toString())),
                  );
                } else {
                  return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
              },
            ),
          );
        },
      ),
    );
  }
}
