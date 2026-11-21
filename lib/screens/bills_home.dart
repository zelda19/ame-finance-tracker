import 'package:material_ui/material_ui.dart';

import '../bill.dart';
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

class _BillsHomeState extends State<BillsHome> {
  BillStore? store;
  List<Bill> bills = [];
  bool loading = true;
  bool openingBill = false;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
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
      final records = await opened.listBills();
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

  Future<void> open(Bill bill) async {
    if (openingBill) return;
    openingBill = true;
    try {
      final saved = await store!.getBill(bill.id!);
      if (!mounted) return;
      await Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => BillDetailsPreview(
            bill: billPresentation(saved),
            persisted: true,
          ),
        ),
      );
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
    final presentations = bills.map(billPresentation).toList();
    return HomePreview(
      bills: presentations,
      persisted: true,
      onAddBill: add,
      onOpenBill: (PreviewBill view) =>
          open(bills[presentations.indexOf(view)]),
    );
  }
}
