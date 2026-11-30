import 'package:sqflite/sqflite.dart';

import 'bill.dart';
import 'balance.dart';
import 'payment.dart';

class BillStore {
  BillStore._(this._database);

  final Database _database;

  static Future<BillStore> open({String filename = 'ame_tracker.db'}) async {
    final directory = await getDatabasesPath();
    final database = await openDatabase(
      '$directory/$filename',
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE bills (
            id INTEGER PRIMARY KEY,
            title TEXT NOT NULL CHECK (length(trim(title)) > 0),
            amount_centavos INTEGER CHECK (
              amount_centavos IS NULL OR
              (typeof(amount_centavos) = 'integer' AND amount_centavos > 0)
            ),
            due_date TEXT NOT NULL CHECK (
              length(due_date) = 10 AND
              due_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
            )
          )
        ''');
        await db.execute('''
          CREATE TABLE payments (
            id INTEGER PRIMARY KEY,
            bill_id INTEGER NOT NULL REFERENCES bills(id) ON DELETE RESTRICT,
            amount_centavos INTEGER NOT NULL CHECK (
              typeof(amount_centavos) = 'integer' AND amount_centavos > 0
            ),
            paid_date TEXT NOT NULL CHECK (
              length(paid_date) = 10 AND
              paid_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
            ),
            reversed INTEGER NOT NULL DEFAULT 0 CHECK (reversed IN (0, 1))
          )
        ''');
        await db.execute('''
          CREATE TABLE record_changes (
            id INTEGER PRIMARY KEY,
            bill_id INTEGER NOT NULL REFERENCES bills(id) ON DELETE RESTRICT,
            payment_id INTEGER REFERENCES payments(id) ON DELETE RESTRICT,
            action TEXT NOT NULL CHECK (
              action IN ('edit_bill', 'edit_payment', 'reverse_payment', 'restore_payment')
            ),
            before_json TEXT NOT NULL,
            after_json TEXT NOT NULL,
            recorded_at TEXT NOT NULL,
            CHECK (
              (action = 'edit_bill' AND payment_id IS NULL) OR
              (action <> 'edit_bill' AND payment_id IS NOT NULL)
            )
          )
        ''');
        await db.execute('CREATE INDEX bills_due ON bills(due_date, id)');
        await db.execute(
          'CREATE INDEX payments_history ON payments(bill_id, paid_date, id)',
        );
        await db.execute(
          'CREATE INDEX changes_history ON record_changes(bill_id, id)',
        );
      },
    );
    return BillStore._(database);
  }

  Future<Bill> addBill({
    required String title,
    required String pesos,
    required String dueDate,
  }) async {
    final draft = Bill.draft(title, pesos, dueDate);
    return _database.transaction((txn) async {
      final id = await txn.insert('bills', {
        'title': draft.title,
        'amount_centavos': draft.amountCentavos,
        'due_date': draft.dueDate,
      });
      final rows = await txn.query('bills', where: 'id = ?', whereArgs: [id]);
      return Bill.fromRow(rows.single);
    });
  }

  Future<List<Bill>> listBills() async {
    final rows = await _database.query('bills', orderBy: 'due_date, id');
    return rows.map(Bill.fromRow).toList();
  }

  Future<Bill> getBill(int id) async {
    final rows = await _database.query(
      'bills',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (rows.isEmpty) throw StateError('Bill not found.');
    return Bill.fromRow(rows.single);
  }

  Future<Payment> recordPayment({
    required int billId,
    required String pesos,
    required String paidDate,
  }) => _database.transaction((txn) async {
    final bills = await txn.query(
      'bills',
      where: 'id = ?',
      whereArgs: [billId],
    );
    if (bills.isEmpty) throw StateError('Bill not found.');
    if (Bill.fromRow(bills.single).amountCentavos == null) {
      throw const FormatException(
        'Enter the bill amount before recording a payment.',
      );
    }
    // Check phone-local today inside the transaction, not just at review time.
    final draft = Payment.draft(
      billId,
      pesos,
      paidDate,
      calendarDate(DateTime.now()),
    );
    final id = await txn.insert('payments', {
      'bill_id': billId,
      'amount_centavos': draft.amountCentavos,
      'paid_date': draft.paidDate,
    });
    final rows = await txn.query('payments', where: 'id = ?', whereArgs: [id]);
    return Payment.fromRow(rows.single);
  });

  Future<BillBalance> getBalance(int id) => _database.transaction((txn) async {
    final bills = await txn.query('bills', where: 'id = ?', whereArgs: [id]);
    if (bills.isEmpty) throw StateError('Bill not found.');
    final payments = await txn.query(
      'payments',
      where: 'bill_id = ?',
      whereArgs: [id],
      orderBy: 'paid_date DESC, id DESC',
    );
    return BillBalance(
      Bill.fromRow(bills.single),
      payments.map(Payment.fromRow).toList(),
    );
  });

  Future<List<BillBalance>> listBalances() =>
      _database.transaction((txn) async {
        final bills = await txn.query('bills', orderBy: 'due_date, id');
        final payments = await txn.query(
          'payments',
          orderBy: 'paid_date DESC, id DESC',
        );
        final grouped = <int, List<Payment>>{};
        for (final row in payments) {
          final payment = Payment.fromRow(row);
          grouped.putIfAbsent(payment.billId, () => []).add(payment);
        }
        return bills.map((row) {
          final bill = Bill.fromRow(row);
          return BillBalance(bill, grouped[bill.id] ?? []);
        }).toList();
      });

  Future<void> close() => _database.close();
}
