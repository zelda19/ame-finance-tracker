import 'bill.dart';
import 'payment.dart';

BigInt remainingCentavos(int amount, Iterable<int> payments) {
  final paid = payments.fold(
    BigInt.zero,
    (sum, value) => sum + BigInt.from(value),
  );
  final remaining = BigInt.from(amount) - paid;
  return remaining < BigInt.zero ? BigInt.zero : remaining;
}

class BillBalance {
  BillBalance(this.bill, this.payments);

  final Bill bill;
  final List<Payment> payments;
  String group(String today) {
    if (remaining == BigInt.zero) return 'Paid';
    if (bill.dueDate.compareTo(today) < 0) return 'Overdue';
    if (isUpcoming(bill.dueDate, today)) return 'Upcoming';
    return bill.dueDate.substring(0, 7) == today.substring(0, 7)
        ? 'Later this month'
        : 'Later';
  }

  String status(String today) {
    if (remaining == null) return 'Amount pending';
    if (remaining == BigInt.zero) return 'Paid';
    if (group(today) == 'Overdue') return 'Overdue';
    return paid > BigInt.zero ? 'Partially paid' : 'Unpaid';
  }

  Iterable<int> get activePayments => payments
      .where((payment) => !payment.reversed)
      .map((payment) => payment.amountCentavos);
  BigInt get paid => activePayments.fold(
    BigInt.zero,
    (sum, value) => sum + BigInt.from(value),
  );
  BigInt? get remaining => bill.amountCentavos == null
      ? null
      : remainingCentavos(bill.amountCentavos!, activePayments);
  BigInt get overpayment {
    if (bill.amountCentavos == null) return BigInt.zero;
    final extra = paid - BigInt.from(bill.amountCentavos!);
    return extra > BigInt.zero ? extra : BigInt.zero;
  }
}

String calendarDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

bool isUpcoming(String due, String today) {
  validateDate(due);
  validateDate(today);
  final days = DateTime.parse('${due}T00:00:00Z')
      .difference(DateTime.parse('${today}T00:00:00Z'))
      .inDays;
  return days >= 0 && days <= 6;
}

class MonthlyBalance {
  MonthlyBalance(Iterable<BillBalance> records, String today)
    : records = records
          .where(
            (record) =>
                record.bill.dueDate.substring(0, 7) == today.substring(0, 7),
          )
          .toList();

  final List<BillBalance> records;
  BigInt get remaining =>
      records.fold(BigInt.zero, (sum, r) => sum + (r.remaining ?? BigInt.zero));
  BigInt get total => records.fold(
    BigInt.zero,
    (sum, r) => sum + BigInt.from(r.bill.amountCentavos ?? 0),
  );
  int get pending => records.where((r) => r.remaining == null).length;
  double? get progress => total == BigInt.zero
      ? null
      : ((total - remaining).toDouble() / total.toDouble()).clamp(0, 1);
}

String formatPesos(BigInt value) {
  final whole = (value ~/ BigInt.from(100)).toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (match) => '${match[1]},',
  );
  return '₱$whole.${(value % BigInt.from(100)).toString().padLeft(2, '0')}';
}
