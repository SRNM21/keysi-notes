import 'package:keysi_notes/core/config/app_dimensions.dart';

class AppStrings {
  const AppStrings._();

  static const String appTitle = 'Keysi Notes';
  static const String pressBackAgainToExitMessage = 'Press back again to exit';
  static const String allFolderId = 'all';
  static const String allFoldersLabel = 'All';

  static const String mainViewsSectionLabel = 'MAIN VIEWS';
  static const String foldersSectionLabel = 'FOLDERS';
  static const String sidebarNotesTitle = 'Notes';
  static const String sidebarVaultTitle = 'Private Vault';
  static const String sidebarCalendarTitle = 'Calendar & Reminders';
  static const String sidebarSettingsTitle = 'Settings';
  static const String manageAction = 'Manage';

  static const String closeTooltip = 'Close';
  static const String backTooltip = 'Back';
  static const String sidebarTooltip = 'Sidebar';
  static const String moveTooltip = 'Move';
  static const String clearSelectionTooltip = 'Clear selection';
  static const String selectAllTooltip = 'Select all';
  static const String clearSearchTooltip = 'Clear search';
  static const String previousYearTooltip = 'Previous year';
  static const String previousMonthTooltip = 'Previous month';
  static const String nextYearTooltip = 'Next year';
  static const String nextMonthTooltip = 'Next month';
  static const String switchToMonthViewTooltip = 'Switch to month view';
  static const String switchToYearViewTooltip = 'Switch to year view';
  static const String jumpToTodayTooltip = 'Jump to today';
  static const String saveReminderTooltip = 'Save Reminder';
  static const String clearKeypadTooltip = 'Clear PIN';
  static const String backspaceTooltip = 'Backspace';
  static const String newNoteTooltip = 'New note';
  static const String undoTooltip = 'Undo';
  static const String redoTooltip = 'Redo';
  static const String formatToolbarTooltip = 'Text formatting';
  static const String formatToolbarActiveValue = 'Active';
  static const String closeFormatToolbarTooltip = 'Close formatting';
  static const String formatHighlightTooltip = 'Highlight';
  static const String formatHeading1Tooltip = 'Heading 1';
  static const String formatHeading2Tooltip = 'Heading 2';
  static const String formatHeading3Tooltip = 'Heading 3';
  static const String formatBoldTooltip = 'Bold';
  static const String formatItalicTooltip = 'Italic';
  static const String formatUnderlineTooltip = 'Underline';
  static const String formatStrikethroughTooltip = 'Strikethrough';
  static const String formatBulletListTooltip = 'Bulleted list';
  static const String formatOrderedListTooltip = 'Numbered list';
  static const String formatCheckboxTooltip = 'Checkbox';
  static const String formatDividerTooltip = 'Horizontal line';
  static const String formatImageTooltip = 'Insert image';
  static const String formatQuoteTooltip = 'Quote';
  static const String formatAlignLeftTooltip = 'Align left';
  static const String formatAlignCenterTooltip = 'Align center';
  static const String formatAlignRightTooltip = 'Align right';
  static const String formatIndentIncreaseTooltip = 'Indent in';
  static const String formatIndentDecreaseTooltip = 'Indent out';
  static const String removeDividerTooltip = 'Remove line';
  static const String viewImageTooltip = 'View full size';
  static const String minimizeImageTooltip = 'Minimize image';
  static const String maximizeImageTooltip = 'Maximize image';
  static const String removeImageTooltip = 'Remove image';

  static const String cancelAction = 'Cancel';
  static const String deleteAction = 'Delete';
  static const String confirmDeleteAction = 'Yes, Delete';
  static const String hideAction = 'Hide';
  static const String moveToPublicAction = 'Move to public';
  static const String moveAction = 'Move';
  static const String pinAction = 'Pin';
  static const String unpinAction = 'Unpin';
  static const String editAction = 'Edit';
  static const String saveAction = 'Save';
  static const String createAction = 'Create';
  static const String doneAction = 'Done';
  static const String todayLabel = 'Today';

