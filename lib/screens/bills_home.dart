import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../balance.dart';
import '../bill_store.dart';
import '../preview_data.dart';
import 'add_bill.dart';
import 'bill_details_preview.dart';
import 'home_preview.dart';

class BillsHome extends StatefulWidget {
  const BillsHome({super.key, required this.databaseName});

  final String databaseName;

  @override
  State<BillsHome> createState() => _BillsHomeState();
}

class _BillsHomeState extends State<BillsHome> with WidgetsBindingObserver {
  BillStore? store;
  List<BillBalance> bills = [];
  Timer? clock;
  String today = calendarDate(DateTime.now());
  bool loading = true;
  bool openingBill = false;
  String? error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    clock = Timer.periodic(const Duration(seconds: 30), (_) => updateToday());
    load();
  }

  void updateToday() {
    final current = calendarDate(DateTime.now());
    if (mounted && current != today) setState(() => today = current);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) updateToday();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final opened =
          store ?? await BillStore.open(filename: widget.databaseName);
      if (!mounted) {
        await opened.close();
        return;
      }
      store = opened;
      final records = await opened.listBalances();
      if (mounted) setState(() => bills = records);
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'Could not open saved bills. No records were cleared.',
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    clock?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    store?.close();
    super.dispose();
  }

  Future<void> add() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => AddBill(store: store!)),
    );
    if (mounted) await load();
  }

  Future<void> open(BillBalance bill) async {
    if (openingBill) return;
    openingBill = true;
    try {
      final saved = await store!.getBalance(bill.bill.id!);
      if (!mounted) return;
      await Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => SavedBillDetails(store: store!, record: saved),
        ),
      );
      if (mounted) await load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not read this bill. Try again.')),
        );
      }
    } finally {
      openingBill = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (error != null) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(error!),
                TextButton(onPressed: load, child: const Text('Retry')),
              ],
            ),
          ),
        ),
      );
    }
    final presentations = bills
        .map((bill) => billPresentation(bill, today))
        .toList();
    return HomePreview(
      bills: presentations,
      persisted: true,
      monthly: MonthlyBalance(bills, today),
      today: today,
      onAddBill: add,
      onOpenBill: (PreviewBill view) =>
          open(bills[presentations.indexOf(view)]),
    );
  }
}
