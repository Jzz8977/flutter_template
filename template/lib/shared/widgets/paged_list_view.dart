import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import 'empty_state.dart';
import 'error_retry_widget.dart';
import 'skeleton.dart';

typedef PagedLoader<T> = Future<List<T>> Function(int page, int pageSize);

class PagedListView<T> extends StatefulWidget {
  const PagedListView({
    super.key,
    required this.loader,
    required this.itemBuilder,
    this.pageSize = 20,
    this.separatorBuilder,
    this.emptyBuilder,
    this.padding,
    this.scrollController,
  });

  final PagedLoader<T> loader;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final int pageSize;
  final IndexedWidgetBuilder? separatorBuilder;
  final WidgetBuilder? emptyBuilder;
  final EdgeInsetsGeometry? padding;
  final ScrollController? scrollController;

  @override
  State<PagedListView<T>> createState() => _PagedListViewState<T>();
}

class _PagedListViewState<T> extends State<PagedListView<T>> {
  final List<T> _items = [];
  int _page = 0;
  bool _loading = false;
  bool _end = false;
  Object? _error;
  late ScrollController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.scrollController ?? ScrollController();
    _controller.addListener(_maybeLoadMore);
    _loadInitial();
  }

  @override
  void dispose() {
    _controller.removeListener(_maybeLoadMore);
    if (widget.scrollController == null) _controller.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    _page = 0;
    _end = false;
    _error = null;
    _items.clear();
    await _loadPage(0);
  }

  Future<void> _loadPage(int page) async {
    if (_loading || _end) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await widget.loader(page, widget.pageSize);
      setState(() {
        _items.addAll(list);
        _page = page + 1;
        if (list.length < widget.pageSize) _end = true;
      });
    } catch (e) {
      setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _maybeLoadMore() {
    if (_controller.position.pixels >=
        _controller.position.maxScrollExtent - 120) {
      _loadPage(_page);
    }
  }

  Future<void> _refresh() async {
    await _loadInitial();
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) {
      if (_loading) return const ListSkeleton();
      if (_error != null) {
        return ErrorRetryWidget(
          message: _error.toString(),
          onRetry: _loadInitial,
        );
      }
      return widget.emptyBuilder?.call(context) ??
          const EmptyState(message: 'No data');
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.separated(
        controller: _controller,
        padding: widget.padding,
        itemCount: _items.length + 1,
        separatorBuilder: widget.separatorBuilder ??
            (_, _) => const SizedBox.shrink(),
        itemBuilder: (context, index) {
          if (index < _items.length) {
            return widget.itemBuilder(context, _items[index], index);
          }
          // 末尾的指示器
          if (_end) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  '— end —',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            );
          }
          if (_error != null) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: TextButton(
                onPressed: () => _loadPage(_page),
                child: Text(AppLocalizations.of(context).btnRetry),
              ),
            );
          }
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        },
      ),
    );
  }
}
