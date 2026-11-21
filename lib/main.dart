import 'package:material_ui/material_ui.dart';

import 'screens/bills_home.dart';
import 'theme.dart';

void main() => runApp(const MainApp());

class MainApp extends StatelessWidget {
  const MainApp({super.key, this.databaseName = 'ame_tracker.db'});

  final String databaseName;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bill Tracker Dev',
      theme: appTheme,
      home: BillsHome(databaseName: databaseName),
    );
  }
}
