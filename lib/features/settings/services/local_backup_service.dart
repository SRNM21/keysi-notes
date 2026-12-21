import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/config/security_config.dart';
import 'package:keysi_notes/core/contracts/app_setting_repository.dart';
import 'package:keysi_notes/core/contracts/backup_file_gateway.dart';
import 'package:keysi_notes/core/contracts/backup_service.dart';
import 'package:keysi_notes/core/contracts/calendar_reminder_repository.dart';
import 'package:keysi_notes/core/contracts/note_media_repository.dart';
import 'package:keysi_notes/core/contracts/reminder_notification_service.dart';
import 'package:keysi_notes/core/contracts/time_zone_service.dart';
import 'package:keysi_notes/core/database/app_database.dart';
import 'package:keysi_notes/core/security/pin_hasher.dart';
import 'package:keysi_notes/core/theme/app_theme_mode.dart';
import 'package:keysi_notes/core/utils/g_date_format.dart';
import 'package:keysi_notes/core/utils/image_format_utils.dart';
import 'package:keysi_notes/core/utils/note_document_codec.dart';
import 'package:keysi_notes/features/calendar/domain/entities/calendar_reminder.dart';
import 'package:keysi_notes/features/settings/services/backup_crypto_service.dart';

class LocalBackupService implements BackupService {
  final AppDatabase _database;
  final AppSettingRepository _appSettingRepository;
  final CalendarReminderRepository _calendarReminderRepository;
  final ReminderNotificationService _reminderNotificationService;
  final TimeZoneService _timeZoneService;
  final BackupFileGateway _fileGateway;
  final NoteMediaRepository? _noteMediaRepository;
  final BackupCryptoService _cryptoService;
  final PinHasher _pinHasher;
  final DateTime Function() _clock;

  factory LocalBackupService({
    required AppDatabase database,
    required AppSettingRepository appSettingRepository,
    required CalendarReminderRepository calendarReminderRepository,
    required ReminderNotificationService reminderNotificationService,
    required TimeZoneService timeZoneService,
    required BackupFileGateway fileGateway,
    NoteMediaRepository? noteMediaRepository,
    BackupCryptoService? cryptoService,
    PinHasher? pinHasher,
    DateTime Function()? clock,
  }) {
    final PinHasher resolvedPinHasher = pinHasher ?? PinHasher();
    return LocalBackupService._(
      database: database,
      appSettingRepository: appSettingRepository,
      calendarReminderRepository: calendarReminderRepository,
      reminderNotificationService: reminderNotificationService,
      timeZoneService: timeZoneService,
      fileGateway: fileGateway,
      noteMediaRepository: noteMediaRepository,
      pinHasher: resolvedPinHasher,
      cryptoService:
          cryptoService ?? BackupCryptoService(pinHasher: resolvedPinHasher),
      clock: clock ?? DateTime.now,
    );
  }

  LocalBackupService._({
    required AppDatabase database,
    required AppSettingRepository appSettingRepository,
    required CalendarReminderRepository calendarReminderRepository,
    required ReminderNotificationService reminderNotificationService,
    required TimeZoneService timeZoneService,
    required BackupFileGateway fileGateway,
    required NoteMediaRepository? noteMediaRepository,
    required BackupCryptoService cryptoService,
    required PinHasher pinHasher,
    required DateTime Function() clock,
  }) : _database = database,
       _appSettingRepository = appSettingRepository,
       _calendarReminderRepository = calendarReminderRepository,
       _reminderNotificationService = reminderNotificationService,
       _timeZoneService = timeZoneService,
       _fileGateway = fileGateway,
       _noteMediaRepository = noteMediaRepository,
       _pinHasher = pinHasher,
       _cryptoService = cryptoService,
       _clock = clock;

