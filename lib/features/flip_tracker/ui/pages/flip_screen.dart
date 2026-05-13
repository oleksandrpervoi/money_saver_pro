import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/utils/number_format.dart';
import '../../cubit/flip_cubit.dart';
import '../../cubit/flip_history_cubit.dart';
import '../../models/flip_model.dart';
import '../../models/flip_record.dart';
import '../deal_rating_style.dart';
import '../widgets/flip_input_form.dart';

const _freeTierLimit = 5;

class FlipScreen extends StatelessWidget {
  const FlipScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FlipCubit(),
      child: const _FlipView(),
    );
  }
}

// ─── View ─────────────────────────────────────────────────────────────────────

class _FlipView extends StatefulWidget {
  const _FlipView();

  @override
  State<_FlipView> createState() => _FlipViewState();
}

class _FlipViewState extends State<_FlipView> {
  final _scrollController = ScrollController();
  bool _hasScrolledToResults = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToResults() {
    if (_hasScrolledToResults) return;
    _hasScrolledToResults = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: BlocListener<FlipCubit, FlipState>(
          listenWhen: (prev, curr) =>
              prev is FlipInitial && curr is FlipCalculated,
          listener: (context, state) => _scrollToResults(),
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const FlipInputForm(),
                const SizedBox(height: 20),
                BlocBuilder<FlipCubit, FlipState>(
                  builder: (context, state) {
                    if (state is FlipCalculated) {
                      return _FlipResults(state: state);
                    }
                    return const _EmptyState();
                  },
                ),
              ],
            ),
          ),
        ),
    );
  }
}

// ─── Results ──────────────────────────────────────────────────────────────────

class _FlipResults extends StatelessWidget {
  final FlipCalculated state;

  const _FlipResults({required this.state});

  String _breakEvenLabel(double value) =>
      value == double.infinity ? 'N/A (100% fee)' : formatCurrency(value);

  void _shareFlip(BuildContext context) {
    final rating = state.dealRating;

    final lines = [
      rating.label,
      '',
      'Purchase:      ${formatCurrency(state.model.purchasePrice)}',
      if (state.model.expenses > 0)
        'Expenses:      ${formatCurrency(state.model.expenses)}',
      'Sale Price:    ${formatCurrency(state.model.salePrice)}',
      if (state.taxPaid > 0)
        'Fees / Tax:    ${formatCurrency(state.taxPaid)}',
      '',
      'NET PROFIT:    ${formatCurrency(state.netProfit)}',
      'ROI:           ${formatPercent(state.roi)}',
      'Profit Margin: ${formatPercent(state.margin)}',
      '',
      'Calculated with Money Saver Pro',
    ];

    final box = context.findRenderObject() as RenderBox?;
    SharePlus.instance.share(
      ShareParams(
        text: lines.join('\n'),
        subject: 'Flip result — ${formatCurrency(state.netProfit)} profit',
        sharePositionOrigin:
            box != null ? box.localToGlobal(Offset.zero) & box.size : null,
      ),
    );
  }

  void _onSaveTap(BuildContext context) {
    final historyCubit = context.read<FlipHistoryCubit>();
    if (historyCubit.count >= _freeTierLimit) {
      _showUpgradeSheet(context);
    } else {
      _showSaveSheet(context, historyCubit);
    }
  }

