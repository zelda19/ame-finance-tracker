class Bill {
  const Bill._(this.id, this.title, this.amountCentavos, this.dueDate);

  factory Bill.draft(String title, String pesos, String dueDate) {
    if (title.trim().isEmpty) {
      throw const FormatException('Enter a bill title.');
    }
    validateDate(dueDate);
    return Bill._(null, title.trim(), parsePesos(pesos), dueDate);
  }

  factory Bill.fromRow(Map<String, Object?> row) {
    final title = row['title'] as String;
    final amount = row['amount_centavos'] as int?;
    final date = row['due_date'] as String;
    if (title.trim().isEmpty || (amount != null && amount <= 0)) {
      throw const FormatException('Invalid saved bill.');
    }
    validateDate(date);
    return Bill._(row['id'] as int, title, amount, date);
  }

  final int? id;
  final String title;
  final int? amountCentavos;
  final String dueDate;
}

void validateDate(String text) {
  if (RegExp(r'^[0-9]{4}-[0-9]{2}-[0-9]{2}$').hasMatch(text)) {
    final year = int.parse(text.substring(0, 4));
    final month = int.parse(text.substring(5, 7));
    final day = int.parse(text.substring(8, 10));
    final date = DateTime.utc(year, month, day);
    if (year >= 1 &&
        date.year == year &&
        date.month == month &&
        date.day == day) {
      return;
    }
  }
  throw const FormatException('Choose a real due date (years 0001–9999).');
}

int parsePesos(String input) {
  final text = input.trim();
  if (!RegExp(r'^[0-9]+(?:\.[0-9]{1,2})?$').hasMatch(text)) {
    throw const FormatException(
      'Enter a positive peso amount, up to 2 decimals, without commas.',
    );
  }
  final parts = text.split('.');
  final centavos =
      BigInt.parse(parts[0]) * BigInt.from(100) +
      BigInt.parse(parts.length == 1 ? '0' : parts[1].padRight(2, '0'));
  if (centavos <= BigInt.zero ||
      centavos > BigInt.parse('9223372036854775807')) {
    throw const FormatException(
      'Amount must be between ₱0.01 and ₱92,233,720,368,547,758.07.',
    );
  }
  return centavos.toInt();
}
