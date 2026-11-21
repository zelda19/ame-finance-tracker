import 'package:material_ui/material_ui.dart';

import '../preview_data.dart';
import '../widgets/panel.dart';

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
