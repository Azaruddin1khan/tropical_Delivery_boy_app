import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Wraps a scrollable list or grid and incrementally reveals items as the user
/// scrolls near the bottom.
class PaginatedScrollBuilder<T> extends StatefulWidget {
  final List<T> items;
  final int pageSize;
  final double loadMoreThreshold;
  final Widget Function(
    BuildContext context,
    List<T> visibleItems,
    bool hasMore,
  ) builder;

  const PaginatedScrollBuilder({
    super.key,
    required this.items,
    this.pageSize = 10,
    this.loadMoreThreshold = 200,
    required this.builder,
  });

  @override
  State<PaginatedScrollBuilder<T>> createState() =>
      _PaginatedScrollBuilderState<T>();
}

class _PaginatedScrollBuilderState<T> extends State<PaginatedScrollBuilder<T>> {
  late int _visibleCount;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _visibleCount = math.min(widget.pageSize, widget.items.length);
  }

  @override
  void didUpdateWidget(covariant PaginatedScrollBuilder<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.items.length < _visibleCount) {
      _visibleCount = math.min(widget.pageSize, widget.items.length);
    } else if (_visibleCount == 0 && widget.items.isNotEmpty) {
      _visibleCount = math.min(widget.pageSize, widget.items.length);
    }
  }

  void _loadMore() {
    if (_isLoadingMore || _visibleCount >= widget.items.length) return;
    setState(() {
      _isLoadingMore = true;
      _visibleCount = math.min(
        _visibleCount + widget.pageSize,
        widget.items.length,
      );
      _isLoadingMore = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final safeCount = math.min(_visibleCount, widget.items.length);
    final visibleItems = widget.items.sublist(0, safeCount);
    final hasMore = safeCount < widget.items.length;

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (hasMore &&
            notification.metrics.axis == Axis.vertical &&
            notification.metrics.maxScrollExtent > 0 &&
            notification.metrics.pixels >=
                notification.metrics.maxScrollExtent -
                    widget.loadMoreThreshold) {
          _loadMore();
        }
        return false;
      },
      child: widget.builder(context, visibleItems, hasMore),
    );
  }
}

class ScrollLoadMoreFooter extends StatelessWidget {
  final Color color;
  final String label;

  const ScrollLoadMoreFooter({
    super.key,
    required this.color,
    this.label = 'Scroll for more...',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2, color: color),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}
