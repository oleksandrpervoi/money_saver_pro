import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'features/credit_payoff/ui/pages/credit_screen.dart';
import 'features/flip_tracker/cubit/flip_history_cubit.dart';
import 'features/flip_tracker/models/flip_record.dart';
import 'features/flip_tracker/repositories/flip_repository.dart';
import 'features/flip_tracker/ui/pages/flip_history_screen.dart';
import 'features/flip_tracker/ui/pages/flip_screen.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: binding);

  await Hive.initFlutter();
  Hive.registerAdapter(FlipRecordAdapter());
  await Hive.openBox<FlipRecord>('flip_records');

  FlutterNativeSplash.remove();
  runApp(const MoneySaverApp());
}

class MoneySaverApp extends StatelessWidget {
  const MoneySaverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Money Saver Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blueGrey,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: RepositoryProvider(
        create: (_) => FlipRepository(),
        child: BlocProvider(
          create: (context) =>
              FlipHistoryCubit(context.read<FlipRepository>()),
          child: const MainScreen(),
        ),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = <Widget>[
    CreditScreen(),
    FlipScreen(),
    FlipHistoryScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens.elementAt(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.credit_card),
            label: 'Debt & Credit',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.attach_money),
            label: 'Flips',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}
