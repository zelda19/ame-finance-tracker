import 'package:material_ui/material_ui.dart';

import '../preview_data.dart';
import '../screens/bill_details_preview.dart';
import '../theme.dart';
import 'panel.dart';

class BillCard extends StatelessWidget {
  const BillCard({
    super.key,
    required this.bill,
    required this.compact,
    this.onTap,
  });

  final PreviewBill bill;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    key: ValueKey('bill-${bill.title}'),
    color: Colors.white,
    elevation: compact ? 4 : 0,
    borderRadius: BorderRadius.circular(24),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap:
          onTap ??
          () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (context) => BillDetailsPreview(bill: bill),
            ),
          ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            if (compact)
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: paperWhite,
                    foregroundColor: inkBlack,
                    child: Icon(Icons.receipt_outlined, size: 22),
                  ),
                  Icon(Icons.north_east, size: 22),
                ],
              ),
            Text(bill.title, style: Theme.of(context).textTheme.titleMedium),
            if (!compact) const Text('One-time bill'),
            Text('Due ${bill.due}'),
            Text(
              bill.balance,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            Panel(
              radius: 24,
              padding: 8,
              color: bill.group == 'Overdue'
                  ? const Color(0xFFFFEAE7)
                  : paperWhite,
              child: Text(
                bill.status,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: bill.group == 'Overdue'
                      ? Theme.of(context).colorScheme.error
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
