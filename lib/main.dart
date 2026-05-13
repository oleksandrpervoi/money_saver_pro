import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'features/credit_payoff/ui/pages/credit_screen.dart';
import 'features/flip_tracker/cubit/flip_draft_cubit.dart';
import 'features/flip_tracker/cubit/flip_history_cubit.dart';
import 'features/flip_tracker/models/flip_record.dart';
import 'features/flip_tracker/repositories/flip_repository.dart';
import 'features/flip_tracker/ui/pages/flip_screen.dart';
import 'features/household/ui/pages/household_screen.dart';
import 'features/settings/cubit/settings_cubit.dart';
import 'features/settings/ui/pages/settings_screen.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) FlutterNativeSplash.preserve(widgetsBinding: binding);

  await Hive.initFlutter();
  Hive.registerAdapter(FlipRecordAdapter());
  await Hive.openBox<FlipRecord>('flip_records');
  await Hive.openBox('settings');
  await Hive.openBox('household');

  if (!kIsWeb) FlutterNativeSplash.remove();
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
        child: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) =>
                  FlipHistoryCubit(context.read<FlipRepository>()),
            ),
            BlocProvider(create: (_) => FlipDraftCubit()),
            BlocProvider(create: (_) => SettingsCubit()),
          ],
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
    HouseholdScreen(),
    FlipScreen(),
    CreditScreen(),
    SettingsScreen(),
  ];

  static const List<String> _titles = [
    'Household Budget',
    'Flip Calculator',
    'Loans',
    'Settings',
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<FlipDraftCubit, FlipDraftState>(
      listenWhen: (prev, curr) => curr.record != null && prev.record == null,
      listener: (context, state) {
        setState(() => _selectedIndex = 1);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_titles[_selectedIndex]),
          centerTitle: true,
        ),
        body: _screens.elementAt(_selectedIndex),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _onItemTapped,
          backgroundColor: const Color(0xFF1A1A2E),
          indicatorColor: Colors.blueGrey.withValues(alpha: 0.4),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Household',
            ),
            NavigationDestination(
              icon: Icon(Icons.attach_money),
              selectedIcon: Icon(Icons.attach_money),
              label: 'Flips',
            ),
            NavigationDestination(
              icon: Icon(Icons.credit_card_outlined),
              selectedIcon: Icon(Icons.credit_card),
              label: 'Loans',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
