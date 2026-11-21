import 'package:ame_tracker/main.dart';
import 'package:ame_tracker/bill_store.dart';
import 'package:ame_tracker/screens/add_bill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('empty Home → invalid draft → save once → details → reopen', (
    tester,
  ) async {
    final name = 'fictional_flow_${DateTime.now().microsecondsSinceEpoch}.db';
    await tester.pumpWidget(MainApp(databaseName: name));
    await tester.pumpAndSettle();
    expect(find.text('Sample electricity'), findsNothing);
    await tester.tap(find.byTooltip('Add a bill or loan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bill'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Title'),
      'Fictional ₱850 bill',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Amount (₱)'), '0');
    await tester.tap(find.text('Choose due date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save bill'));
    await tester.tap(find.text('Save bill'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Amount must be between'), findsOneWidget);
    expect(find.text('Fictional ₱850 bill'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Amount (₱)'), '850');
    await tester.ensureVisible(find.text('Save bill'));
    await tester.tap(find.text('Save bill'));
    await tester.tap(find.text('Save bill'));
    await tester.pumpAndSettle();
    expect(find.text('Bill details'), findsOneWidget);
    expect(find.text('₱850.00'), findsOneWidget);
    expect(find.text('No payments recorded.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await tester.pumpWidget(MainApp(databaseName: name));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Fictional ₱850 bill'));
    expect(find.text('Fictional ₱850 bill'), findsOneWidget);
    await tester.tap(find.text('Fictional ₱850 bill'));
    await tester.pumpAndSettle();
    expect(find.text('₱850.00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('failed native save retains the draft and writes nothing', (
    tester,
  ) async {
    final name =
        'fictional_failure_${DateTime.now().microsecondsSinceEpoch}.db';
    final store = await BillStore.open(filename: name);
    await store.close();
    await tester.pumpWidget(MaterialApp(home: AddBill(store: store)));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Title'),
      'Fictional failed bill',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Amount (₱)'), '850');
    await tester.tap(find.text('Choose due date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save bill'));
    await tester.tap(find.text('Save bill'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not save the bill'), findsOneWidget);
    expect(find.text('Fictional failed bill'), findsOneWidget);
    expect(find.text('850'), findsOneWidget);
    final reopened = await BillStore.open(filename: name);
    try {
      expect(await reopened.listBills(), isEmpty);
    } finally {
      await reopened.close();
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('unavailable storage is an error, not an empty Home', (
    tester,
  ) async {
    final name =
        'fictional_blocked_${DateTime.now().microsecondsSinceEpoch}.db';
    final store = await BillStore.open(filename: name);
    await store.close();
    await tester.pumpWidget(MainApp(databaseName: '$name/unavailable.db'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not open saved bills'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.textContaining('No active bills yet'), findsNothing);
  });
}
