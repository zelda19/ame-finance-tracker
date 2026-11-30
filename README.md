# Ame Finance Tracker

**know what's due, see what's left.**

![Flutter](https://img.shields.io/badge/Flutter-Android%20app-02569B)
![Dart](https://img.shields.io/badge/Dart-3.14%2B-0175C2)
![SQLite](https://img.shields.io/badge/SQLite-local%20storage-003B57)
![Tests](https://img.shields.io/badge/tests-15%20passing-25623D)

an offline android app for tracking bills, manual payments, and remaining balances in philippine pesos. built with flutter and sqlite so everything stays on your device.

## App preview

| Dashboard | Navigation | Add a bill |
| :---: | :---: | :---: |
| <img src="assets/demo.jpg" alt="Home screen with bill filters, monthly balance and upcoming bills" width="220"> | <img src="assets/demo2.jpg" alt="Navigation drawer with Home, Bills &amp; debts, and Settings" width="220"> | <img src="assets/demo3.jpg" alt="One-time bill form with title, peso amount and due date" width="220"> |

*screenshots use sample data and don't mean the app is ready to use.*

## what it does

- **local storage:** your records live in an on-device sqlite database.
- **one-time bills:** add a title, peso amount, and due date, then open it to see the details.
- **payments and balances:** still in progress. this will cover payment history, remaining balances, and home filters.
- **simple overview:** see upcoming and overdue bills at a glance.

## status

**still in development. don't use it for real financial records yet.**

the app starts with empty local storage. dev application id is `com.ame.tracker.dev`, and the launcher shows as **Bill Tracker Dev**.

use fictional records only. these aren't fully tested yet:
- payments staying saved after an app restart
- backup and restore

corrections, system themes, and backup are also unfinished.

## built with

flutter · dart · sqlite · material design

## why I made it

I wanted a practical way to handle everyday bills: readable cards, a monthly balance view, and storage that stays local. no bank sync, no cloud accounts, and no automatic money movement.