  void _showSaveSheet(BuildContext context, FlipHistoryCubit historyCubit) {
    final titleController = TextEditingController(
      text: state.dealRating.label,
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1E2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Save Flip',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: titleController,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Flip title',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () async {
                        final title = titleController.text.trim().isEmpty
                            ? state.dealRating.label
                            : titleController.text.trim();
                        final record = FlipRecord.fromModel(
                          id: const Uuid().v4(),
                          title: title,
                          model: state.model,
                        );
                        await historyCubit.save(record);
                        if (context.mounted) {
                          Navigator.pop(sheetContext);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Saved "$title"'),
                              behavior: SnackBarBehavior.floating,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                      child: const Text('Save'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showUpgradeSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1E1E2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 48, color: Colors.amber),
              const SizedBox(height: 16),
              const Text(
                'FREE limit reached',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Free accounts can save up to $_freeTierLimit flips.\nUpgrade to PRO for unlimited history.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white60, height: 1.5),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => Navigator.pop(sheetContext),
                icon: const Icon(Icons.star),
                label: const Text('Upgrade to PRO — \$4.99/mo'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(sheetContext),
                child: const Text('Not now'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final profitColor =
        state.netProfit >= 0 ? Colors.greenAccent : Colors.redAccent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DealRatingBanner(rating: state.dealRating),
        const SizedBox(height: 24),
        // Net Profit — large, prominent
        Column(
          children: [
            const Text(
              'NET PROFIT',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 2,
                color: Colors.white54,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              formatCurrency(state.netProfit),
              style: TextStyle(
                fontSize: 44,
                fontWeight: FontWeight.bold,
                color: profitColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        // Metrics breakdown card
        Card(
          elevation: 0,
          color: Colors.white.withValues(alpha: 0.05),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Colors.white10),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              children: [
                _MetricRow(
                  label: 'Gross Profit',
                  hint: 'Total income before taxes and fees',
                  value: formatCurrency(state.grossProfit),
                  valueColor:
                      state.grossProfit >= 0 ? Colors.white : Colors.redAccent,
                ),
                const _Divider(),
                _MetricRow(
                  label: 'Tax / Fees Paid',
                  hint: 'Amount deducted from sale (taxes, platform fees)',
                  value: formatCurrency(state.taxPaid),
                  valueColor: Colors.orangeAccent,
                ),
                const _Divider(),
                _MetricRow(
                  label: 'ROI',
                  hint: 'Return on investment — profit relative to money invested',
                  value: formatPercent(state.roi),
                  valueColor: state.dealRating.color,
                ),
                const _Divider(),
                _MetricRow(
                  label: 'Profit Margin',
                  hint: 'How much of the sale price is your profit',
                  value: formatPercent(state.margin),
                ),
                const _Divider(),
                _MetricRow(
                  label: 'Break-Even Price',
                  hint: 'Minimum sale price to avoid losing money',
                  value: _breakEvenLabel(state.breakEven),
                  valueColor: Colors.white60,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Share button
        OutlinedButton.icon(
          onPressed: () => _shareFlip(context),
          icon: const Icon(Icons.share_outlined),
          label: const Text('Share Result'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 48),
            side: const BorderSide(color: Colors.white24),
          ),
        ),
        const SizedBox(height: 10),
        // Save button — adapts to FREE tier usage
        BlocBuilder<FlipHistoryCubit, FlipHistoryState>(
          builder: (context, historyState) {
            final count =
                (historyState as FlipHistoryLoaded).records.length;
            final atLimit = count >= _freeTierLimit;
            final progress = (count / _freeTierLimit).clamp(0.0, 1.0);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                atLimit
                    ? FilledButton.icon(
                        onPressed: () => _onSaveTap(context),
                        icon: const Icon(Icons.lock_outline),
                        label: const Text('Upgrade to Save More'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          backgroundColor: Colors.amber,
                          foregroundColor: Colors.black,
                        ),
                      )
                    : OutlinedButton.icon(
                        onPressed: () => _onSaveTap(context),
                        icon: const Icon(Icons.bookmark_add_outlined),
                        label: Text(
                            'Save Flip  ·  $count / $_freeTierLimit free'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          side: const BorderSide(color: Colors.white24),
                        ),
                      ),
                if (count > 0) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 4,
                      backgroundColor: Colors.white10,
                      valueColor: AlwaysStoppedAnimation(
                        atLimit ? Colors.amber : Colors.blueAccent,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    atLimit
                        ? 'Free limit reached — PRO unlocks unlimited history'
                        : '${_freeTierLimit - count} free ${_freeTierLimit - count == 1 ? 'save' : 'saves'} remaining',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: atLimit ? Colors.amber : Colors.white38,
                    ),
                  ),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

// ─── Deal Rating Banner ───────────────────────────────────────────────────────

class _DealRatingBanner extends StatelessWidget {
  final DealRating rating;

  const _DealRatingBanner({required this.rating});

  @override
  Widget build(BuildContext context) {
    final color = rating.color;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            rating.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            rating.subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: color.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Shared widgets ───────────────────────────────────────────────────────────

class _MetricRow extends StatelessWidget {
  final String label;
  final String hint;
  final String value;
  final Color? valueColor;

  const _MetricRow({
    required this.label,
    required this.hint,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(color: Colors.white70, fontSize: 14)),
              Text(hint,
                  style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 11,
                      fontWeight: FontWeight.normal)),
            ],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: valueColor ?? Colors.white,
          ),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) =>
      const Divider(color: Colors.white10, height: 24);
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 40),
      child: Text(
        'Enter purchase and sale price\nto see your flip results',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white38, fontSize: 14, height: 1.6),
      ),
    );
  }
}
