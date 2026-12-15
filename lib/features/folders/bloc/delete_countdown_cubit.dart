import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';

class DeleteCountdownCubit extends Cubit<int> {
  Timer? _timer;

  DeleteCountdownCubit({
    int initialSeconds = AppDimensions.folderDeleteCountdownSeconds,
  }) : super(initialSeconds) {
    _start();
  }

  void _start() {
    _timer = Timer.periodic(AppDimensions.oneSecondDuration, (_) {
      if (state <= 1) {
        _timer?.cancel();
        emit(0);
        return;
      }

      emit(state - 1);
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
