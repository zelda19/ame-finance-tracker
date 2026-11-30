import 'package:material_ui/material_ui.dart';

import '../preview_data.dart';
import '../balance.dart';
import '../theme.dart';
import '../widgets/bill_card.dart';
import '../widgets/panel.dart';

class HomePreview extends StatefulWidget {
  const HomePreview({
    super.key,
    this.bills = previewBills,
    this.persisted = false,
    this.onAddBill,
    this.onOpenBill,
    this.monthly,
    this.today = '2026-11-21',
  });

  final List<PreviewBill> bills;
  final bool persisted;
  final VoidCallback? onAddBill;
  final ValueChanged<PreviewBill>? onOpenBill;
  final MonthlyBalance? monthly;
  final String today;

  @override
  State<HomePreview> createState() => _HomePreviewState();
}

class _HomePreviewState extends State<HomePreview> {
  bool showAll = false;
  String filter = 'All';

  void unavailable(String feature) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$feature is not available yet.')));
  }

  void navigate(bool all) {
    setState(() {
      showAll = all;
      filter = 'All';
    });
  }

  @override
  Widget build(BuildContext context) {
    final labels = showAll
        ? ['All', 'Overdue', 'Next 7 days', 'Later this month']
        : ['All', 'Upcoming', 'Overdue'];
    final entries = widget.bills.where((bill) {
      if (filter == 'All') {
        return showAll || bill.group == 'Upcoming' || bill.group == 'Overdue';
      }
      return bill.group == (filter == 'Next 7 days' ? 'Upcoming' : filter);
    }).toList();
    final visible = showAll ? entries : entries.take(4).toList();

    return PopScope(
      canPop: !showAll,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && showAll) navigate(false);
      },
      child: Scaffold(
        drawer: Drawer(
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('Ame Tracker', style: TextStyle(fontSize: 28)),
                ),
                for (final destination in ['Home', 'Bills & debts', 'Settings'])
                  ListTile(
                    title: Text(destination),
                    selected:
                        destination == (showAll ? 'Bills & debts' : 'Home'),
                    onTap: () {
                      Navigator.pop(context);
                      if (destination == 'Settings') {
                        unavailable('Settings');
                      } else {
                        navigate(destination == 'Bills & debts');
                      }
                    },
                  ),
              ],
            ),
          ),
        ),
        appBar: AppBar(
          backgroundColor: paperWhite,
          surfaceTintColor: Colors.transparent,
          leadingWidth: 88,
          leading: Builder(
            builder: (context) => Padding(
              padding: const EdgeInsets.only(left: 20),
              child: Center(
                child: _HeaderButton(
                  label: 'Open menu',
                  icon: Icons.menu,
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 20),
              child: PopupMenuButton<String>(
                tooltip: 'Add a bill or loan',
                onSelected: (value) {
                  if (value == 'Bill entry' && widget.onAddBill != null) {
                    widget.onAddBill!();
                  } else {
                    unavailable(value);
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'Bill entry', child: Text('Bill')),
                  const PopupMenuItem(
                    value: 'Loan entry',
                    child: Text('Loan / PayLater'),
                  ),
                ],
                child: const Material(
                  elevation: 3,
                  shape: CircleBorder(),
                  color: Colors.white,
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Icon(Icons.add),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              key: ValueKey(showAll),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    showAll ? 'Bills & debts' : 'Hi Ame!',
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  showAll
                      ? 'Your active bills, including paid records.'
                      : 'Welcome home.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    spacing: 8,
                    children: [
                      for (final label in labels)
                        ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 48),
                          child: ChoiceChip(
                            label: Text(label),
                            selected: filter == label,
                            showCheckmark: false,
                            selectedColor: cornflowerBlue,
                            backgroundColor: Colors.white,
                            side: BorderSide.none,
                            shape: const StadiumBorder(),
                            onSelected: (_) => setState(() => filter = label),
                          ),
                        ),
                    ],
                  ),
                ),
                if (!showAll) ...[
                  const SizedBox(height: 14),
                  _MonthlyHero(
                    empty: widget.bills.isEmpty,
                    monthly: widget.monthly,
                    today: widget.today,
                  ),
                  const SizedBox(height: 30),
                  Semantics(
                    header: true,
                    child: Text(
                      'Needs Attention',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                if (visible.isEmpty)
                  Panel(
                    child: Text(
                      widget.bills.isEmpty
                          ? 'No active bills yet. Tap Add to get started.'
                          : 'No bills in this filter.',
                    ),
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns =
                          !showAll &&
                              constraints.maxWidth + 40 >= 350 &&
                              MediaQuery.textScalerOf(context).scale(16) <= 19.2
                          ? 2
                          : 1;
                      final width =
                          (constraints.maxWidth - 14 * (columns - 1)) / columns;
                      return Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: [
                          for (final bill in visible)
                            SizedBox(
                              width: width,
                              child: BillCard(
                                bill: bill,
                                compact: !showAll,
                                onTap: widget.onOpenBill == null
                                    ? null
                                    : () => widget.onOpenBill!(bill),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                if (!showAll) ...[
                  const SizedBox(height: 14),
                  OutlinedButton(
                    onPressed: () => navigate(true),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: const Text('View all bills'),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  widget.persisted
                      ? 'Use fictional records only until backup and restore are verified.\n'
                            'Existing Kotlin app records are untouched.'
                      : 'UI preview · Fictional records · 21 Nov 2026\n'
                            'Nothing is saved. Existing phone records are untouched.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    elevation: 3,
    shape: const CircleBorder(),
    child: IconButton(
      tooltip: label,
      onPressed: onPressed,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      icon: Icon(icon, size: 22),
    ),
  );
}

class _MonthlyHero extends StatelessWidget {
  const _MonthlyHero({required this.empty, this.monthly, required this.today});

  final bool empty;
  final MonthlyBalance? monthly;
  final String today;

  @override
  Widget build(BuildContext context) => Panel(
    color: cornflowerBlue,
    radius: 28,
    padding: 20,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Remaining in ${const ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'][int.parse(today.substring(5, 7)) - 1]}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton.filled(
              tooltip: 'About this balance',
              style: IconButton.styleFrom(
                minimumSize: const Size(48, 48),
                backgroundColor: inkBlack,
                foregroundColor: paperWhite,
              ),
              icon: const Icon(Icons.info_outline, size: 22),
              onPressed: () => showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('About this balance'),
                  content: const Text(
                    'This shows only bills due this month. Older overdue bills '
                    'and bills with unknown amounts aren’t included. '
                    'Overpayments don’t cover other bills.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Got it'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        Text(
          monthly != null
              ? formatPesos(monthly!.remaining)
              : empty
              ? '₱0.00'
              : '₱1,350.00',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.bold,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (monthly != null) ...[
          if (monthly!.progress != null) ...[
            LinearProgressIndicator(
              value: monthly!.progress,
              color: inkBlack,
              backgroundColor: paperWhite,
            ),
            const Text('Payment progress for known bills'),
          ] else
            const Text('No bills with a known amount due this month.'),
          if (monthly!.pending > 0)
            Text('${monthly!.pending} pending bill amounts aren’t included.'),
        ] else if (empty)
          const Text('No bills with a known amount due this month.')
        else ...[
          const LinearProgressIndicator(
            value: 700 / 2050,
            color: inkBlack,
            backgroundColor: paperWhite,
          ),
          const Text('Payment progress for known bills'),
          const Text('1 pending bill amounts aren’t included.'),
        ],
      ],
    ),
  );
}
