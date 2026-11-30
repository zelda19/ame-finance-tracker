import 'package:ame_tracker/theme.dart';
import 'package:ame_tracker/preview_data.dart';
import 'package:ame_tracker/balance.dart';
import 'package:ame_tracker/bill.dart';
import 'package:ame_tracker/payment.dart';
import 'package:ame_tracker/screens/add_bill.dart' show billPresentation;
import 'package:ame_tracker/screens/home_preview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'saved Home uses calculated totals and calendar filters, not fixtures',
    (tester) async {
      final records = [
        BillBalance(Bill.draft('Old overdue', '600', '2026-10-20'), []),
        BillBalance(Bill.draft('Today paid', '400', '2026-11-21'), [
          Payment.draft(2, '500', '2026-11-21', '2026-11-21'),
        ]),
        BillBalance(Bill.draft('Day six', '850', '2026-11-27'), [
          Payment.draft(3, '300', '2026-11-21', '2026-11-21'),
        ]),
        BillBalance(Bill.draft('Day seven', '800', '2026-11-28'), []),
      ];
      await tester.pumpWidget(
        MaterialApp(
          theme: appTheme,
          home: HomePreview(
            persisted: true,
            today: '2026-11-21',
            monthly: MonthlyBalance(records, '2026-11-21'),
            bills: records
                .map((record) => billPresentation(record, '2026-11-21'))
                .toList(),
          ),
        ),
      );
      expect(find.text('₱1,350.00'), findsOneWidget);
      expect(find.text('Today paid'), findsNothing);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Upcoming'));
      await tester.pumpAndSettle();
      expect(find.text('Day six'), findsOneWidget);
      expect(find.text('Old overdue'), findsNothing);
      expect(find.text('Day seven'), findsNothing);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Overdue'));
      await tester.pumpAndSettle();
      expect(find.text('Old overdue'), findsOneWidget);
      expect(find.text('Day six'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  Future<void> scrollTo(
    WidgetTester tester,
    Finder target, {
    double delta = 200,
  }) => tester.scrollUntilVisible(
    target,
    delta,
    scrollable: find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    ),
  );

  Future<void> open(WidgetTester tester, {double scale = 1}) async {
    tester.view.reset();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      MaterialApp(theme: appTheme, home: const HomePreview()),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'native-style Home shows fictional balance and pending disclosure',
    (tester) async {
      await open(tester);
      expect(find.text('Hi Ame!'), findsOneWidget);
      expect(find.text('₱1,350.00'), findsOneWidget);
      expect(
        find.text('1 pending bill amounts aren’t included.'),
        findsOneWidget,
      );
      expect(find.text('Needs Attention'), findsOneWidget);
      expect(find.text('Sample internet'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('filters distinguish upcoming and overdue', (tester) async {
    await open(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Overdue'));
    await tester.pumpAndSettle();
    expect(find.text('Sample water bill'), findsOneWidget);
    expect(find.text('Sample electricity'), findsNothing);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Upcoming'));
    await tester.pumpAndSettle();
    expect(find.text('Sample water bill'), findsNothing);
    expect(find.text('Sample electricity'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('balance explanation opens and dismisses', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('About this balance'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Older overdue bills'), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('bill opens read-only history and Back returns Home', (
    tester,
  ) async {
    await open(tester);
    await tester.ensureVisible(find.text('Sample electricity'));
    await tester.tap(find.text('Sample electricity'));
    await tester.pumpAndSettle();
    expect(find.text('Payment history'), findsOneWidget);
    expect(find.text('₱300.00 · Paid 20 Nov 2026'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('Hi Ame!'), delta: -200);
    expect(find.text('Hi Ame!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'all bills includes paid and later records in native list order',
    (tester) async {
      await open(tester);
      await scrollTo(tester, find.text('View all bills'));
      await tester.tap(find.text('View all bills'));
      await tester.pumpAndSettle();
      expect(find.text('Bills & debts'), findsOneWidget);
      await scrollTo(tester, find.text('Sample internet'));
      expect(find.text('Paid'), findsOneWidget);
      await scrollTo(tester, find.text('Sample rent'));
      expect(find.text('Sample rent'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Hi Ame!'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final scale in [1.15, 2.0]) {
    testWidgets('Home and long names do not overflow at ${scale * 100}% text', (
      tester,
    ) async {
      await open(tester, scale: scale);
      final first = find.byKey(const ValueKey('bill-Sample water bill'));
      await scrollTo(tester, first);
      final width = tester.getSize(first).width;
      expect(width, scale > 1.2 ? greaterThan(300) : lessThan(200));
      await scrollTo(tester, find.text('View all bills'));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        MaterialApp(
          home: HomePreview(
            bills: const [
              PreviewBill(
                'Fictional household electricity and shared utility statement',
                '22 Nov 2026',
                '₱999,999,999.99',
                'Partially paid',
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text('₱999,999,999.99'));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('empty records are explicitly empty', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomePreview(bills: [])));
    expect(find.text('₱0.00'), findsOneWidget);
    await scrollTo(
      tester,
      find.text('No active bills yet. Tap Add to get started.'),
    );
    expect(tester.takeException(), isNull);
  });
}