  static const String searchNotesHint = 'Search notes';
  static const String previewTitleDefault = 'Untitled';
  static const String ellipsis = '...';
  static const String bulletSymbol = '•';
  static const String orderedListSuffix = '.';
  static const String matchSingular = 'match';
  static const String matchPlural = 'matches';
  static const String noteSingular = 'note';
  static const String folderSingular = 'folder';
  static const String characterSingular = 'character';
  static const String imageSingular = 'image';
  static const String emptyNotesTitle = 'No notes yet';
  static const String emptyNotesMessage = 'Tap + to create your first note';
  static const String permanentDeleteWarning =
      'This action is permanent and cannot be undone.';

  static const String foldersHeaderTitle = 'Folders';
  static const String newFolderTitle = 'New Folder';
  static const String editFolderTitle = 'Edit Folder';
  static const String folderNameHint = 'Folder name';
  static const String folderNameRequiredError = 'Folder name is required';
  static const String folderNameDuplicateError =
      'A folder with this name already exists';
  static const String folderAddedMessage = 'New folder is added!';
  static const String folderUpdatedMessage = 'Folder is updated!';
  static const String moveToFolderTitle = 'Move to folder';
  static const String deleteFoldersWarning =
      'Choose what should happen to the notes inside. '
      'This action is permanent and cannot be undone.';
  static const String deleteFoldersKeepNotes = 'Delete folders, keep notes';
  static const String deleteFoldersAndNotes = 'Delete folders and notes';

  static const String noteEditorTitleHint = 'Title';
  static const String noteEditorContentHint = 'Start typing';
  static const String noteEditorCheckboxHint = 'To-do';
  static const String noteEditorQuoteHint = 'Quote';
  static const String noteNotFoundError = 'Note not found';
  static const String folderUnavailableError =
      'Selected folder is no longer available';
  static const String pickImageDialogTitle = 'Select Image';
  static const String imageUnavailableLabel = 'Image unavailable';
  static const String imageInvalidError =
      'Please select a valid image file (PNG, JPG, WebP, GIF, or BMP).';
  static const String imageTooLargeError =
      'Image is too large. Please choose an image under 15 MB.';
  static const String imageInsertErrorMessage =
      'Unable to insert image. Please try again.';
  static const String mimeTypePng = 'image/png';
  static const String mimeTypeJpeg = 'image/jpeg';
  static const String mimeTypeWebp = 'image/webp';
  static const String mimeTypeGif = 'image/gif';
  static const String mimeTypeBmp = 'image/bmp';

  static const String vaultHeaderTitle = 'Secret Vault';
  static const String vaultPinPrompt =
      'Enter the 4-digit PIN to view hidden notes';
  static const String vaultEmptyTitle = 'No hidden notes';
  static const String vaultEmptyMessage =
      'Your secret vault is currently empty';
  static const String vaultNoSearchMatchTitle = 'No matching notes';
  static const String invalidPinMessage = 'Incorrect PIN.';
  static const String timeoutMessage =
      'Too many incorrect attempts. Please try again later.';
  static const String defaultTimeoutMessage =
      'Too many incorrect PIN attempts.';
  static const String verifyPinErrorMessage =
      'Unable to verify PIN. Please try again.';
  static const String loadHiddenNotesErrorMessage =
      'Unable to load hidden notes. Please try again.';
  static const String keypadClearKey = 'CLR';
  static const String keypadBackspaceKey = 'BACKSPACE';
  static const List<List<String>> numericKeypadRows = <List<String>>[
    <String>['1', '2', '3'],
    <String>['4', '5', '6'],
    <String>['7', '8', '9'],
    <String>[keypadClearKey, '0', keypadBackspaceKey],
  ];

