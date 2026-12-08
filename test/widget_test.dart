import 'package:car_service_log/data/workbook.dart';
import 'package:car_service_log/domain/log_entry.dart';
import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('exports each entry type with dates and numeric values', () {
    final date = DateTime(2026, 12, 8);
    final workbook = Excel.decodeBytes(
      encodeWorkbook([
        LogEntry(
          id: '1',
          kind: EntryKind.fuel,
          date: date,
          odometer: 140000,
          category: 'Petrol 95',
          details: 'Test station',
          cost: 750,
          liters: 30,
        ),
        LogEntry(
          id: '2',
          kind: EntryKind.service,
          date: date,
          odometer: 140000,
          category: 'Engine oil',
          details: 'Oil and filter',
          cost: 550,
        ),
        LogEntry(
          id: '3',
          kind: EntryKind.odometer,
          date: date,
          odometer: 140100,
          category: '',
          details: 'Dashboard reading',
        ),
      ]),
    );
    expect(
      workbook.tables.keys,
      unorderedEquals(['Fuel', 'Service', 'Odometer']),
    );
    expect(workbook['Fuel'].rows[1][0]?.value, isA<DateCellValue>());
    expect(num.parse(workbook['Fuel'].rows[1][5]!.value.toString()), 25);
    expect(workbook['Service'].rows[1][4]?.value.toString(), 'Oil and filter');
    expect(workbook['Odometer'].rows[1][1]?.value.toString(), '140100');
  });
}
