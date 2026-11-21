import 'package:ame_tracker/bill_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('invalid bill inputs leave reopened storage empty', (
    tester,
  ) async {
    final name =
        'fictional_invalid_${DateTime.now().microsecondsSinceEpoch}.db';
    var store = await BillStore.open(filename: name);
    try {
      for (final draft in [
        (' ', '850', '2026-11-22'),
        ('Fictional', '0', '2026-11-22'),
        ('Fictional', '850.001', '2026-11-22'),
        ('Fictional', '92233720368547758.08', '2026-11-22'),
        ('Fictional', '850', '2026-02-29'),
      ]) {
        await expectLater(
          store.addBill(title: draft.$1, pesos: draft.$2, dueDate: draft.$3),
          throwsFormatException,
        );
      }
      await store.close();
      store = await BillStore.open(filename: name);
      expect(await store.listBills(), isEmpty);
    } finally {
      await store.close();
    }
  });

  testWidgets('one fictional bill survives closing and reopening SQLite', (
    tester,
  ) async {
    final name = 'fictional_3b_${DateTime.now().microsecondsSinceEpoch}.db';
    var store = await BillStore.open(filename: name);
    try {
      expect(await store.listBills(), isEmpty);
      final saved = await store.addBill(
        title: ' Fictional electricity ',
        pesos: '850',
        dueDate: '2026-11-22',
      );
      await store.close();
      store = await BillStore.open(filename: name);
      final bills = await store.listBills();
      expect(bills, hasLength(1));
      expect(bills.single.id, saved.id);
      expect(bills.single.title, 'Fictional electricity');
      expect(bills.single.amountCentavos, 85000);
      expect(bills.single.dueDate, '2026-11-22');
      expect((await store.getBill(saved.id!)).amountCentavos, 85000);
    } finally {
      await store.close();
    }
  });
}
