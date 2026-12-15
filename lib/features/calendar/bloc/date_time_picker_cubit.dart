import 'package:flutter_bloc/flutter_bloc.dart';

class DateTimePickerCubit extends Cubit<DateTime> {
  DateTimePickerCubit(super.initialDateTime);

  void selectDate(DateTime date) {
    emit(DateTime(date.year, date.month, date.day, state.hour, state.minute));
  }

  void selectTime(int hour, int minute) {
    emit(DateTime(state.year, state.month, state.day, hour, minute));
  }
}