  @override
  Future<BackupExportResult?> createAndSaveBackup({required String pin}) async {
    final bool isPinValid = await _appSettingRepository.verifyPin(pin);
    if (!isPinValid) {
      throw const BackupInvalidPinException(AppStrings.invalidPinMessage);
    }

    final _RawBackupSnapshot snapshot = await _database.transaction(() async {
      final List<FolderModel> folders = await _database
          .select(_database.foldersTable)
          .get();
      final List<NoteModel> notes = await _database
          .select(_database.notesTable)
          .get();
      final List<CalendarReminderModel> reminders = await _database
          .select(_database.calendarRemindersTable)
          .get();
      final List<AppSettingModel> settings = await _database
          .select(_database.appSettingsTable)
          .get();

      final Map<String, String> settingsMap = <String, String>{
        for (final AppSettingModel setting in settings)
          setting.key: setting.value,
      };

      return _RawBackupSnapshot(
        folders: folders,
        notes: notes,
        reminders: reminders,
        pinHash: settingsMap[SecurityConfig.pinStorageKey],
        timeZone: settingsMap[SecurityConfig.timeZoneStorageKey],
        themeMode: settingsMap[SecurityConfig.themeModeStorageKey],
      );
    });

    final Set<String> referencedMediaIds = <String>{};
    for (final NoteModel note in snapshot.notes) {
      referencedMediaIds.addAll(
        NoteDocumentCodec.extractImageIds(note.content),
      );
    }
    final List<NoteMediaBackupEntry> mediaEntries =
        _noteMediaRepository == null || referencedMediaIds.isEmpty
        ? const <NoteMediaBackupEntry>[]
        : await _noteMediaRepository.exportMediaByIds(referencedMediaIds);

    final DateTime now = _clock();
    final Map<String, Object?> payload = _encodeSnapshot(
      snapshot,
      mediaEntries,
      now,
    );
    final Uint8List encryptedBytes = await _cryptoService.encrypt(
      plaintext: jsonEncode(payload),
      pin: pin,
    );

    final String timestamp = GDateFormat.backupTimestamp(now);
    final String fileName =
        '${SecurityConfig.backupFilePrefix}$timestamp${SecurityConfig.backupFileExtension}';

    final String? savedTarget;
    try {
      savedTarget = await _fileGateway.saveBackupFile(
        fileName: fileName,
        bytes: encryptedBytes,
        dialogTitle: AppStrings.backupSaveDialogTitle,
        mimeType: SecurityConfig.backupFileMimeType,
      );
    } catch (_) {
      throw const BackupStorageException(AppStrings.backupExportErrorMessage);
    }

    if (savedTarget == null) {
      return null;
    }

    return BackupExportResult(
      fileName: fileName,
      noteCount: snapshot.notes.length,
      folderCount: snapshot.folders.length,
      reminderCount: snapshot.reminders.length,
    );
  }

  @override
  Future<PickedBackupFile?> pickAndValidateBackup() async {
    final PickedBackupFile? picked;
    try {
      picked = await _fileGateway.pickBackupFile(
        dialogTitle: AppStrings.backupPickDialogTitle,
      );
    } catch (_) {
      throw const BackupStorageException(AppStrings.backupRestoreErrorMessage);
    }

    if (picked == null) {
      return null;
    }

    _cryptoService.validateEnvelope(picked.bytes);
    return picked;
  }

