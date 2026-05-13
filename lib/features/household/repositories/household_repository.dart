import 'package:hive/hive.dart';
import '../models/household_model.dart';

class HouseholdRepository {
  static const _key = 'budget';

  Box get _box => Hive.box('household');

  HouseholdModel load() {
    final raw = _box.get(_key);
    if (raw == null) return const HouseholdModel();
    return HouseholdModel.fromMap(raw as Map);
  }

  Future<void> save(HouseholdModel model) async {
    await _box.put(_key, model.toMap());
  }
}
