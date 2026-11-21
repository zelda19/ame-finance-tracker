import 'package:material_ui/material_ui.dart';

import '../bill.dart';
import '../bill_store.dart';
import '../preview_data.dart';
import 'bill_details_preview.dart';

class AddBill extends StatefulWidget {
  const AddBill({super.key, required this.store});

  final BillStore store;

  @override
  State<AddBill> createState() => _AddBillState();
}

class _AddBillState extends State<AddBill> {
  final title = TextEditingController();
  final amount = TextEditingController();
  DateTime? due;
  bool saving = false;
  String? error;

  @override
  void dispose() {
    title.dispose();
    amount.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (saving) return;
    if (due == null) {
      setState(() => error = 'Choose a due date.');
      return;
    }
    setState(() {
      saving = true;
      error = null;
    });
    try {
      final bill = await widget.store.addBill(
        title: title.text,
        pesos: amount.text,
        dueDate: calendarDate(due!),
      );
      if (!mounted) return;
      await Navigator.pushReplacement<void, void>(
        context,
        MaterialPageRoute(
          builder: (_) =>
              BillDetailsPreview(bill: billPresentation(bill), persisted: true),
        ),
      );
    } on FormatException catch (invalid) {
      if (mounted) setState(() => error = invalid.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => error =
              'Could not save the bill. Your draft is still here. Try again.',
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !saving,
    child: Scaffold(
      appBar: AppBar(title: const Text('Add one-time bill')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
            controller: title,
            enabled: !saving,
            decoration: const InputDecoration(labelText: 'Title'),
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: amount,
            enabled: !saving,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Amount (₱)',
              helperText: 'Positive amount, up to 2 decimals. No commas.',
            ),
          ),
          const SizedBox(height: 16),
          const Text('Due date'),
          OutlinedButton.icon(
            onPressed: saving
                ? null
                : () async {
                    final selected = await showDatePicker(
                      context: context,
                      initialDate: due ?? DateTime.now(),
                      firstDate: DateTime(1),
                      lastDate: DateTime(9999, 12, 31),
                      initialEntryMode: DatePickerEntryMode.calendarOnly,
                    );
                    if (selected != null && mounted) {
                      setState(() => due = selected);
                    }
                  },
            icon: const Icon(Icons.calendar_today),
            label: Text(due == null ? 'Choose due date' : calendarDate(due!)),
          ),
          if (error != null) ...[
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: saving ? null : save,
            child: Text(saving ? 'Saving…' : 'Save bill'),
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

String calendarDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

PreviewBill billPresentation(Bill bill) {
  final amount = bill.amountCentavos;
  final whole = amount == null
      ? ''
      : (amount ~/ 100).toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+$)'),
          (match) => '${match[1]},',
        );
  return PreviewBill(
    bill.title,
    bill.dueDate,
    amount == null
        ? 'Amount pending'
        : '₱$whole.${(amount % 100).toString().padLeft(2, '0')}',
    amount == null ? 'Amount pending' : 'Unpaid',
  );
}
