import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import '../../flip_tracker/models/flip_platform.dart';

class SettingsState extends Equatable {
  final FlipPlatform? defaultPlatform;
  final double? monthlyGoal;

  const SettingsState({this.defaultPlatform, this.monthlyGoal});

  SettingsState copyWith({
    FlipPlatform? defaultPlatform,
    Object? monthlyGoal = _sentinel,
  }) {
    return SettingsState(
      defaultPlatform: defaultPlatform ?? this.defaultPlatform,
      monthlyGoal:
          monthlyGoal == _sentinel ? this.monthlyGoal : monthlyGoal as double?,
    );
  }

  @override
  List<Object?> get props => [defaultPlatform?.name, monthlyGoal];
}

// Sentinel so copyWith can clear monthlyGoal to null
const _sentinel = Object();

class SettingsCubit extends Cubit<SettingsState> {
  static const _boxName = 'settings';
  static const _keyDefaultPlatform = 'default_platform_index';
  static const _keyMonthlyGoal = 'monthly_goal';

  SettingsCubit() : super(const SettingsState()) {
    _load();
  }

  Box get _box => Hive.box(_boxName);

  void _load() {
    final idx = _box.get(_keyDefaultPlatform) as int?;
    final goal = _box.get(_keyMonthlyGoal) as double?;
    final platform =
        (idx != null && idx >= 0 && idx < FlipPlatforms.all.length)
            ? FlipPlatforms.all[idx]
            : null;
    emit(SettingsState(defaultPlatform: platform, monthlyGoal: goal));
  }

  Future<void> setDefaultPlatform(FlipPlatform? platform) async {
    if (platform == null) {
      await _box.delete(_keyDefaultPlatform);
    } else {
      await _box.put(_keyDefaultPlatform, FlipPlatforms.all.indexOf(platform));
    }
    emit(state.copyWith(defaultPlatform: platform));
  }

  Future<void> setMonthlyGoal(double? goal) async {
    if (goal == null || goal <= 0) {
      await _box.delete(_keyMonthlyGoal);
      emit(state.copyWith(monthlyGoal: null));
    } else {
      await _box.put(_keyMonthlyGoal, goal);
      emit(state.copyWith(monthlyGoal: goal));
    }
  }
}
