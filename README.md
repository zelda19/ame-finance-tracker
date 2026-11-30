# Ame Finance Tracker

**Know what’s due. See what’s left.**

An offline Android bill tracker for everyday expenses in Philippine pesos (₱). No bank sync or cloud account required.

> **Development preview.** Use fictional records only.

<p align="center">
  <a href="assets/demo.jpg"><img src="assets/demo.jpg" alt="Dashboard with a monthly balance card and filters for upcoming and overdue bills" width="300"></a>
  <br>
  <em>Monthly balance and due-date filters at a glance.</em>
</p>

## Add a bill in three steps

Enter a name, set the amount in pesos, and choose a due date. Open the bill later to see its details.

<p align="center">
  <a href="assets/demo3.jpg"><img src="assets/demo3.jpg" alt="Add one-time bill form with title, peso amount, and due-date fields" width="240"></a>
</p>

## Your records stay on your phone

Bills are stored on-device in SQLite. The app doesn’t connect to your bank or move money; payment tracking is manual.

## Development status

One-time bill entry and local storage are available in the preview. Payment history, balance calculations, and filters are still in development. Payment persistence after restarting the app and backup/restore haven’t been fully verified.

## Built with

![Flutter](https://img.shields.io/badge/Flutter-Android%20app-02569B)
![Dart](https://img.shields.io/badge/Dart-3.14%2B-0175C2)
![SQLite](https://img.shields.io/badge/SQLite-local%20storage-003B57)
