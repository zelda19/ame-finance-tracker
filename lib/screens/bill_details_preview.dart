import 'package:material_ui/material_ui.dart';

import '../preview_data.dart';
import '../widgets/panel.dart';
import '../balance.dart';
import '../bill_store.dart';
import 'record_payment.dart';

class BillDetailsPreview extends StatelessWidget {
  const BillDetailsPreview({
    super.key,
    required this.bill,
    this.persisted = false,
  });

  final PreviewBill bill;
  final bool persisted;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Bill details')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(bill.title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text('One-time bill · Due ${bill.due}'),
        const SizedBox(height: 16),
        Panel(
          color: const Color(0xFFEAEAEA),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(persisted ? 'Bill amount' : 'Remaining on this bill'),
              Text(
                bill.balance,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              Text(bill.status),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text('Payment history', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        Text(bill.payment ?? 'No payments recorded.'),
        const SizedBox(height: 24),
        Text(
          persisted
              ? 'Saved on this device. Payments and corrections are not available yet.'
              : 'Fictional UI preview. Bill and payment editing is not available yet.',
        ),
      ],
    ),
  );
}

class SavedBillDetails extends StatefulWidget {
  const SavedBillDetails({
    super.key,
    required this.store,
    required this.record,
  });
  final BillStore store;
  final BillBalance record;

  @override
  State<SavedBillDetails> createState() => _SavedBillDetailsState();
}

class _SavedBillDetailsState extends State<SavedBillDetails> {
  late BillBalance record = widget.record;
  bool busy = false;
  String? error;

  Future<void> pay() async {
    if (busy) return;
    setState(() => busy = true);
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RecordPayment(store: widget.store, record: record),
      ),
    );
    if (!mounted) return;
    await refresh();
  }

  Future<void> refresh() async {
    try {
      final saved = await widget.store.getBalance(record.bill.id!);
      if (mounted) {
        setState(() {
          record = saved;
          error = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'Could not refresh this bill. Reopen it before recording another payment.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Bill details')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          record.bill.title,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        Text('One-time bill · Due ${record.bill.dueDate}'),
        const SizedBox(height: 16),
        Panel(
          color: const Color(0xFFEAEAEA),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              const Text('Remaining on this bill'),
              Text(
                record.remaining == null
                    ? 'Amount pending'
                    : formatPesos(record.remaining!),
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              Text(record.status(calendarDate(DateTime.now()))),
              Text(
                'Bill amount: ${record.bill.amountCentavos == null ? "Amount pending" : formatPesos(BigInt.from(record.bill.amountCentavos!))}',
              ),
              if (record.overpayment > BigInt.zero)
                Text(
                  'Recorded overpayment: ${formatPesos(record.overpayment)} · Stays on this bill; does not offset other debt.',
                ),
            ],
          ),
        ),
        if (error != null) ...[
          Text(error!),
          TextButton(
            onPressed: busy ? null : refresh,
            child: const Text('Retry'),
          ),
        ],
        const SizedBox(height: 16),
        FilledButton(
          onPressed: busy || error != null || record.remaining == null
              ? null
              : pay,
          child: const Text('Record a payment'),
        ),
        if (record.remaining == null)
          const Text('Enter the bill amount before recording a payment.'),
        const SizedBox(height: 24),
        Text('Payment history', style: Theme.of(context).textTheme.titleMedium),
        if (record.payments.isEmpty) const Text('No payments recorded.'),
        for (final payment in record.payments)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              '${formatPesos(BigInt.from(payment.amountCentavos))} · Paid ${payment.paidDate}${payment.reversed ? " · Reversed" : ""}',
            ),
          ),
        const SizedBox(height: 24),
        const Text(
          'Saved on this device. Corrections and reversals are not available yet.',
        ),
      ],
    ),
  );
}
