import 'dart:convert';

import 'package:flutter_application_peliculas202601/models/qr_read_record.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QrHistoryService {
  static const String _readsKey = 'qr_reads_history_v1';

  Future<List<QrReadRecord>> getAllReads() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_readsKey);
    if (raw == null || raw.trim().isEmpty) return <QrReadRecord>[];

    final decoded = jsonDecode(raw);
    if (decoded is! List) return <QrReadRecord>[];

    final records = <QrReadRecord>[];
    for (final item in decoded) {
      if (item is! Map) continue;

      try {
        records.add(QrReadRecord.fromMap(Map<String, dynamic>.from(item)));
      } catch (_) {
        continue;
      }
    }

    records.sort((a, b) {
      final readA = a.readAtDate;
      final readB = b.readAtDate;
      if (readA == null && readB == null) return 0;
      if (readA == null) return 1;
      if (readB == null) return -1;
      return readB.compareTo(readA);
    });

    return records;
  }

  Future<void> addRead(QrReadRecord record) async {
    final records = await getAllReads();
    records.insert(0, record);
    await _saveAll(records);
  }

  Future<void> clearAllReads() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_readsKey);
  }

  Future<void> _saveAll(List<QrReadRecord> records) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(records.map((record) => record.toMap()).toList());
    await prefs.setString(_readsKey, raw);
  }
}
