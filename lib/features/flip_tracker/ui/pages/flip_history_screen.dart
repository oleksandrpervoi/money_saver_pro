import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/number_format.dart';
import '../../../settings/cubit/settings_cubit.dart';
import '../../cubit/flip_draft_cubit.dart';
import '../../cubit/flip_history_cubit.dart';
import '../../models/flip_model.dart';
import '../../models/flip_record.dart';
import '../deal_rating_style.dart';

enum _SortMode { newest, highestProfit, highestRoi }

class FlipHistoryScreen extends StatefulWidget {
  const FlipHistoryScreen({super.key});

  @override
  State<FlipHistoryScreen> createState() => _FlipHistoryScreenState();
}

class _FlipHistoryScreenState extends State<FlipHistoryScreen> {
  _SortMode _sortMode = _SortMode.newest;

  List<FlipRecord> _applySort(List<FlipRecord> all) {
    final result = List<FlipRecord>.from(all);
    switch (_sortMode) {
      case _SortMode.newest:
        result.sort((a, b) => b.savedAt.compareTo(a.savedAt));
      case _SortMode.highestProfit:
        result.sort((a, b) => b.netProfit.compareTo(a.netProfit));
      case _SortMode.highestRoi:
        result.sort((a, b) => b.roi.compareTo(a.roi));
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FlipHistoryCubit, FlipHistoryState>(
        builder: (context, state) {
          final all = (state as FlipHistoryLoaded).records;
          if (all.isEmpty) return const _EmptyState();

          final sorted = _applySort(all);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Sort bar ────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                child: SegmentedButton<_SortMode>(
                  segments: const [
                    ButtonSegment(
                      value: _SortMode.newest,
                      label: Text('Newest'),
                      icon: Icon(Icons.schedule, size: 14),
                    ),
                    ButtonSegment(
                      value: _SortMode.highestProfit,
                      label: Text('Top Profit'),
                      icon: Icon(Icons.trending_up, size: 14),
                    ),
                    ButtonSegment(
                      value: _SortMode.highestRoi,
                      label: Text('Top ROI'),
                      icon: Icon(Icons.percent, size: 14),
                    ),
                  ],
                  selected: {_sortMode},
                  onSelectionChanged: (s) =>
                      setState(() => _sortMode = s.first),
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ),
              // ── Stats card ───────────────────────────────────────────────
              BlocBuilder<SettingsCubit, SettingsState>(
                builder: (context, settings) =>
                    _StatsCard(records: sorted, monthlyGoal: settings.monthlyGoal),
              ),
              // ── List ─────────────────────────────────────────────────────
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: sorted.length,
                  itemBuilder: (context, index) {
                    final record = sorted[index];
                    return _FlipTile(
                      record: record,
                      onDelete: () =>
                          context.read<FlipHistoryCubit>().delete(record.id),
                      onTap: () => _showDetails(context, record),
                    );
                  },
                ),
              ),
            ],
          );
        },
    );
  }

  void _showDetails(BuildContext context, FlipRecord record) {
    final profitColor =
        record.netProfit >= 0 ? Colors.greenAccent : Colors.redAccent;

    final rating = _ratingFromRoi(record.roi);

    final date = record.savedAt;
    final dateLabel =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1E1E2E),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (_, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Drag handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  // Title row
                  Row(
                    children: [
                      const Icon(Icons.sell_outlined,
                          size: 28, color: Colors.white54),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              record.title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Saved $dateLabel',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white38,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Deal rating chip
                  Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 16),
                    decoration: BoxDecoration(
                      color: rating.color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: rating.color.withValues(alpha: 0.5)),
                    ),
                    child: Text(
                      rating.label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: rating.color,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Net profit hero
                  Center(
                    child: Column(
                      children: [
                        const Text(
                          'NET PROFIT',
                          style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 2,
                            color: Colors.white38,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatCurrency(record.netProfit),
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: profitColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Breakdown
                  _DetailRow(
                      label: 'Purchase Price',
                      value: formatCurrency(record.purchasePrice)),
                  _DetailRow(
                      label: 'Expenses',
                      value: formatCurrency(record.expenses)),
                  _DetailRow(
                      label: 'Sale Price',
                      value: formatCurrency(record.salePrice)),
                  _DetailRow(
                      label: 'Fees / Tax',
                      value: '${record.taxRate.toStringAsFixed(1)}%'
                          '${record.flatFee > 0 ? ' + ${formatCurrency(record.flatFee)} flat' : ''}'),
                  const Divider(color: Colors.white12, height: 24),
                  _DetailRow(
                      label: 'ROI',
                      value: formatPercent(record.roi),
                      valueColor: rating.color),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      context.read<FlipDraftCubit>().setDraft(record);
                    },
                    icon: const Icon(Icons.calculate_outlined),
                    label: const Text('Calculate Again'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      _confirmDelete(context, record);
                    },
                    icon: const Icon(Icons.delete_outline,
                        color: Colors.redAccent),
                    label: const Text(
                      'Delete this flip',
                      style: TextStyle(color: Colors.redAccent),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.redAccent),
                      minimumSize: const Size(double.infinity, 44),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, FlipRecord record) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete flip?'),
        content: Text('Remove "${record.title}" from history?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<FlipHistoryCubit>().delete(record.id);
            },
            child: const Text('Delete',
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}

DealRating _ratingFromRoi(double roi) {
  if (roi < 0) return DealRating.losing;
  if (roi < 5) return DealRating.breakEven;
  if (roi < 15) return DealRating.marginal;
  if (roi < 30) return DealRating.profitable;
  if (roi < 50) return DealRating.strongDeal;
  return DealRating.exceptional;
}

// ─── Stats card ───────────────────────────────────────────────────────────────

class _StatsCard extends StatelessWidget {
  final List<FlipRecord> records;
  final double? monthlyGoal;

  const _StatsCard({required this.records, this.monthlyGoal});

  double get _totalProfit =>
      records.fold(0.0, (sum, r) => sum + r.netProfit);

  double get _avgRoi =>
      records.isEmpty
          ? 0.0
          : records.fold(0.0, (sum, r) => sum + r.roi) / records.length;

  double _thisMonthProfit() {
    final now = DateTime.now();
    return records
        .where((r) =>
            r.savedAt.year == now.year && r.savedAt.month == now.month)
        .fold(0.0, (sum, r) => sum + r.netProfit);
  }

  @override
  Widget build(BuildContext context) {
    final totalProfit = _totalProfit;
    final avgRoi = _avgRoi;
    final profitColor =
        totalProfit >= 0 ? Colors.greenAccent : Colors.redAccent;
    final roiColor = avgRoi >= 0 ? Colors.greenAccent : Colors.redAccent;

    final goal = monthlyGoal;
    final monthProfit = goal != null ? _thisMonthProfit() : 0.0;
    final progress = goal != null ? (monthProfit / goal).clamp(0.0, 1.0) : 0.0;
    final goalMet = goal != null && monthProfit >= goal;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 16, 8, 16),
            child: Row(
              children: [
                _StatCell(
                  label: 'TOTAL FLIPS',
                  value: '${records.length}',
                ),
                _StatCell(
                  label: 'TOTAL PROFIT',
                  value: formatCurrency(totalProfit),
                  valueColor: profitColor,
                ),
                _StatCell(
                  label: 'AVG ROI',
                  value: formatPercent(avgRoi),
                  valueColor: roiColor,
                ),
              ],
            ),
          ),
          if (goal != null) ...[
            const Divider(color: Colors.white10, height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'THIS MONTH',
                        style: const TextStyle(
                          fontSize: 9,
                          letterSpacing: 1.2,
                          color: Colors.white38,
                        ),
                      ),
                      Text(
                        goalMet
                            ? 'GOAL MET'
                            : '${formatCurrency(monthProfit)} of ${formatCurrency(goal)}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: goalMet ? Colors.greenAccent : Colors.white60,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: Colors.white10,
                      valueColor: AlwaysStoppedAnimation(
                        goalMet ? Colors.greenAccent : Colors.blueAccent,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    goalMet
                        ? '+${formatCurrency(monthProfit - goal)} over goal'
                        : '${formatCurrency(goal - monthProfit)} remaining',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.white38,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _StatCell({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              letterSpacing: 1.2,
              color: Colors.white38,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: valueColor ?? Colors.white,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ─── List tile ────────────────────────────────────────────────────────────────

class _FlipTile extends StatelessWidget {
  final FlipRecord record;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const _FlipTile({
    required this.record,
    required this.onDelete,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final profitColor =
        record.netProfit >= 0 ? Colors.greenAccent : Colors.redAccent;
    final date = record.savedAt;
    final dateLabel =
        '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}';

    return Dismissible(
      key: ValueKey(record.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.redAccent.withValues(alpha: 0.2),
        child: const Icon(Icons.delete_outline, color: Colors.redAccent),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Delete flip?'),
            content: Text('Remove "${record.title}" from history?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Delete',
                    style: TextStyle(color: Colors.redAccent)),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) => onDelete(),
      child: ListTile(
        onTap: onTap,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: Colors.white.withValues(alpha: 0.08),
          child: const Icon(Icons.sell_outlined,
              size: 20, color: Colors.white54),
        ),
        title: Text(
          record.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '$dateLabel  ·  ROI ${formatPercent(record.roi)}',
          style: const TextStyle(fontSize: 12, color: Colors.white54),
        ),
        trailing: Text(
          formatCurrency(record.netProfit),
          style: TextStyle(
            color: profitColor,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}

// ─── Detail row ───────────────────────────────────────────────────────────────

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white54, fontSize: 14)),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: valueColor ?? Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Empty state ──────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.history_toggle_off, size: 56, color: Colors.white12),
          SizedBox(height: 16),
          Text(
            'No flips saved yet',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white38),
          ),
          SizedBox(height: 6),
          Text(
            'Calculate a flip and tap "Save Flip"\nto build your history.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.white24, height: 1.5),
          ),
        ],
      ),
    );
  }
}
