import 'bill.dart';

class Payment {
  const Payment._(
    this.id,
    this.billId,
    this.amountCentavos,
    this.paidDate,
    this.reversed,
  );

  factory Payment.draft(int billId, String pesos, String date, String today) {
    validateDate(date);
    validateDate(today);
    if (date.compareTo(today) > 0) {
      throw const FormatException('Choose a payment date today or earlier.');
    }
    return Payment._(null, billId, parsePesos(pesos), date, false);
  }

  factory Payment.fromRow(Map<String, Object?> row) {
    final date = row['paid_date'] as String;
    validateDate(date);
    final amount = row['amount_centavos'] as int;
    final reversed = row['reversed'] as int;
    if (amount <= 0 || (reversed != 0 && reversed != 1)) {
      throw const FormatException('Invalid saved payment.');
    }
    return Payment._(
      row['id'] as int,
      row['bill_id'] as int,
      amount,
      date,
      reversed == 1,
    );
  }

  final int? id;
  final int billId;
  final int amountCentavos;
  final String paidDate;
  final bool reversed;
}
