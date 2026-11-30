import 'package:ame_tracker/balance.dart';
import 'package:ame_tracker/bill.dart';
import 'package:ame_tracker/payment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('payments accept today or past dates and reject invalid input', () {
    expect(
      Payment.draft(1, '300', '2026-11-21', '2026-11-21').amountCentavos,
      30000,
    );
    for (final date in [
      '2026-11-22',
      '2026-02-29',
      '2026-13-01',
      '2026-1-01',
    ]) {
      expect(
        () => Payment.draft(1, '300', date, '2026-11-21'),
        throwsFormatException,
      );
    }
    for (final amount in ['0', '-1', '1.001', '92233720368547758.08']) {
      expect(
        () => Payment.draft(1, amount, '2026-11-20', '2026-11-21'),
        throwsFormatException,
      );
    }
    expect(
      formatPesos(BigInt.parse('18446744073709551614')),
      '₱184,467,440,737,095,516.14',
    );
  });
  test('calendar groups and monthly totals use local calendar dates', () {
    final records = [
      for (final date in [
        '2026-10-31',
        '2026-11-21',
        '2026-11-27',
        '2026-11-28',
        '2026-12-01',
      ])
        BillBalance(Bill.draft(date, '92233720368547758.07', date), []),
      BillBalance(
        Bill.fromRow({
          'id': 9,
          'title': 'Pending',
          'amount_centavos': null,
          'due_date': '2026-11-22',
        }),
        [],
      ),
    ];
    expect(records.map((r) => r.group('2026-11-21')), [
      'Overdue',
      'Upcoming',
      'Upcoming',
      'Later this month',
      'Later',
      'Upcoming',
    ]);
    final month = MonthlyBalance(records, '2026-11-21');
    expect(month.remaining, BigInt.parse('27670116110564327421'));
    expect(month.pending, 1);
    expect(month.progress, 0);
    expect(
      BillBalance(Bill.draft('Paid', '1', '2026-10-31'), [
        Payment.draft(1, '2', '2026-10-31', '2026-11-21'),
      ]).group('2026-11-21'),
      'Paid',
    );
    expect(calendarDate(DateTime(2026, 11, 21, 23, 59)), '2026-11-21');
    expect(isUpcoming('2027-01-03', '2026-12-28'), isTrue);
    expect(isUpcoming('2027-01-04', '2026-12-28'), isFalse);
    expect(isUpcoming('9999-12-31', '9999-12-31'), isTrue);
  });
  test('850 less 300 leaves 550 without floating point money', () {
    expect(remainingCentavos(85000, [30000]), BigInt.from(55000));
  });
  test(
    'large payments stay on their bill and reversed payments do not count',
    () {
      final record = BillBalance(Bill.draft('First', '850', '2026-11-22'), [
        Payment.draft(1, '92233720368547758.07', '2026-11-20', '2026-11-21'),
        Payment.draft(1, '92233720368547758.07', '2026-11-21', '2026-11-21'),
      ]);
      expect(record.paid, BigInt.parse('18446744073709551614'));
      expect(record.remaining, BigInt.zero);
      expect(record.overpayment, BigInt.parse('18446744073709466614'));
      expect(
        BillBalance(Bill.draft('Other', '100', '2026-11-22'), []).remaining,
        BigInt.from(10000),
      );
      final reversed = Payment.fromRow({
        'id': 1,
        'bill_id': 1,
        'amount_centavos': 30000,
        'paid_date': '2026-11-20',
        'reversed': 1,
      });
      expect(
        BillBalance(record.bill, [reversed]).remaining,
        BigInt.from(85000),
      );
      final unknown = Bill.fromRow({
        'id': 2,
        'title': 'Pending',
        'amount_centavos': null,
        'due_date': '2026-11-22',
      });
      expect(BillBalance(unknown, []).remaining, isNull);
    },
  );
}