  @override
  Future<BackupRestoreSummary> restoreBackup({
    required Uint8List bytes,
    required String pin,
  }) async {
    final String plaintext = await _cryptoService.decrypt(
      bytes: bytes,
      pin: pin,
    );
    final _ParsedBackupPayload parsed = _decodePayload(plaintext);
    final String restoredPinHash = await _resolveRestoredPinHash(
      pin: pin,
      candidateHash: parsed.pinHash,
    );

    final List<CalendarReminder> existingReminders =
        await _calendarReminderRepository.getReminders();

    await _database.transaction(() async {
      await _database.delete(_database.noteMediaTable).go();
      await _database.delete(_database.notesTable).go();
      await _database.delete(_database.foldersTable).go();
      await _database.delete(_database.calendarRemindersTable).go();
      await _database.delete(_database.appSettingsTable).go();

      if (parsed.folders.isNotEmpty) {
        await _database.batch((Batch batch) {
          batch.insertAll(_database.foldersTable, parsed.folders);
        });
      }

      if (parsed.notes.isNotEmpty) {
        await _database.batch((Batch batch) {
          batch.insertAll(_database.notesTable, parsed.notes);
        });
      }

      if (parsed.reminders.isNotEmpty) {
        await _database.batch((Batch batch) {
          batch.insertAll(_database.calendarRemindersTable, parsed.reminders);
        });
      }

      final List<AppSettingsTableCompanion> settingRows =
          <AppSettingsTableCompanion>[
            AppSettingsTableCompanion.insert(
              key: SecurityConfig.pinStorageKey,
              value: Value<String>(restoredPinHash),
            ),
            if (parsed.timeZone != null && parsed.timeZone!.isNotEmpty)
              AppSettingsTableCompanion.insert(
                key: SecurityConfig.timeZoneStorageKey,
                value: Value<String>(parsed.timeZone!),
              ),
            AppSettingsTableCompanion.insert(
              key: SecurityConfig.themeModeStorageKey,
              value: Value<String>(parsed.themeMode.name),
            ),
          ];

      await _database.batch((Batch batch) {
        batch.insertAll(_database.appSettingsTable, settingRows);
      });
    });

    await _noteMediaRepository?.replaceAllMedia(parsed.media);
    await _appSettingRepository.invalidateCache();
    await _timeZoneService.applyTimeZone(parsed.timeZone);

    if (existingReminders.isNotEmpty) {
      await Future.wait<void>(
        existingReminders.map(
          (CalendarReminder existing) =>
              _reminderNotificationService.cancelReminder(existing.id),
        ),
      );
    }

    final List<CalendarReminder> restoredReminders =
        await _calendarReminderRepository.getReminders();
    await _reminderNotificationService.syncReminders(restoredReminders);

    return BackupRestoreSummary(
      noteCount: parsed.notes.length,
      folderCount: parsed.folders.length,
      reminderCount: parsed.reminders.length,
    );
  }

  Future<String> _resolveRestoredPinHash({
    required String pin,
    required String? candidateHash,
  }) async {
    if (candidateHash != null && candidateHash.isNotEmpty) {
      final bool matches = await _pinHasher.verify(
        pin: pin,
        storedHash: candidateHash,
      );
      if (matches) {
        return candidateHash;
      }
    }

    return _pinHasher.hash(pin);
  }

  Map<String, Object?> _encodeSnapshot(
    _RawBackupSnapshot snapshot,
    List<NoteMediaBackupEntry> mediaEntries,
    DateTime exportedAt,
  ) {
    return <String, Object?>{
      SecurityConfig.backupPayloadExportedAtKey: exportedAt
          .toUtc()
          .toIso8601String(),
      SecurityConfig.backupPayloadFoldersKey: snapshot.folders
          .map(
            (FolderModel folder) => <String, Object?>{
              SecurityConfig.backupFieldIdKey: folder.id,
              SecurityConfig.backupFieldNameKey: folder.name,
              SecurityConfig.backupFieldIsPinnedKey: folder.isPinned,
              SecurityConfig.backupFieldCreatedAtKey: folder.createdAt
                  .toIso8601String(),
              SecurityConfig.backupFieldUpdatedAtKey: folder.updatedAt
                  .toIso8601String(),
            },
          )
          .toList(),
      SecurityConfig.backupPayloadNotesKey: snapshot.notes
          .map(
            (NoteModel note) => <String, Object?>{
              SecurityConfig.backupFieldIdKey: note.id,
              SecurityConfig.backupFieldFolderIdKey: note.folderId,
              SecurityConfig.backupFieldTitleKey: note.title,
              SecurityConfig.backupFieldContentKey: note.content,
              SecurityConfig.backupFieldIsPinnedKey: note.isPinned,
              SecurityConfig.backupFieldIsPrivateKey: note.isPrivate,
              SecurityConfig.backupFieldCreatedAtKey: note.createdAt
                  .toIso8601String(),
              SecurityConfig.backupFieldUpdatedAtKey: note.updatedAt
                  .toIso8601String(),
            },
          )
          .toList(),
      SecurityConfig.backupPayloadRemindersKey: snapshot.reminders
          .map(
            (CalendarReminderModel reminder) => <String, Object?>{
              SecurityConfig.backupFieldIdKey: reminder.id,
              SecurityConfig.backupFieldTitleKey: reminder.title,
              SecurityConfig.backupFieldIsAllDayKey: reminder.isAllDay,
              SecurityConfig.backupFieldStartDateTimeKey: reminder.startDateTime
                  .toIso8601String(),
              SecurityConfig.backupFieldEndDateTimeKey: reminder.endDateTime
                  .toIso8601String(),
              SecurityConfig.backupFieldRepeatKey: reminder.repeat,
              SecurityConfig.backupFieldAlertValueKey: reminder.alertValue,
              SecurityConfig.backupFieldAlertUnitKey: reminder.alertUnit,
              SecurityConfig.backupFieldAlertIsCustomKey:
                  reminder.alertIsCustom,
              SecurityConfig.backupFieldIsReminderEnabledKey:
                  reminder.isReminderEnabled,
              SecurityConfig.backupFieldIsCompletedKey: reminder.isCompleted,
              SecurityConfig.backupFieldCreatedAtKey: reminder.createdAt
                  .toIso8601String(),
              SecurityConfig.backupFieldUpdatedAtKey: reminder.updatedAt
                  .toIso8601String(),
            },
          )
          .toList(),
      SecurityConfig.backupPayloadSettingsKey: <String, Object?>{
        SecurityConfig.backupPayloadPinHashKey: snapshot.pinHash,
        SecurityConfig.backupPayloadTimeZoneKey: snapshot.timeZone,
        SecurityConfig.backupPayloadThemeModeKey:
            snapshot.themeMode ?? AppThemeMode.system.name,
      },
      if (mediaEntries.isNotEmpty)
        SecurityConfig.backupPayloadMediaKey: mediaEntries
            .map(
              (NoteMediaBackupEntry entry) => <String, Object?>{
                SecurityConfig.backupFieldIdKey: entry.id,
                SecurityConfig.backupFieldNoteIdKey: entry.noteId,
                SecurityConfig.backupFieldMimeTypeKey: entry.mimeType,
                SecurityConfig.backupFieldWidthKey: entry.width,
                SecurityConfig.backupFieldHeightKey: entry.height,
                SecurityConfig.backupFieldCreatedAtKey: entry.createdAt
                    .toIso8601String(),
                SecurityConfig.backupFieldDataKey: base64Encode(entry.bytes),
              },
            )
            .toList(),
    };
  }

