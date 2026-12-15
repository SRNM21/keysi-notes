import 'package:drift/drift.dart';
import 'package:keysi_notes/core/database/app_database.dart';
import 'package:keysi_notes/core/database/tables/app_setting_model.dart';

part 'app_setting_dao.g.dart';

@DriftAccessor(tables: <Type>[AppSettingsTable])
class AppSettingsDao extends DatabaseAccessor<AppDatabase>
    with _$AppSettingsDaoMixin {
  AppSettingsDao(super.db);

  Future<String?> getValue(String key) async {
    final AppSettingModel? setting =
        await (select(appSettingsTable)
              ..where(($AppSettingsTableTable t) => t.key.equals(key)))
            .getSingleOrNull();

    return setting?.value;
  }

  Future<void> setValue({required String key, required String value}) {
    return into(appSettingsTable).insertOnConflictUpdate(
      AppSettingsTableCompanion.insert(key: key, value: Value<String>(value)),
    );
  }

  Future<void> deleteValue(String key) {
    return (delete(
      appSettingsTable,
    )..where(($AppSettingsTableTable t) => t.key.equals(key))).go();
  }
}
