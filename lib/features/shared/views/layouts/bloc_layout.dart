import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BlocLayout<B extends StateStreamableSource<S>, S>
    extends StatelessWidget {
  final B Function(BuildContext context) create;
  final Widget Function(BuildContext context, S state) builder;
  final void Function(BuildContext context, S state)? listener;
  final BlocBuilderCondition<S>? buildWhen;
  final BlocListenerCondition<S>? listenWhen;
  final bool reuseExisting;

  const BlocLayout({
    super.key,
    required this.create,
    required this.builder,
    this.listener,
    this.buildWhen,
    this.listenWhen,
    this.reuseExisting = false,
  });

  Widget _buildChild() {
    if (listener == null) {
      return BlocBuilder<B, S>(buildWhen: buildWhen, builder: builder);
    }

    return BlocConsumer<B, S>(
      listenWhen: listenWhen,
      listener: listener!,
      buildWhen: buildWhen,
      builder: builder,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Widget content = _buildChild();

    if (reuseExisting) {
      try {
        context.read<B>();
        return content;
      } catch (_) {}
    }

    return BlocProvider<B>(create: create, child: content);
  }
}
