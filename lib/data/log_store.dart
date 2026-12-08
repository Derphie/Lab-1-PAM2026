import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../domain/log_entry.dart';

class LogStore {
  Future<File> _file() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/car-log.json');
  }

  Future<List<LogEntry>> load() async {
    final file = await _file();
    if (!await file.exists()) return [];
    final records = jsonDecode(await file.readAsString()) as List<dynamic>;
    return records.map((raw) {
      final row = raw as Map<String, dynamic>;
      return LogEntry(
        id: row['id'] as String,
        kind: EntryKind.values.byName(row['kind'] as String),
        date: DateTime.parse(row['date'] as String),
        odometer: row['odometer'] as int,
        category: row['category'] as String,
        details: row['details'] as String,
        cost: (row['cost'] as num?)?.toDouble(),
        liters: (row['liters'] as num?)?.toDouble(),
      );
    }).toList();
  }

  Future<void> save(List<LogEntry> entries) async {
    final file = await _file();
    final pending = File('${file.path}.tmp');
    final rows = entries
        .map(
          (entry) => {
            'id': entry.id,
            'kind': entry.kind.name,
            'date': entry.date.toIso8601String(),
            'odometer': entry.odometer,
            'category': entry.category,
            'details': entry.details,
            'cost': entry.cost,
            'liters': entry.liters,
          },
        )
        .toList();
    await pending.writeAsString(jsonEncode(rows), flush: true);
    await pending.rename(file.path);
  }
}