  _ParsedBackupPayload _decodePayload(String plaintext) {
    try {
      final Object? decoded = jsonDecode(plaintext);
      if (decoded is! Map<String, dynamic>) {
        throw const BackupFormatException(AppStrings.backupInvalidFileError);
      }

      final List<Object?> rawFolders = _requireList(
        decoded[SecurityConfig.backupPayloadFoldersKey],
      );
      final List<Object?> rawNotes = _requireList(
        decoded[SecurityConfig.backupPayloadNotesKey],
      );
      final List<Object?> rawReminders = _requireList(
        decoded[SecurityConfig.backupPayloadRemindersKey],
      );

      final Object? rawSettings =
          decoded[SecurityConfig.backupPayloadSettingsKey];
      final Map<String, dynamic> settings = rawSettings is Map<String, dynamic>
          ? rawSettings
          : const <String, dynamic>{};

      final List<FoldersTableCompanion> folders = <FoldersTableCompanion>[];
      final Set<String> folderIds = <String>{};

      for (final Object? item in rawFolders) {
        final Map<String, dynamic> map = _requireMap(item);
        final String id = _requireString(map[SecurityConfig.backupFieldIdKey]);
        folderIds.add(id);
        folders.add(
          FoldersTableCompanion.insert(
            id: id,
            name: Value<String>(
              _optionalString(map[SecurityConfig.backupFieldNameKey]) ?? '',
            ),
            isPinned: Value<bool>(
              _optionalBool(map[SecurityConfig.backupFieldIsPinnedKey]) ??
                  false,
            ),
            createdAt: _requireDateTime(
              map[SecurityConfig.backupFieldCreatedAtKey],
            ),
            updatedAt: _requireDateTime(
              map[SecurityConfig.backupFieldUpdatedAtKey],
            ),
          ),
        );
      }

      final List<NotesTableCompanion> notes = <NotesTableCompanion>[];
      final Set<String> noteIds = <String>{};
      for (final Object? item in rawNotes) {
        final Map<String, dynamic> map = _requireMap(item);
        final String id = _requireString(map[SecurityConfig.backupFieldIdKey]);
        noteIds.add(id);
        final String? rawFolderId = _optionalString(
          map[SecurityConfig.backupFieldFolderIdKey],
        );
        final String? validFolderId =
            rawFolderId != null && folderIds.contains(rawFolderId)
            ? rawFolderId
            : null;

        notes.add(
          NotesTableCompanion.insert(
            id: id,
            folderId: Value<String?>(validFolderId),
            title: Value<String>(
              _optionalString(map[SecurityConfig.backupFieldTitleKey]) ?? '',
            ),
            content: Value<String>(
              _optionalString(map[SecurityConfig.backupFieldContentKey]) ?? '',
            ),
            isPinned: Value<bool>(
              _optionalBool(map[SecurityConfig.backupFieldIsPinnedKey]) ??
                  false,
            ),
            isPrivate: Value<bool>(
              _optionalBool(map[SecurityConfig.backupFieldIsPrivateKey]) ??
                  false,
            ),
            createdAt: _requireDateTime(
              map[SecurityConfig.backupFieldCreatedAtKey],
            ),
            updatedAt: _requireDateTime(
              map[SecurityConfig.backupFieldUpdatedAtKey],
            ),
          ),
        );
      }

      final List<CalendarRemindersTableCompanion> reminders =
          <CalendarRemindersTableCompanion>[];
      for (final Object? item in rawReminders) {
        final Map<String, dynamic> map = _requireMap(item);
        final String id = _requireString(map[SecurityConfig.backupFieldIdKey]);
        final String title = _requireString(
          map[SecurityConfig.backupFieldTitleKey],
        );
        final ReminderRepeat repeat = ReminderRepeat.values.byName(
          _requireString(map[SecurityConfig.backupFieldRepeatKey]),
        );
        final ReminderAlertUnit alertUnit = ReminderAlertUnit.values.byName(
          _requireString(map[SecurityConfig.backupFieldAlertUnitKey]),
        );

        reminders.add(
          CalendarRemindersTableCompanion.insert(
            id: id,
            title: title,
            isAllDay: Value<bool>(
              _optionalBool(map[SecurityConfig.backupFieldIsAllDayKey]) ??
                  false,
            ),
            startDateTime: _requireDateTime(
              map[SecurityConfig.backupFieldStartDateTimeKey],
            ),
            endDateTime: _requireDateTime(
              map[SecurityConfig.backupFieldEndDateTimeKey],
            ),
            repeat: repeat.name,
            alertValue: Value<int>(
              _optionalInt(map[SecurityConfig.backupFieldAlertValueKey]) ?? 0,
            ),
            alertUnit: alertUnit.name,
            alertIsCustom: Value<bool>(
              _optionalBool(map[SecurityConfig.backupFieldAlertIsCustomKey]) ??
                  false,
            ),
            isReminderEnabled: Value<bool>(
              _optionalBool(
                    map[SecurityConfig.backupFieldIsReminderEnabledKey],
                  ) ??
                  true,
            ),
            isCompleted: Value<bool>(
              _optionalBool(map[SecurityConfig.backupFieldIsCompletedKey]) ??
                  false,
            ),
            createdAt: _requireDateTime(
              map[SecurityConfig.backupFieldCreatedAtKey],
            ),
            updatedAt: _requireDateTime(
              map[SecurityConfig.backupFieldUpdatedAtKey],
            ),
          ),
        );
      }

      final String? pinHash = _optionalString(
        settings[SecurityConfig.backupPayloadPinHashKey],
      );
      final String? rawTimeZone = _optionalString(
        settings[SecurityConfig.backupPayloadTimeZoneKey],
      );
      final String? timeZone = rawTimeZone != null && rawTimeZone.isNotEmpty
          ? rawTimeZone
          : null;
      final AppThemeMode themeMode = AppThemeMode.fromStorageValue(
        _optionalString(settings[SecurityConfig.backupPayloadThemeModeKey]),
      );

      final List<NoteMediaBackupEntry> media = _decodeMediaEntries(
        decoded[SecurityConfig.backupPayloadMediaKey],
        validNoteIds: noteIds,
      );

      return _ParsedBackupPayload(
        folders: folders,
        notes: notes,
        reminders: reminders,
        media: media,
        pinHash: pinHash,
        timeZone: timeZone,
        themeMode: themeMode,
      );
    } on BackupException {
      rethrow;
    } catch (_) {
      throw const BackupFormatException(AppStrings.backupInvalidFileError);
    }
  }

