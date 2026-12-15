import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keysi_notes/core/contracts/app_info_service.dart';

sealed class AboutState extends Equatable {
  const AboutState();

  @override
  List<Object?> get props => <Object?>[];
}

final class AboutLoaded extends AboutState {
  final AppVersionInfo versionInfo;

  const AboutLoaded({required this.versionInfo});

  String get versionLabel => versionInfo.fullLabel;

  @override
  List<Object?> get props => <Object?>[versionInfo];
}

class AboutCubit extends Cubit<AboutState> {
  final AppInfoService _appInfoService;

  AboutCubit({required AppInfoService appInfoService})
    : _appInfoService = appInfoService,
      super(
        AboutLoaded(
          versionInfo: appInfoService.cachedVersionInfo ?? AppVersionInfo.empty,
        ),
      );

  Future<void> loadVersionInfo() async {
    final AppVersionInfo info = await _appInfoService.getVersionInfo();
    if (isClosed) {
      return;
    }

    emit(AboutLoaded(versionInfo: info));
  }
}
