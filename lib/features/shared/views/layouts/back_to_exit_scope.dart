import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/utils/messenger.dart';
import 'package:keysi_notes/features/shared/bloc/back_to_exit_cubit.dart';
import 'package:keysi_notes/features/shared/views/layouts/bloc_layout.dart';

class BackToExitScope extends StatelessWidget {
  final Widget child;
  final Duration resetDuration;

  const BackToExitScope({
    super.key,
    required this.child,
    this.resetDuration = AppDimensions.backToExitDuration,
  });

  @override
  Widget build(BuildContext context) {
    final bool routeCanPop = ModalRoute.of(context)?.canPop ?? false;

    return BlocLayout<BackToExitCubit, bool>(
      reuseExisting: true,
      create: (_) => BackToExitCubit(resetDuration: resetDuration),
      listenWhen: (bool previous, bool current) => !previous && current,
      listener: (BuildContext context, bool state) {
        Messenger.showSnackBar(
          content: const Flexible(
            child: Text(AppStrings.pressBackAgainToExitMessage),
          ),
          duration: resetDuration,
          clearCurrent: true,
        );
      },
      builder: (BuildContext context, bool isExitArmed) {
        return PopScope<Object?>(
          canPop: routeCanPop || isExitArmed,
          onPopInvokedWithResult: (bool didPop, Object? result) {
            if (didPop) {
              return;
            }
            context.read<BackToExitCubit>().armExit();
          },
          child: child,
        );
      },
    );
  }
}