  List<Object?> _requireList(Object? value) {
    if (value is! List<Object?>) {
      throw const BackupFormatException(AppStrings.backupInvalidFileError);
    }
    return value;
  }

  Map<String, dynamic> _requireMap(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const BackupFormatException(AppStrings.backupInvalidFileError);
    }
    return value;
  }

  String _requireString(Object? value) {
    if (value is! String || value.isEmpty) {
      throw const BackupFormatException(AppStrings.backupInvalidFileError);
    }
    return value;
  }

  String? _optionalString(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is! String) {
      throw const BackupFormatException(AppStrings.backupInvalidFileError);
    }
    return value;
  }

  bool? _optionalBool(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is! bool) {
      throw const BackupFormatException(AppStrings.backupInvalidFileError);
    }
    return value;
  }

  int? _optionalInt(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is! int) {
      throw const BackupFormatException(AppStrings.backupInvalidFileError);
    }
    return value;
  }

  DateTime _requireDateTime(Object? value) {
    if (value is! String) {
      throw const BackupFormatException(AppStrings.backupInvalidFileError);
    }
    return DateTime.parse(value);
  }

  List<NoteMediaBackupEntry> _decodeMediaEntries(
    Object? rawMedia, {
    required Set<String> validNoteIds,
  }) {
    if (rawMedia == null) {
      return const <NoteMediaBackupEntry>[];
    }
    final List<Object?> rawList = _requireList(rawMedia);
    final List<NoteMediaBackupEntry> entries = <NoteMediaBackupEntry>[];

    for (final Object? item in rawList) {
      final Map<String, dynamic> map = _requireMap(item);
      final String id = _requireString(map[SecurityConfig.backupFieldIdKey]);
      final String? rawNoteId = _optionalString(
        map[SecurityConfig.backupFieldNoteIdKey],
      );
      final String? validNoteId =
          rawNoteId != null && validNoteIds.contains(rawNoteId)
          ? rawNoteId
          : null;
      final String encodedData = _requireString(
        map[SecurityConfig.backupFieldDataKey],
      );
      final Uint8List bytes = Uint8List.fromList(base64Decode(encodedData));
      final InspectedImage inspected = ImageFormatUtils.inspect(bytes);
      final String mimeType =
          _optionalString(map[SecurityConfig.backupFieldMimeTypeKey]) ??
          inspected.mimeType;
      final int? width =
          _optionalInt(map[SecurityConfig.backupFieldWidthKey]) ??
          inspected.width;
      final int? height =
          _optionalInt(map[SecurityConfig.backupFieldHeightKey]) ??
          inspected.height;
      final DateTime createdAt = _requireDateTime(
        map[SecurityConfig.backupFieldCreatedAtKey],
      );

      entries.add(
        NoteMediaBackupEntry(
          id: id,
          noteId: validNoteId,
          mimeType: mimeType,
          width: width,
          height: height,
          bytes: bytes,
          createdAt: createdAt,
        ),
      );
    }

    return entries;
  }
}

class _RawBackupSnapshot {
  final List<FolderModel> folders;
  final List<NoteModel> notes;
  final List<CalendarReminderModel> reminders;
  final String? pinHash;
  final String? timeZone;
  final String? themeMode;

  const _RawBackupSnapshot({
    required this.folders,
    required this.notes,
    required this.reminders,
    this.pinHash,
    this.timeZone,
    this.themeMode,
  });
}

class _ParsedBackupPayload {
  final List<FoldersTableCompanion> folders;
  final List<NotesTableCompanion> notes;
  final List<CalendarRemindersTableCompanion> reminders;
  final List<NoteMediaBackupEntry> media;
  final String? pinHash;
  final String? timeZone;
  final AppThemeMode themeMode;

  const _ParsedBackupPayload({
    required this.folders,
    required this.notes,
    required this.reminders,
    this.media = const <NoteMediaBackupEntry>[],
    this.pinHash,
    this.timeZone,
    required this.themeMode,
  });
}
