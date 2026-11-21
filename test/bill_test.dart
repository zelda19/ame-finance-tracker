import 'package:ame_tracker/bill.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('bill draft trims titles and accepts only real calendar dates', () {
    final bill = Bill.draft(' Fictional electricity ', '850', '2026-11-22');
    expect(bill.title, 'Fictional electricity');
    expect(bill.amountCentavos, 85000);
    expect(bill.dueDate, '2026-11-22');
    expect(Bill.draft('Leap', '1', '2024-02-29').dueDate, '2024-02-29');
    expect(Bill.draft('First', '1', '0001-01-01').dueDate, '0001-01-01');
    expect(Bill.draft('Last', '1', '9999-12-31').dueDate, '9999-12-31');
    expect(() => Bill.draft('  ', '850', '2026-11-22'), throwsFormatException);
    for (final date in [
      '2026-02-29',
      '2026-04-31',
      '2026-13-01',
      '0000-01-01',
      '2026-11-00',
      '2026-1-01',
      '2026-11-22T00:00:00Z',
    ]) {
      expect(
        () => Bill.draft('Bill', '850', date),
        throwsFormatException,
        reason: date,
      );
    }
  });

  test('peso input becomes exact positive signed-64-bit centavos', () {
    expect(parsePesos('850'), 85000);
    expect(parsePesos('0.01'), 1);
    expect(parsePesos('12.3'), 1230);
    expect(parsePesos('92233720368547758.07'), 9223372036854775807);
    for (final input in [
      '',
      '0',
      '-1',
      '1,000',
      '1.001',
      'NaN',
      '1e2',
      '92233720368547758.08',
      '184467440737095516.16',
    ]) {
      expect(() => parsePesos(input), throwsFormatException, reason: input);
    }
  });
}
