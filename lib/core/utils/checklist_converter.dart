import 'dart:convert';

import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/features/notes/domain/entities/checklist_item.dart';

class ChecklistConverter {
  ChecklistConverter._();

  static final Map<String, List<ChecklistItem>> _decodeCache =
      <String, List<ChecklistItem>>{};

  static List<ChecklistItem> decode(String json) {
    if (json.trim().isEmpty) {
      return const <ChecklistItem>[];
    }

    final List<ChecklistItem>? cached = _decodeCache[json];
    if (cached != null) {
      return cached;
    }

    try {
      final List<dynamic> decoded = jsonDecode(json) as List<dynamic>;
      final List<ChecklistItem> items = List<ChecklistItem>.unmodifiable(
        decoded.map(
          (dynamic e) => ChecklistItem.fromJson(e as Map<String, dynamic>),
        ),
      );

      if (_decodeCache.length >= AppDimensions.checklistCacheMaxEntries) {
        _decodeCache.remove(_decodeCache.keys.first);
      }
      _decodeCache[json] = items;
      return items;
    } catch (_) {
      return const <ChecklistItem>[];
    }
  }

  static String encode(List<ChecklistItem> items) {
    return jsonEncode(items.map((ChecklistItem e) => e.toJson()).toList());
  }
}
