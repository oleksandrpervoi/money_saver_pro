import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/settings_cubit.dart';
import '../../../flip_tracker/cubit/flip_history_cubit.dart';
import '../../../flip_tracker/models/flip_platform.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
          _SectionHeader('Calculator Defaults'),
          _DefaultPlatformTile(),
          SizedBox(height: 24),
          _SectionHeader('Goals'),
          _MonthlyGoalTile(),
          SizedBox(height: 24),
          _SectionHeader('History'),
          _ClearHistoryTile(),
          SizedBox(height: 24),
          _SectionHeader('About'),
          _AboutTile(),
      ],
    );
  }
}

// ─── Section header ───────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          letterSpacing: 1.5,
          color: Colors.white38,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ─── Default platform ─────────────────────────────────────────────────────────

class _DefaultPlatformTile extends StatelessWidget {
  const _DefaultPlatformTile();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) {
        return Card(
          elevation: 0,
          color: Colors.white.withValues(alpha: 0.05),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Colors.white10),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Default platform',
                  style: TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Auto-fills fees when you open the Flip Calculator.',
                  style: TextStyle(fontSize: 12, color: Colors.white54),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<FlipPlatform?>(
                  initialValue: state.defaultPlatform,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.storefront_outlined),
                    border: OutlineInputBorder(),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                  items: [
                    const DropdownMenuItem<FlipPlatform?>(
                      value: null,
                      child: Text('None — enter fees manually'),
                    ),
                    ...FlipPlatforms.all
                        .where((p) => !p.isCustom)
                        .map((p) => DropdownMenuItem(
                              value: p,
                              child: Text('${p.name}  (${p.feeLabel})'),
                            )),
                  ],
                  onChanged: (p) =>
                      context.read<SettingsCubit>().setDefaultPlatform(p),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─── Monthly goal ─────────────────────────────────────────────────────────────

class _MonthlyGoalTile extends StatefulWidget {
  const _MonthlyGoalTile();

  @override
  State<_MonthlyGoalTile> createState() => _MonthlyGoalTileState();
}

class _MonthlyGoalTileState extends State<_MonthlyGoalTile> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final goal = context.read<SettingsCubit>().state.monthlyGoal;
    _controller = TextEditingController(
      text: goal != null ? goal.toStringAsFixed(0) : '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final parsed = double.tryParse(_controller.text.trim());
    context.read<SettingsCubit>().setMonthlyGoal(parsed);
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Monthly goal saved'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _clear() {
    _controller.clear();
    context.read<SettingsCubit>().setMonthlyGoal(null);
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Colors.white10),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Monthly profit goal',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            const SizedBox(height: 4),
            const Text(
              'Track your progress in the History tab each month.',
              style: TextStyle(fontSize: 12, color: Colors.white54),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      prefixText: '\$ ',
                      labelText: 'Target (\$)',
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                    onSubmitted: (_) => _save(),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: _save,
                  child: const Text('Set'),
                ),
                const SizedBox(width: 6),
                IconButton(
                  onPressed: _clear,
                  icon: const Icon(Icons.clear, size: 20),
                  tooltip: 'Clear goal',
                  color: Colors.white38,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Clear history ────────────────────────────────────────────────────────────

class _ClearHistoryTile extends StatelessWidget {
  const _ClearHistoryTile();

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Colors.white10),
      ),
      child: ListTile(
        leading: const Icon(Icons.delete_sweep_outlined,
            color: Colors.redAccent),
        title: const Text('Clear all history'),
        subtitle: const Text(
          'Permanently delete all saved flips.',
          style: TextStyle(fontSize: 12, color: Colors.white54),
        ),
        trailing: const Icon(Icons.chevron_right,
            color: Colors.white24),
        onTap: () => _confirmClear(context),
      ),
    );
  }

  void _confirmClear(BuildContext context) {
    final cubit = context.read<FlipHistoryCubit>();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear all history?'),
        content: const Text(
            'All saved flips will be permanently deleted. This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              final records =
                  (cubit.state as FlipHistoryLoaded).records;
              for (final r in records) {
                await cubit.delete(r.id);
              }
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('History cleared'),
                    behavior: SnackBarBehavior.floating,
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
            child: const Text('Clear all',
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}

// ─── About ────────────────────────────────────────────────────────────────────

class _AboutTile extends StatelessWidget {
  const _AboutTile();

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Colors.white10),
      ),
      child: const Column(
        children: [
          ListTile(
            leading: Icon(Icons.info_outline, color: Colors.white38),
            title: Text('Version'),
            trailing: Text(
              '1.0.0 (1)',
              style: TextStyle(color: Colors.white54, fontSize: 13),
            ),
          ),
          Divider(color: Colors.white10, height: 1, indent: 56),
          ListTile(
            leading: Icon(Icons.fingerprint, color: Colors.white38),
            title: Text('Bundle ID'),
            trailing: Text(
              'com.moneysaverpro.app',
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
