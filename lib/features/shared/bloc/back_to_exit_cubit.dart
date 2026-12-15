import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';

class BackToExitCubit extends Cubit<bool> {
  final Duration resetDuration;
  Timer? _timer;

  BackToExitCubit({this.resetDuration = AppDimensions.backToExitDuration})
    : super(false);

  void armExit() {
    _timer?.cancel();
    emit(true);
    _timer = Timer(resetDuration, _reset);
  }

  void reset() {
    _timer?.cancel();
    _timer = null;
    if (state) {
      emit(false);
    }
  }

  void _reset() {
    _timer = null;
    if (!isClosed) {
      emit(false);
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
