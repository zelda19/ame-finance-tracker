import 'package:material_ui/material_ui.dart';

import '../balance.dart';
import '../bill_store.dart';
import '../payment.dart';

class RecordPayment extends StatefulWidget {
  const RecordPayment({super.key, required this.store, required this.record});
  final BillStore store;
  final BillBalance record;

  @override
  State<RecordPayment> createState() => _RecordPaymentState();
}

class _RecordPaymentState extends State<RecordPayment> {
  final amount = TextEditingController();
  DateTime date = DateTime.now();
  bool saving = false;
  bool reviewing = false;
  String? error;

  @override
  void dispose() {
    amount.dispose();
    super.dispose();
  }

  Future<void> review() async {
    if (saving || reviewing) return;
    try {
      final draft = Payment.draft(
        widget.record.bill.id!,
        amount.text,
        calendarDate(date),
        calendarDate(DateTime.now()),
      );
      setState(() {
        reviewing = true;
        error = null;
      });
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Save this payment?'),
          content: Text(
            '${formatPesos(BigInt.from(draft.amountCentavos))} to '
            '${widget.record.bill.title} on ${draft.paidDate}.\n\n'
            '${BigInt.from(draft.amountCentavos) > widget.record.remaining! ? "Recorded overpayment stays on this bill and does not offset other debt.\n\n" : ""}'
            'Record money already paid; this app does not move money. '
            'Corrections and reversals are not available yet.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Go back'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Save payment'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      setState(() => reviewing = false);
      if (confirmed != true) return;
      setState(() => saving = true);
      await widget.store.recordPayment(
        billId: draft.billId,
        pesos: amount.text,
        paidDate: draft.paidDate,
      );
      if (mounted) Navigator.pop(context, true);
    } on FormatException catch (invalid) {
      if (mounted) setState(() => error = invalid.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'Could not save the payment. Your draft is still here. Try again.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          saving = false;
          reviewing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !saving,
    child: Scaffold(
      appBar: AppBar(title: const Text('Record a payment')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            widget.record.bill.title,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text(
            'Remaining on this bill: ${formatPesos(widget.record.remaining!)}',
          ),
          const SizedBox(height: 16),
          const Text(
            'Record money you already paid. This app does not move money.',
          ),
          TextField(
            controller: amount,
            enabled: !saving && !reviewing,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Payment amount (₱)',
              helperText: 'Full or partial · No commas',
            ),
          ),
          const SizedBox(height: 16),
          const Text('Payment date · Today or earlier'),
          OutlinedButton.icon(
            onPressed: saving || reviewing
                ? null
                : () async {
                    final today = DateTime.now();
                    final selected = await showDatePicker(
                      context: context,
                      initialDate: date.isAfter(today) ? today : date,
                      firstDate: DateTime(1),
                      lastDate: today,
                      initialEntryMode: DatePickerEntryMode.calendarOnly,
                    );
                    if (selected != null && mounted) {
                      setState(() => date = selected);
                    }
                  },
            icon: const Icon(Icons.calendar_today),
            label: Text(calendarDate(date)),
          ),
          if (error != null)
            Semantics(
              liveRegion: true,
              child: Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: saving || reviewing ? null : review,
            child: Text(saving ? 'Saving…' : 'Review payment'),
          ),
          TextButton(
            onPressed: saving ? null : () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    ),
  );
}
