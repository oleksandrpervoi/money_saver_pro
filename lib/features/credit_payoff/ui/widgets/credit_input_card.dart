import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/credit_cubit.dart';

class CreditInputCard extends StatefulWidget {
  const CreditInputCard({super.key});

  @override
  State<CreditInputCard> createState() => _CreditInputCardState();
}

class _CreditInputCardState extends State<CreditInputCard> {
  LoanCalcMode _mode = LoanCalcMode.byPayment;

  final _principalController = TextEditingController();
  final _rateController = TextEditingController();
  final _monthlyPaymentController = TextEditingController();
  final _customMonthsController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  int? _selectedTermMonths; // for byTerm quick-select
  bool _showCustomMonths = false;

  @override
  void dispose() {
    _principalController.dispose();
    _rateController.dispose();
    _monthlyPaymentController.dispose();
    _customMonthsController.dispose();
    super.dispose();
  }

  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _calculate() {
    final principal = double.tryParse(_principalController.text.trim());
    final rate = double.tryParse(_rateController.text.trim());

    if (principal == null || principal <= 0) {
      _showError('Enter a valid loan amount');
      return;
    }
    if (rate == null || rate < 0 || rate >= 100) {
      _showError('Enter a valid interest rate (0–99%)');
      return;
    }

    if (_mode == LoanCalcMode.byPayment) {
      final payment = double.tryParse(_monthlyPaymentController.text.trim());
      if (payment == null || payment <= 0) {
        _showError('Enter a valid monthly payment');
        return;
      }
      context.read<CreditCubit>().calculateByPayment(
            principal: principal,
            annualRate: rate,
            monthlyPayment: payment,
            startDate: _selectedDate,
          );
    } else {
      int? months = _selectedTermMonths;
      if (_showCustomMonths) {
        months = int.tryParse(_customMonthsController.text.trim());
      }
      if (months == null || months <= 0 || months > 600) {
        _showError('Select or enter a valid payoff time');
        return;
      }
      context.read<CreditCubit>().calculateByTerm(
            principal: principal,
            annualRate: rate,
            termMonths: months,
            startDate: _selectedDate,
          );
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.redAccent,
    ));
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
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Mode toggle ───────────────────────────────────────────────
            SegmentedButton<LoanCalcMode>(
              segments: const [
                ButtonSegment(
                  value: LoanCalcMode.byPayment,
                  label: Text('Monthly Payment'),
                  icon: Icon(Icons.payments_outlined, size: 16),
                ),
                ButtonSegment(
                  value: LoanCalcMode.byTerm,
                  label: Text('Payoff Time'),
                  icon: Icon(Icons.timer_outlined, size: 16),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (s) => setState(() {
                _mode = s.first;
                _showCustomMonths = false;
              }),
              style: const ButtonStyle(
                visualDensity: VisualDensity.compact,
              ),
            ),
            const SizedBox(height: 20),

            // ── Loan Amount ───────────────────────────────────────────────
            _LoanField(
              controller: _principalController,
              label: 'Loan Amount (\$)',
              hint: 'How much you owe right now',
              icon: Icons.attach_money,
              decimal: true,
            ),
            const SizedBox(height: 14),

            // ── Interest Rate ─────────────────────────────────────────────
            _LoanField(
              controller: _rateController,
              label: 'Interest Rate (%)',
              hint: 'Your yearly interest rate — check your card or loan',
              icon: Icons.percent,
              decimal: true,
            ),
            const SizedBox(height: 14),

            // ── Mode-specific third field ─────────────────────────────────
            if (_mode == LoanCalcMode.byPayment) ...[
              _LoanField(
                controller: _monthlyPaymentController,
                label: 'Monthly Payment (\$)',
                hint: 'What you can afford to pay each month',
                icon: Icons.calendar_month_outlined,
                decimal: true,
              ),
            ] else ...[
              _TermSelector(
                selectedMonths: _selectedTermMonths,
                showCustom: _showCustomMonths,
                customController: _customMonthsController,
                onQuickSelect: (m) => setState(() {
                  _selectedTermMonths = m;
                  _showCustomMonths = false;
                }),
                onCustomTap: () => setState(() {
                  _selectedTermMonths = null;
                  _showCustomMonths = true;
                }),
              ),
            ],
            const SizedBox(height: 14),

            // ── Start Date ────────────────────────────────────────────────
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white10),
              ),
              child: ListTile(
                dense: true,
                leading: const Icon(Icons.calendar_month,
                    color: Colors.blueAccent, size: 20),
                title: Text(
                  'Start: ${_selectedDate.month.toString().padLeft(2, '0')}/'
                  '${_selectedDate.day.toString().padLeft(2, '0')}/'
                  '${_selectedDate.year}',
                  style: const TextStyle(fontSize: 14),
                ),
                trailing: TextButton(
                  onPressed: _pickDate,
                  child: const Text('CHANGE'),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Calculate button ──────────────────────────────────────────
            FilledButton(
              onPressed: _calculate,
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                backgroundColor: Colors.blueAccent,
              ),
              child: const Text(
                'CALCULATE',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Reusable field widget ────────────────────────────────────────────────────

class _LoanField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool decimal;

  const _LoanField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.decimal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          keyboardType:
              TextInputType.numberWithOptions(decimal: decimal),
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(icon),
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            hint,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
          ),
        ),
      ],
    );
  }
}

// ─── Term quick-select ────────────────────────────────────────────────────────

class _TermSelector extends StatelessWidget {
  final int? selectedMonths;
  final bool showCustom;
  final TextEditingController customController;
  final ValueChanged<int> onQuickSelect;
  final VoidCallback onCustomTap;

  static const _options = [
    (label: '6 mo', months: 6),
    (label: '1 yr', months: 12),
    (label: '2 yr', months: 24),
    (label: '3 yr', months: 36),
    (label: '5 yr', months: 60),
  ];

  const _TermSelector({
    required this.selectedMonths,
    required this.showCustom,
    required this.customController,
    required this.onQuickSelect,
    required this.onCustomTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pay off in',
          style: TextStyle(fontSize: 14, color: Colors.white70),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ..._options.map((o) {
              final selected = !showCustom && selectedMonths == o.months;
              return ChoiceChip(
                label: Text(o.label),
                selected: selected,
                onSelected: (_) => onQuickSelect(o.months),
                selectedColor: Colors.blueAccent.withValues(alpha: 0.3),
                labelStyle: TextStyle(
                  color: selected ? Colors.blueAccent : Colors.white70,
                  fontWeight:
                      selected ? FontWeight.bold : FontWeight.normal,
                ),
              );
            }),
            ChoiceChip(
              label: const Text('Custom'),
              selected: showCustom,
              onSelected: (_) => onCustomTap(),
              selectedColor: Colors.blueAccent.withValues(alpha: 0.3),
              labelStyle: TextStyle(
                color: showCustom ? Colors.blueAccent : Colors.white70,
                fontWeight:
                    showCustom ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
        if (showCustom) ...[
          const SizedBox(height: 10),
          TextField(
            controller: customController,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Months',
              prefixIcon: Icon(Icons.timer_outlined),
              border: OutlineInputBorder(),
            ),
          ),
        ],
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            'How long you want to take to pay it off',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
          ),
        ),
      ],
    );
  }
}
