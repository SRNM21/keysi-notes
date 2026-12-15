import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/style/app_style.dart';
import 'package:keysi_notes/features/shared/views/components/notes_searchbar.dart';

class CollapsibleSearchListLayout extends StatefulWidget {
  final ValueChanged<String> onSearchChanged;
  final Widget Function(BuildContext context, ScrollController scrollController)
  listBuilder;
  final Widget? belowSearchBar;
  final Object? scrollResetTrigger;
  final double spacing;

  const CollapsibleSearchListLayout({
    super.key,
    required this.onSearchChanged,
    required this.listBuilder,
    this.belowSearchBar,
    this.scrollResetTrigger,
    this.spacing = 0,
  });

  @override
  State<CollapsibleSearchListLayout> createState() =>
      _CollapsibleSearchListLayoutState();
}

class _CollapsibleSearchListLayoutState
    extends State<CollapsibleSearchListLayout>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _isSearchBarVisible = ValueNotifier<bool>(true);
  late final AnimationController _searchBarAnimationController;
  late final CurvedAnimation _searchBarAnimation;

  @override
  void initState() {
    super.initState();

    _searchBarAnimationController = AnimationController(
      vsync: this,
      duration: AppDimensions.animationDuration,
      value: 1,
    );

    _searchBarAnimation = CurvedAnimation(
      parent: _searchBarAnimationController,
      curve: AppDimensions.defaultAnimationCurve,
    );
  }

  @override
  void didUpdateWidget(covariant CollapsibleSearchListLayout oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.scrollResetTrigger != widget.scrollResetTrigger) {
      _scrollToTop();
    }
  }

  @override
  void dispose() {
    _searchBarAnimation.dispose();
    _searchBarAnimationController.dispose();
    _isSearchBarVisible.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _showSearchBar() {
    if (_isSearchBarVisible.value) return;
    _isSearchBarVisible.value = true;
    _searchBarAnimationController.forward();
  }

  void _hideSearchBar() {
    if (!_isSearchBarVisible.value) return;
    _isSearchBarVisible.value = false;
    _searchBarAnimationController.reverse();
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) {
      return false;
    }

    if (notification is UserScrollNotification) {
      if (notification.metrics.pixels <= 0) {
        _showSearchBar();
      } else if (notification.direction == ScrollDirection.reverse) {
        _hideSearchBar();
      } else if (notification.direction == ScrollDirection.forward) {
        _showSearchBar();
      }
    }

    return false;
  }

  void _handleSearchChanged(String query) {
    widget.onSearchChanged(query);
    _scrollToTop();
  }

  void _scrollToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) {
        return;
      }

      _scrollController.animateTo(
        0,
        duration: AppDimensions.scrollAnimationDuration,
        curve: AppDimensions.scrollAnimationCurve,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: _onScrollNotification,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: widget.spacing,
        children: <Widget>[
          ValueListenableBuilder<bool>(
            valueListenable: _isSearchBarVisible,
            builder: (BuildContext context, bool visible, Widget? child) {
              return ExcludeSemantics(
                excluding: !visible,
                child: IgnorePointer(ignoring: !visible, child: child),
              );
            },
            child: SizeTransition(
              sizeFactor: _searchBarAnimation,
              axisAlignment: -1,
              child: FadeTransition(
                opacity: _searchBarAnimation,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppStyle.s5,
                    0,
                    AppStyle.s5,
                    AppStyle.s3,
                  ),
                  child: NotesSearchbar(onChanged: _handleSearchChanged),
                ),
              ),
            ),
          ),
          ?widget.belowSearchBar,
          Expanded(child: widget.listBuilder(context, _scrollController)),
        ],
      ),
    );
  }
}