  static const String calendarHeaderTitle = 'Calendar';
  static const String calendarRemindersTitle = 'Reminders & Events';
  static const String calendarEmptyRemindersText = 'No upcoming reminders!';
  static const String calendarAddReminderButtonText = '+ Add Reminder';
  static const String deleteReminderTitle = 'Delete Reminder?';
  static const String newReminderTitle = 'New Reminder';
  static const String eventDetailsTitle = 'Event Details';
  static const String editEventTitle = 'Edit Event';
  static const String addReminderAction = 'Add Reminder';
  static const String scheduleLabel = 'Schedule';
  static const String statusLabel = 'Status';
  static const String completedStatusLabel = 'Completed';
  static const String ongoingStatusLabel = 'Ongoing';
  static const String upcomingStatusLabel = 'Upcoming';
  static const String alertOnLabel = 'On';
  static const String alertOffLabel = 'Off';
  static const String reminderTitleHint = 'Reminder title';
  static const String reminderTitleRequiredError = 'Please enter a title';
  static const String reminderEndBeforeStartError =
      'End date & time must be after start';
  static const String customAlertMinError = 'Enter a value of 1 or more';
  static const String allDayLabel = 'All day';
  static const String dateLabel = 'Date';
  static const String selectDateTitle = 'Select Date';
  static const String fromLabel = 'From';
  static const String toLabel = 'To';
  static const String repeatLabel = 'Repeat';
  static const String reminderLabel = 'Reminder';
  static const String reminderAlarmLabel = 'Phone alarm & alert';
  static const String reminderAlertOffLabel = 'Alert off';
  static const String customLabel = 'Custom';
  static const String beforeEventStartsLabel = 'before event starts';
  static const String applyCustomReminderAction = 'Apply Custom Reminder';
  static const String whenEventStartsLabel = 'When event starts';
  static const String amLabel = 'AM';
  static const String pmLabel = 'PM';
  static const String timeSeparator = ':';
  static const String dateRangeSeparator = ' – ';
  static const String relativeDateSeparator = ' · ';

  static const String justNowLabel = 'Just now';
  static const String yesterdayLabel = 'Yesterday';
  static const String inOneDayLabel = 'In 1 day';
  static const String oneDayAgoLabel = '1 day ago';

  static const String repeatNeverLabel = 'Never';
  static const String repeatDailyLabel = 'Daily';
  static const String repeatWeekdaysLabel = 'Mon to Fri';
  static const String repeatWeeklyLabel = 'Weekly';
  static const String repeatMonthlyLabel = 'Monthly';
  static const String repeatYearlyLabel = 'Yearly';

  static const String minuteSingular = 'minute';
  static const String minutePlural = 'minutes';
  static const String hourSingular = 'hour';
  static const String hourPlural = 'hours';
  static const String daySingular = 'day';
  static const String dayPlural = 'days';
  static const String monthSingular = 'month';
  static const String monthPlural = 'months';

  static const String minutesHeading = 'Minutes';
  static const String hoursHeading = 'Hours';
  static const String daysHeading = 'Days';
  static const String monthsHeading = 'Months';

  static const List<String> sundayFirstWeekdays = <String>[
    'S',
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
  ];

