// Display-only fixtures for phase 2, not a balance or calendar implementation.
class PreviewBill {
  const PreviewBill(
    this.title,
    this.due,
    this.balance,
    this.status, {
    this.group = 'Upcoming',
    this.payment,
  });

  final String title;
  final String due;
  final String balance;
  final String status;
  final String group;
  final String? payment;
}

const previewBills = [
  PreviewBill(
    'Sample water bill',
    '20 Oct 2026',
    '₱600.00',
    'Overdue',
    group: 'Overdue',
  ),
  PreviewBill(
    'Sample internet',
    '10 Nov 2026',
    '₱0.00',
    'Paid',
    group: 'Paid',
    payment: '₱400.00 · Paid 10 Nov 2026',
  ),
  PreviewBill(
    'Sample electricity',
    '22 Nov 2026',
    '₱550.00',
    'Partially paid',
    payment: '₱300.00 · Paid 20 Nov 2026',
  ),
  PreviewBill(
    'Sample mobile plan',
    '24 Nov 2026',
    'Amount pending',
    'Amount pending',
  ),
  PreviewBill(
    'Sample rent',
    '30 Nov 2026',
    '₱800.00',
    'Unpaid',
    group: 'Later this month',
  ),
];
