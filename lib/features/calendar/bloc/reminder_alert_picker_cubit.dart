import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';

class ReminderAlertPickerState extends Equatable {
  final bool isCustomMode;
  final ReminderAlertUnit customUnit;
  final String? customError;

  const ReminderAlertPickerState({
    required this.isCustomMode,
    required this.customUnit,
    this.customError,
  });

  ReminderAlertPickerState copyWith({
    bool? isCustomMode,
    ReminderAlertUnit? customUnit,
    String? customError,
    bool clearError = false,
  }) {
    return ReminderAlertPickerState(
      isCustomMode: isCustomMode ?? this.isCustomMode,
      customUnit: customUnit ?? this.customUnit,
      customError: clearError ? null : (customError ?? this.customError),
    );
  }

  @override
  List<Object?> get props => <Object?>[isCustomMode, customUnit, customError];
}

class ReminderAlertPickerCubit extends Cubit<ReminderAlertPickerState> {
  ReminderAlertPickerCubit(ReminderAlert selectedAlert)
    : super(
        ReminderAlertPickerState(
          isCustomMode: selectedAlert.isCustom,
          customUnit: selectedAlert.isCustom
              ? selectedAlert.unit
              : ReminderAlertUnit.minutes,
        ),
      );

  void enableCustomMode() {
    emit(state.copyWith(isCustomMode: true, clearError: true));
  }

  void selectUnit(ReminderAlertUnit unit) {
    emit(state.copyWith(customUnit: unit));
  }

  void clearError() {
    if (state.customError != null) {
      emit(state.copyWith(clearError: true));
    }
  }

  ReminderAlert? validateAndBuildCustomAlert(String rawValue) {
    final int? parsed = int.tryParse(rawValue.trim());
    if (parsed == null || parsed < AppDimensions.minCustomAlertValue) {
      emit(state.copyWith(customError: AppStrings.customAlertMinError));
      return null;
    }

    return ReminderAlert(value: parsed, unit: state.customUnit, isCustom: true);
  }
}