  static const List<String> sundayFirstWeekdayTooltips = <String>[
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  static const List<String> monthNames = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const String timeFormatPattern = 'h:mm a';
  static const String weekdayFormatPattern = 'EEE';
  static const String monthDayFormatPattern = 'MMM d';
  static const String monthDayYearFormatPattern = 'MMM d, y';
  static const String editorTimestampFormatPattern = 'MMM d, y h:mm a';
  static const String scheduleDateTimePattern = 'MMM d, yyyy · h:mm a';
  static const String fullDatePattern = 'EEE, MMM d, yyyy';
  static const String fullDateTimePattern = 'EEE, MMM d, yyyy · h:mm a';
  static const String shortWeekdayDatePattern = 'EEE, MMM d';
  static const String monthYearPattern = 'MMM yyyy';
  static const String shortMonthDayTimePattern = 'MMM d, h:mm a';
  static const String isoDatePattern = 'yyyy-MM-dd';

  static const String checkerCheckedKey = 'check';
  static const String checkerEmptyKey = 'empty';
  static const String reminderTitleFieldKey = 'reminder_title_field';
  static const String allDayRowKey = 'all_day_row';
  static const String allDayCheckboxKey = 'all_day_checkbox';
  static const String allDayDateButtonKey = 'all_day_date_button';
  static const String fromDateTimeButtonKey = 'from_datetime_button';
  static const String toDateTimeButtonKey = 'to_datetime_button';
  static const String repeatButtonKey = 'repeat_button';
  static const String reminderAlertButtonKey = 'reminder_alert_button';
  static const String reminderAlarmSwitchKey = 'reminder_alarm_switch';
  static const String submitReminderButtonKey = 'submit_reminder_button';
  static const String editReminderButtonKey = 'edit_reminder_button';
  static const String deleteReminderButtonKey = 'delete_reminder_button';
  static const String confirmDeleteReminderButtonKey =
      'confirm_delete_reminder_button';
  static const String cancelConfirmationButtonKey =
      'cancel_confirmation_button';
  static const String confirmDialogButtonKey = 'confirm_dialog_button';
  static const String saveEditedReminderButtonKey =
      'save_edited_reminder_button';
  static const String dateTimePickerPreviewKey = 'datetime_picker_preview';
  static const String dateTimePickerTimeWheelKey = 'datetime_picker_time_wheel';
  static const String dateTimePickerDoneButtonKey =
      'datetime_picker_done_button';
  static const String customAlertOptionKey = 'custom_alert_option';
  static const String customAlertValueFieldKey = 'custom_alert_value_field';
  static const String applyCustomAlertButtonKey = 'apply_custom_alert_button';

  static const String docVersionKey = 'keysiDocVersion';
  static const String docBlocksKey = 'blocks';
  static const String docBlockIdKey = 'id';
  static const String docBlockTypeKey = 'type';
  static const String docBlockTextKey = 'text';
  static const String docBlockSpansKey = 'spans';
  static const String docBlockAlignKey = 'align';
  static const String docBlockIndentKey = 'indent';
  static const String docBlockCheckedKey = 'checked';
  static const String docBlockImageIdKey = 'imageId';
  static const String docBlockImageWidthKey = 'width';
  static const String docBlockImageHeightKey = 'height';
  static const String docBlockImageMinimizedKey = 'minimized';
  static const String docSpanStartKey = 's';
  static const String docSpanEndKey = 'e';
  static const String docSpanBoldKey = 'b';
  static const String docSpanItalicKey = 'i';
  static const String docSpanUnderlineKey = 'u';
  static const String docSpanStrikethroughKey = 'k';
  static const String docSpanHighlightKey = 'h';
  static const String editorTitleFieldKey = 'editor_title_field';
  static const String editorToolbarKey = 'editor_formatting_toolbar';
  static const String editorPrimaryToolbarKey = 'editor_primary_toolbar';
  static const String editorExpandedToolbarKey = 'editor_expanded_toolbar';
  static const String editorImageToolbarButtonKey =
      'editor_image_toolbar_button';
  static const String editorFormatActiveDotKey = 'editor_format_active_dot';
  static const String imageLightboxKey = 'note_image_lightbox';
  static const String createNoteFabKey = 'create_note_fab';
  static const String textInputHideChannelMethod = 'TextInput.hide';
  static const String zeroPadChar = '0';

  static const String reminderNotificationChannelId = 'keysi_calendar_alarms';
  static const String reminderNotificationChannelName =
      'Calendar Alarms & Reminders';
  static const String reminderNotificationChannelDescription =
      'Scheduled alarm alerts and notifications for calendar events.';
  static const String reminderNotificationDismissActionId = 'dismiss_alarm';
  static const String reminderNotificationDismissLabel = 'Dismiss';
  static const String reminderNotificationAndroidIcon = '@mipmap/launcher_icon';

  static const String settingsHeaderTitle = 'Settings';
  static const String settingsAppearanceSectionLabel = 'APPEARANCE';
  static const String settingsGeneralSectionLabel = 'GENERAL';
  static const String settingsSecuritySectionLabel = 'SECURITY';
  static const String settingsDataSectionLabel = 'DATA & BACKUP';
  static const String settingsAboutSectionLabel = 'ABOUT';

  static const String settingsThemeTitle = 'Theme';
  static const String settingsThemeSubtitle =
      'Choose how Keysi Notes looks on your device';
  static const String themeSystemLabel = 'System';
  static const String themeLightLabel = 'Light';
  static const String themeDarkLabel = 'Dark';

  static const String settingsTimeZoneTitle = 'Time Zone';
  static const String selectTimeZoneTitle = 'Select Time Zone';
  static const String searchTimeZoneHint = 'Search city, region, or UTC offset';
  static const String useDeviceTimeZoneLabel = 'Use Device Time Zone';
  static const String deviceTimeZonePrefix = 'Device';
  static const String noTimeZonesFoundTitle = 'No matching time zones';
  static const String timeZoneUpdatedMessage = 'Time zone updated!';
  static const String timeZoneUpdateErrorMessage =
      'Unable to update time zone. Please try again.';
  static const String utcPrefix = 'UTC';
  static const String utcZeroOffset = 'UTC+00:00';
  static const String timeZoneSlash = '/';
  static const String timeZoneUnderscore = '_';
  static const String spaceChar = ' ';
  static const String plusSign = '+';
  static const String minusSign = '-';

  static const String settingsVaultPinTitle = 'Vault PIN';
  static const String settingsVaultPinSubtitle =
      'Change your 4-digit Secret Vault PIN';
  static const String changePinSheetTitle = 'Edit Vault PIN';
  static const String enterCurrentPinTitle = 'Enter Current PIN';
  static const String enterCurrentPinSubtitle =
      'Verify your current 4-digit PIN to continue';
  static const String enterNewPinTitle = 'Enter New PIN';
  static const String enterNewPinSubtitle =
      'Choose a new 4-digit PIN for your Secret Vault';
  static const String confirmNewPinTitle = 'Confirm New PIN';
  static const String confirmNewPinSubtitle =
      'Re-enter your new 4-digit PIN to confirm';
  static const String pinSameAsCurrentError =
      'New PIN must be different from your current PIN.';
  static const String pinMismatchError = 'PINs do not match. Please try again.';
  static const String startOverAction = 'Start over';
  static const String pinUpdatedMessage = 'Vault PIN updated!';
  static const String pinUpdateErrorMessage =
      'Unable to update PIN. Please try again.';

  static const String settingsCreateBackupTitle = 'Create Backup';
  static const String settingsCreateBackupSubtitle =
      'Export an encrypted backup protected by your Vault PIN';
  static const String settingsRestoreBackupTitle = 'Restore Backup';
  static const String settingsRestoreBackupSubtitle =
      'Replace current data from an encrypted backup file';
  static const String backupSaveDialogTitle = 'Save Keysi Notes Backup';
  static const String backupPickDialogTitle = 'Select Keysi Notes Backup';
  static const String verifyPinForBackupTitle = 'Verify Vault PIN';
  static const String verifyPinForBackupSubtitle =
      'Enter your current 4-digit Vault PIN to encrypt this backup';
  static const String verifyPinForRestoreTitle = 'Verify Vault PIN';
  static const String verifyPinForRestoreSubtitle =
      'Enter your current 4-digit Vault PIN to authorize restoring a backup';
  static const String restoreConfirmTitle = 'Restore Backup?';
  static const String restoreConfirmAction = 'Continue';
  static const String enterBackupPinTitle = 'Enter Backup PIN';
  static const String enterBackupPinSubtitle =
      'Enter the 4-digit Vault PIN used when this backup was created';
  static const String backupInvalidFileError =
      'Invalid backup file. Please choose a valid Keysi Notes backup.';
  static const String backupWrongPinError =
      'Incorrect PIN for this backup. Please try again.';
  static const String backupExportErrorMessage =
      'Unable to create backup. Please try again.';
  static const String backupRestoreErrorMessage =
      'Unable to restore backup. Please try again.';
  static const String backupEmptyFileError =
      'The selected backup file is empty.';
  static const String backupTimestampPattern = 'yyyyMMdd_HHmmss';
  static const String reminderSingular = 'reminder';

  static const String settingsLoadErrorMessage =
      'Unable to load settings. Please try again.';
  static const String settingsThemeSaveErrorMessage =
      'Unable to save theme preference. Please try again.';

  static const String settingsAboutTitle = 'About Keysi Notes';
  static const String settingsAboutFallbackSubtitle = 'App info & details';
  static const String settingsUpdateSectionLabel = 'APP UPDATE';
  static const String settingsCheckForUpdatesTitle = 'Check for Updates';
  static const String settingsCheckForUpdatesSubtitle =
      'Check GitHub Releases for a newer version';
  static const String settingsCheckingForUpdatesSubtitle =
      'Checking for updates...';
  static const String settingsUpToDateSubtitle =
      'You are on the latest version';
  static const String appUpdateAvailableTitle = 'New version is out';
  static const String appUpdateDownloadingTitle = 'Downloading update...';
  static const String appUpdateInstallingTitle = 'Opening installer...';
  static const String appUpdateReadyToInstallTitle = 'Update ready to install';
  static const String appUpdatePermissionRequiredTitle =
      'Install permission required';
  static const String appUpdateErrorTitle = 'Update failed';
  static const String appUpdateAvailableAction = 'Update';
  static const String appUpdateRetryAction = 'Try Again';
  static const String appUpdateInstallAction = 'Install Update';
  static const String appUpdateViewReleaseNotesAction = 'What\'s new';
  static const String appUpdateReleaseNotesTitle = 'What\'s New';
  static const String appUpdatePermissionHelperMessage =
      'Allow Keysi Notes to install updates in Android settings, '
      'then return here to continue.';
  static const String appUpdateReadyHelperMessage =
      'Download complete. Tap below to install the new version.';
  static const String appUpdateInstallingHelperMessage =
      'Follow the Android prompt to finish updating Keysi Notes.';
  static const String appUpdateDownloadingIndeterminateLabel =
      'Downloading installer...';
  static const String appUpdateUpToDateFeedback =
      'Keysi Notes is already up to date.';
  static const String appUpdatePermissionFeedback =
      'Allow installing from this source, then return to Keysi Notes.';
  static const String appUpdateCheckFailedError =
      'Unable to check for updates. Check your connection and try again.';
  static const String appUpdateRateLimitedError =
      'GitHub update check limit reached. Please try again later.';
  static const String appUpdateNoApkAssetError =
      'A new release was found, but its Android installer is not ready yet.';
  static const String appUpdateDownloadFailedError =
      'Unable to download the update. Please try again.';
  static const String appUpdateInvalidDownloadError =
      'The downloaded installer could not be verified. Please try again.';
  static const String appUpdateInstallFailedError =
      'Unable to open the Android installer. Please try again.';
  static const String appUpdateUnsupportedPlatformError =
      'In-app APK updates are only supported on Android devices.';
  static const String appUpdateSidebarBadgeLabel = 'New';
  static const String kilobyteUnit = 'KB';
  static const String megabyteUnit = 'MB';
  static const String percentSymbol = '%';
  static const String versionTagPrefix = 'v';
  static const String aboutHeaderTitle = 'About';
  static const String versionPrefix = 'Version';
  static const String aboutPortfolioUrl = 'ninogreggregorio.com';
  static const String aboutPortfolioHref = 'https://ninogreggregorio.com';
  static const String aboutPortfolioLaunchErrorMessage =
      'Unable to open link in browser.';
  static const String aboutHeroImageSemantics =
      'Mofusand cat wearing glasses coding on a laptop with a hamster friend';
  static const String aboutFooterImageSemantics =
      'Four Mofusand cats clasping their paws together';
  static const String aboutMessageParagraph =
      'Keysi Notes is developed and maintained by Greg, built only for his '
      'baby love, Kath (Keysi). He built this app with love just for her so '
      'she always has a cozy personal space that stores her notes, events, '
      'and lists, crafted to keep all her favorite thoughts, plans, and '
      'reminders close by.';
  static const String aboutSignOffMessage = 'We love you <3';
  static const String aboutSignOffMessageBy = '- Mofusand & Greg';

  static const String settingsTimeZoneTileKey = 'settings_timezone_tile';
  static const String settingsPinTileKey = 'settings_pin_tile';
  static const String settingsCreateBackupTileKey =
      'settings_create_backup_tile';
  static const String settingsRestoreBackupTileKey =
      'settings_restore_backup_tile';
  static const String settingsAboutTileKey = 'settings_about_tile';
  static const String settingsCheckUpdatesTileKey =
      'settings_check_updates_tile';
  static const String settingsUpdateBannerKey = 'settings_update_banner';
  static const String settingsUpdateActionButtonKey =
      'settings_update_action_button';
  static const String settingsUpdateCancelButtonKey =
      'settings_update_cancel_button';
  static const String settingsUpdateProgressBarKey =
      'settings_update_progress_bar';
  static const String settingsUpdateReleaseNotesButtonKey =
      'settings_update_release_notes_button';
  static const String sidebarSettingsUpdateBadgeKey =
      'sidebar_settings_update_badge';
  static const String aboutPortfolioButtonKey = 'about_portfolio_button';
  static const String aboutVersionTextKey = 'about_version_text';
  static const String settingsThemeSystemKey = 'settings_theme_system';
  static const String settingsThemeLightKey = 'settings_theme_light';
  static const String settingsThemeDarkKey = 'settings_theme_dark';
  static const String timeZoneSearchFieldKey = 'timezone_search_field';
  static const String timeZoneDeviceOptionKey = 'timezone_device_option';
  static const String restoreConfirmButtonKey = 'restore_confirm_button';
  static const String changePinStartOverKey = 'change_pin_start_over';

  static String selectedCountLabel(int count) => '$count selected';
  static String extraImagesBadgeLabel(int count) => '+$count';
  static String minutesAgoLabel(int minutes) => '$minutes min ago';
  static String inDaysLabel(int days) => 'In $days days';
  static String daysAgoLabel(int days) => '$days days ago';
  static String noPrivateNotesMatchMessage(String query) =>
      'No private notes match "$query"';
  static String errorPrefix(String message) => 'Error: $message';
  static String failedMoveNoteMessage(Object error) =>
      'Failed to move note: $error';
  static String attemptsRemainingOnlyMessage(int remaining) =>
      '$remaining ${remaining == 1 ? 'attempt' : 'attempts'} remaining.';
  static String attemptsRemainingMessage(int remaining) =>
      '$invalidPinMessage ${attemptsRemainingOnlyMessage(remaining)}';
  static String timeoutRemainingMessage(String message, int seconds) =>
      '$message Try again in $seconds seconds.';
  static String alertBeforeLabel(int value, String unitLabel) =>
      '$value $unitLabel before';
  static String deleteCountdownLabel(String baseLabel, int countdown) =>
      '$baseLabel ($countdown)';
  static String deleteConfirmationTitle(String pluralizedTarget) =>
      'Delete $pluralizedTarget?';
  static String deleteReminderMessage(String title) =>
      'Delete "$title"? $permanentDeleteWarning';
  static String pinProgressSemantics(int entered, int total) =>
      '$entered of $total PIN digits entered';
  static String reminderNotificationBody(
    String scheduleLabel,
    String alertLabel,
  ) => '$scheduleLabel$relativeDateSeparator$alertLabel';
  static String timeZoneWithOffset(String timeZone, String offset) =>
      '$timeZone ($offset)';
  static String deviceTimeZoneSummary(String timeZone, String offset) =>
      '$deviceTimeZonePrefix$relativeDateSeparator$timeZone ($offset)';
  static String backupCreatedMessage(String fileName) =>
      'Backup saved: $fileName';
  static String restoreConfirmMessage(String fileName) =>
      'Restoring "$fileName" will permanently replace all current notes, '
      'private vault items, folders, reminders, and settings.';
  static String backupRestoredMessage({
    required String notesLabel,
    required String foldersLabel,
    required String remindersLabel,
  }) => 'Backup restored! $notesLabel, $foldersLabel, $remindersLabel.';
  static String appVersionShortLabel(String version) =>
      version.isEmpty ? '' : '$versionPrefix $version';
  static String appVersionFullLabel(String version, String buildNumber) {
    if (version.isEmpty) {
      return '';
    }
    if (buildNumber.isEmpty) {
      return appVersionShortLabel(version);
    }
    return '$versionPrefix $version ($buildNumber)';
  }

  static String appUpdateVersionTag(String version) =>
      version.isEmpty ? '' : '$versionTagPrefix$version';

  static String appUpdateAvailableFeedback(String version) =>
      'New version $version is available!';

  static String appUpdateAvailableSubtitle({
    required String latestVersion,
    required String currentVersion,
  }) {
    if (currentVersion.isEmpty) {
      return 'Version $latestVersion is ready to download.';
    }
    return 'Version $latestVersion is ready to download '
        '(current: $currentVersion).';
  }

  static String appUpdateUpToDateWithVersion(String version) => version.isEmpty
      ? settingsUpToDateSubtitle
      : 'Up to date ($versionTagPrefix$version)';

  static String appUpdateDownloadProgressLabel({
    required int percent,
    required String receivedLabel,
    required String totalLabel,
  }) =>
      '$percent$percentSymbol$relativeDateSeparator$receivedLabel / $totalLabel';

  static String appUpdateDownloadReceivedOnlyLabel(String receivedLabel) =>
      'Downloaded $receivedLabel';

  static String appUpdateSizeLabel(int bytes) {
    if (bytes >= AppDimensions.bytesPerMegabyte) {
      final double megabytes = bytes / AppDimensions.bytesPerMegabyte;
      return '${megabytes.toStringAsFixed(1)} $megabyteUnit';
    }
    final double kilobytes = bytes / AppDimensions.bytesPerKilobyte;
    return '${kilobytes.toStringAsFixed(0)} $kilobyteUnit';
  }
}
