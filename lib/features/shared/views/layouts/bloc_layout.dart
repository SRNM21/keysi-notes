import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/extensions/bloc.dart';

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

  @override
  Widget build(BuildContext context) {
    final Widget content = listener == null
        ? BlocBuilder<B, S>(buildWhen: buildWhen, builder: builder)
        : BlocConsumer<B, S>(
            listenWhen: listenWhen,
            listener: listener!,
            buildWhen: buildWhen,
            builder: builder,
          );

    if (reuseExisting && context.readOrNull<B>() != null) {
      return content;
    }

    return BlocProvider<B>(create: create, child: content);
  }
}
