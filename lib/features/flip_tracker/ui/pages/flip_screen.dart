import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flip Calculator'),
        centerTitle: true,
      ),
      body: GestureDetector(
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

  void _onSaveTap(BuildContext context) {
    final historyCubit = context.read<FlipHistoryCubit>();
    if (historyCubit.count >= _freeTierLimit) {
      _showUpgradeSheet(context);
    } else {
      _showSaveSheet(context, historyCubit);
    }
  }

  void _showSaveSheet(BuildContext context, FlipHistoryCubit historyCubit) {
    final category = state.category;
    final titleController = TextEditingController(
      text: '${category.emoji} ${category.label}',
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
                            ? '${category.emoji} ${category.label}'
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
                  value: formatCurrency(state.grossProfit),
                  valueColor:
                      state.grossProfit >= 0 ? Colors.white : Colors.redAccent,
                ),
                const _Divider(),
                _MetricRow(
                  label: 'Tax / Fees Paid',
                  value: formatCurrency(state.taxPaid),
                  valueColor: Colors.orangeAccent,
                ),
                const _Divider(),
                _MetricRow(
                  label: 'ROI',
                  value: formatPercent(state.roi),
                  valueColor: state.dealRating.color,
                ),
                const _Divider(),
                _MetricRow(
                  label: 'Profit Margin',
                  value: formatPercent(state.margin),
                ),
                const _Divider(),
                _MetricRow(
                  label: 'Break-Even Price',
                  value: _breakEvenLabel(state.breakEven),
                  valueColor: Colors.white60,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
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

// ─── Deal Rating Banner with JACKPOT pulse animation ──────────────────────────

class _DealRatingBanner extends StatefulWidget {
  final DealRating rating;

  const _DealRatingBanner({required this.rating});

  @override
  State<_DealRatingBanner> createState() => _DealRatingBannerState();
}

class _DealRatingBannerState extends State<_DealRatingBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _pulse = Tween<double>(begin: 0.55, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    if (widget.rating.isJackpot) _controller.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_DealRatingBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.rating.isJackpot) {
      _controller.repeat(reverse: true);
    } else {
      _controller
        ..stop()
        ..value = 1.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.rating.color;
    final banner = Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 2),
      ),
      child: Text(
        widget.rating.label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: color,
          letterSpacing: 1.2,
        ),
      ),
    );

    if (widget.rating.isJackpot) {
      return AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) =>
            Opacity(opacity: _pulse.value, child: child),
        child: banner,
      );
    }
    return banner;
  }
}

// ─── Shared widgets ───────────────────────────────────────────────────────────

class _MetricRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _MetricRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 14)),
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
