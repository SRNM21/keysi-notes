import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/contracts/app_setting_repository.dart';
import 'package:keysi_notes/core/theme/app_theme_mode.dart';

class ThemeCubit extends Cubit<AppThemeMode> {
  final AppSettingRepository _appSettingRepository;

  ThemeCubit({
    required AppSettingRepository appSettingRepository,
    AppThemeMode initialThemeMode = AppThemeMode.system,
  }) : _appSettingRepository = appSettingRepository,
       super(initialThemeMode);

  Future<void> loadThemeMode() async {
    final AppThemeMode mode = await _appSettingRepository.getThemeMode();
    if (!isClosed && state != mode) {
      emit(mode);
    }
  }

  void applyThemeMode(AppThemeMode mode) {
    if (!isClosed && state != mode) {
      emit(mode);
    }
  }
}
