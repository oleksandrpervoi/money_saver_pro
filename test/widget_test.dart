import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:money_saver/features/flip_tracker/models/flip_record.dart';
import 'package:money_saver/main.dart';

void main() {
  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp('hive_test');
    Hive.init(dir.path);
    Hive.registerAdapter(FlipRecordAdapter());
    await Hive.openBox<FlipRecord>('flip_records');
    await Hive.openBox('settings');
    await Hive.openBox('household');
  });

  tearDownAll(() async {
    await Hive.close();
  });

  testWidgets('App renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const MoneySaverApp());
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
