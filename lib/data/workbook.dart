import 'dart:io';

import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/log_entry.dart';

List<int> encodeWorkbook(List<LogEntry> entries) {
  final workbook = Excel.createExcel();
  workbook.rename('Sheet1', 'Fuel');
  final fuel = workbook['Fuel'];
  final service = workbook['Service'];
  final odometer = workbook['Odometer'];

  void header(Sheet sheet, List<String> columns) {
    sheet.appendRow(columns.map(TextCellValue.new).toList());
    for (var i = 0; i < columns.length; i++) {
      sheet.setColumnWidth(i, columns[i] == 'Notes' ? 42 : 22);
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0))
          .cellStyle = CellStyle(
        bold: true,
      );
    }
  }

  header(fuel, [
    'Date',
    'Odometer (km)',
    'Fuel type',
    'Liters',
    'Total (MDL)',
    'Price/L (MDL)',
    'Notes',
  ]);
  header(service, [
    'Date',
    'Odometer (km)',
    'Service type',
    'Cost (MDL)',
    'Notes',
  ]);
  header(odometer, ['Date', 'Odometer (km)', 'Notes']);

  for (final entry in entries) {
    final date = DateCellValue(
      year: entry.date.year,
      month: entry.date.month,
      day: entry.date.day,
    );
    final km = IntCellValue(entry.odometer);
    final notes = TextCellValue(entry.details);
    switch (entry.kind) {
      case EntryKind.fuel:
        fuel.appendRow([
          date,
          km,
          TextCellValue(entry.category),
          DoubleCellValue(entry.liters!),
          DoubleCellValue(entry.cost!),
          DoubleCellValue(entry.pricePerLiter!),
          notes,
        ]);
      case EntryKind.service:
        service.appendRow([
          date,
          km,
          TextCellValue(entry.category),
          DoubleCellValue(entry.cost!),
          notes,
        ]);
      case EntryKind.odometer:
        odometer.appendRow([date, km, notes]);
    }
  }
  return workbook.encode()!;
}

Future<File> exportWorkbook(List<LogEntry> entries) async {
  final directory = await getTemporaryDirectory();
  final date = DateTime.now().toIso8601String().split('T').first;
  return File('${directory.path}/car-service-$date.xlsx')
      .writeAsBytes(encodeWorkbook(entries), flush: true);
}
