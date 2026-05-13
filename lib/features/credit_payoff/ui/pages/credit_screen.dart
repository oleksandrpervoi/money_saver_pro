import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/number_format.dart';
import '../../cubit/credit_cubit.dart';
import '../widgets/credit_input_card.dart';

class CreditScreen extends StatelessWidget {
  const CreditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CreditCubit(),
      child: const _CreditBody(),
    );
  }
}

class _CreditBody extends StatelessWidget {
  const _CreditBody();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const CreditInputCard(),
            const SizedBox(height: 16),
            BlocBuilder<CreditCubit, CreditState>(
              builder: (context, state) {
                if (state is CreditError) {
                  return _ErrorBanner(message: state.message);
                }
                if (state is CreditCalculated) {
                  return _ResultCard(state: state);
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Error banner ─────────────────────────────────────────────────────────────

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.redAccent.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.5)),
      ),
      child: Text(
        message,
        style: const TextStyle(color: Colors.redAccent),
        textAlign: TextAlign.center,
      ),
    );
  }
}

// ─── Result card ──────────────────────────────────────────────────────────────

class _ResultCard extends StatelessWidget {
  final CreditCalculated state;
  const _ResultCard({required this.state});

  String _formatPayoffTime(int months) {
    if (months >= 9999) return 'Never (payment too low)';
    final years = months ~/ 12;
    final rem = months % 12;
    if (years == 0) return '$months months';
    if (rem == 0) return '$years ${years == 1 ? 'year' : 'years'}';
    return '$years ${years == 1 ? 'year' : 'years'}, $rem ${rem == 1 ? 'month' : 'months'}';
  }

  String _formatDate(DateTime d) =>
      '${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final byPayment = state.mode == LoanCalcMode.byPayment;

    return Card(
      elevation: 0,
      color: Colors.white.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Colors.white10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Hero number ───────────────────────────────────────────────
            Center(
              child: Column(
                children: [
                  Text(
                    byPayment ? 'TIME TO PAY OFF' : 'MONTHLY PAYMENT',
                    style: const TextStyle(
                      fontSize: 10,
                      letterSpacing: 2,
                      color: Colors.white38,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    byPayment
                        ? _formatPayoffTime(state.payoffMonths)
                        : formatCurrency(state.monthlyPayment),
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueAccent,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const Divider(color: Colors.white10, height: 32),

            // ── Breakdown rows ────────────────────────────────────────────
            if (byPayment)
              _ResultRow(
                label: 'Monthly Payment',
                value: formatCurrency(state.monthlyPayment),
              ),
            if (!byPayment)
              _ResultRow(
                label: 'Time to Pay Off',
                value: _formatPayoffTime(state.payoffMonths),
              ),
            const SizedBox(height: 12),
            _ResultRow(
              label: 'Total Interest',
              hint: 'Extra money you pay on top of the loan',
              value: formatCurrency(state.totalInterest),
              valueColor: Colors.orangeAccent,
            ),
            const SizedBox(height: 12),
            _ResultRow(
              label: 'Total Cost',
              hint: 'Your total out-of-pocket cost',
              value: formatCurrency(state.totalPayment),
            ),
            const SizedBox(height: 12),
            _ResultRow(
              label: 'Paid Off By',
              value: _formatDate(state.payoffDate),
              valueColor: Colors.lightGreen,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Result row ───────────────────────────────────────────────────────────────

class _ResultRow extends StatelessWidget {
  final String label;
  final String? hint;
  final String value;
  final Color? valueColor;

  const _ResultRow({
    required this.label,
    required this.value,
    this.hint,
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
                  style: const TextStyle(fontSize: 14, color: Colors.white70)),
              if (hint != null)
                Text(hint!,
                    style: TextStyle(
                        fontSize: 11, color: Colors.grey.shade500)),
            ],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: valueColor ?? Colors.white,
          ),
        ),
      ],
    );
  }
}
