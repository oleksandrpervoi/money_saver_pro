import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/number_format.dart';
import '../../cubit/household_cubit.dart';
import '../../models/custom_expense.dart';
import '../../models/household_model.dart';
import '../../repositories/household_repository.dart';
import '../widgets/budget_section_card.dart';

class HouseholdScreen extends StatelessWidget {
  const HouseholdScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HouseholdCubit(HouseholdRepository()),
      child: const _HouseholdBody(),
    );
  }
}

// ─── Body ─────────────────────────────────────────────────────────────────────

class _HouseholdBody extends StatefulWidget {
  const _HouseholdBody();

  @override
  State<_HouseholdBody> createState() => _HouseholdBodyState();
}

class _HouseholdBodyState extends State<_HouseholdBody> {
  // Housing
  late final TextEditingController _rent;
  late final TextEditingController _mortgage;
  late final TextEditingController _propertyTax;
  late final TextEditingController _homeInsurance;
  // Utilities
  late final TextEditingController _electricity;
  late final TextEditingController _gas;
  late final TextEditingController _water;
  late final TextEditingController _internet;
  late final TextEditingController _phone;
  // Transportation
  late final TextEditingController _carPayment;
  late final TextEditingController _carInsurance;
  late final TextEditingController _fuel;
  late final TextEditingController _publicTransit;
  // Food
  late final TextEditingController _groceries;
  late final TextEditingController _diningOut;

  final List<_CustomRow> _customRows = [];
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final b = context.read<HouseholdCubit>().state.budget;
      _rent = _ctrl(b.rent);
      _mortgage = _ctrl(b.mortgage);
      _propertyTax = _ctrl(b.propertyTax);
      _homeInsurance = _ctrl(b.homeInsurance);
      _electricity = _ctrl(b.electricity);
      _gas = _ctrl(b.gas);
      _water = _ctrl(b.water);
      _internet = _ctrl(b.internet);
      _phone = _ctrl(b.phone);
      _carPayment = _ctrl(b.carPayment);
      _carInsurance = _ctrl(b.carInsurance);
      _fuel = _ctrl(b.fuel);
      _publicTransit = _ctrl(b.publicTransit);
      _groceries = _ctrl(b.groceries);
      _diningOut = _ctrl(b.diningOut);
      for (final e in b.customExpenses) {
        _customRows.add(_CustomRow.fromExpense(e, _onChange));
      }
    }
  }

  TextEditingController _ctrl(double v) {
    final c = TextEditingController(text: v == 0 ? '' : v.toStringAsFixed(0));
    c.addListener(_onChange);
    return c;
  }

  double _parse(TextEditingController c) =>
      double.tryParse(c.text.trim()) ?? 0;

  void _onChange() {
    final model = HouseholdModel(
      rent: _parse(_rent),
      mortgage: _parse(_mortgage),
      propertyTax: _parse(_propertyTax),
      homeInsurance: _parse(_homeInsurance),
      electricity: _parse(_electricity),
      gas: _parse(_gas),
      water: _parse(_water),
      internet: _parse(_internet),
      phone: _parse(_phone),
      carPayment: _parse(_carPayment),
      carInsurance: _parse(_carInsurance),
      fuel: _parse(_fuel),
      publicTransit: _parse(_publicTransit),
      groceries: _parse(_groceries),
      diningOut: _parse(_diningOut),
      customExpenses: _customRows.map((r) => r.toExpense()).toList(),
    );
    context.read<HouseholdCubit>().update(model);
  }

  void _addCustomRow() {
    setState(() {
      _customRows.add(_CustomRow.empty(_onChange));
    });
    _onChange();
  }

  void _removeCustomRow(_CustomRow row) {
    setState(() {
      row.dispose();
      _customRows.remove(row);
    });
    _onChange();
  }

  @override
  void dispose() {
    _rent.dispose();
    _mortgage.dispose();
    _propertyTax.dispose();
    _homeInsurance.dispose();
    _electricity.dispose();
    _gas.dispose();
    _water.dispose();
    _internet.dispose();
    _phone.dispose();
    _carPayment.dispose();
    _carInsurance.dispose();
    _fuel.dispose();
    _publicTransit.dispose();
    _groceries.dispose();
    _diningOut.dispose();
    for (final r in _customRows) {
      r.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Housing ───────────────────────────────────────────────────
            BudgetSectionCard(
              title: 'Housing',
              icon: Icons.home_outlined,
              children: [
                _BudgetField(controller: _rent, label: 'Rent', hint: 'Monthly rent payment'),
                _BudgetField(controller: _mortgage, label: 'Mortgage', hint: 'Monthly principal + interest'),
                _BudgetField(controller: _propertyTax, label: 'Property Tax', hint: 'Monthly portion (annual ÷ 12)'),
                _BudgetField(controller: _homeInsurance, label: 'Home Insurance', hint: 'Home or renter\'s insurance'),
              ],
            ),
            const SizedBox(height: 12),

            // ── Utilities ─────────────────────────────────────────────────
            BudgetSectionCard(
              title: 'Utilities',
              icon: Icons.bolt_outlined,
              children: [
                _BudgetField(controller: _electricity, label: 'Electricity', hint: 'Average monthly electric bill'),
                _BudgetField(controller: _gas, label: 'Gas', hint: 'Heating and cooking gas'),
                _BudgetField(controller: _water, label: 'Water', hint: 'Water and sewer service'),
                _BudgetField(controller: _internet, label: 'Internet', hint: 'Home broadband'),
                _BudgetField(controller: _phone, label: 'Phone', hint: 'Mobile plan'),
              ],
            ),
            const SizedBox(height: 12),

            // ── Transportation ────────────────────────────────────────────
            BudgetSectionCard(
              title: 'Transportation',
              icon: Icons.directions_car_outlined,
              children: [
                _BudgetField(controller: _carPayment, label: 'Car Payment', hint: 'Auto loan or lease'),
                _BudgetField(controller: _carInsurance, label: 'Car Insurance', hint: 'Auto insurance premium'),
                _BudgetField(controller: _fuel, label: 'Fuel', hint: 'Gas or EV charging per month'),
                _BudgetField(controller: _publicTransit, label: 'Public Transit', hint: 'Bus, subway, or train passes'),
              ],
            ),
            const SizedBox(height: 12),

            // ── Food ──────────────────────────────────────────────────────
            BudgetSectionCard(
              title: 'Food',
              icon: Icons.shopping_cart_outlined,
              children: [
                _BudgetField(controller: _groceries, label: 'Groceries', hint: 'Supermarket and household supplies'),
                _BudgetField(controller: _diningOut, label: 'Dining Out', hint: 'Restaurants, takeout, delivery'),
              ],
            ),
            const SizedBox(height: 12),

            // ── Custom ────────────────────────────────────────────────────
            BudgetSectionCard(
              title: 'Custom',
              icon: Icons.add_circle_outline,
              children: [
                ..._customRows.map((row) => _CustomExpenseRow(
                      row: row,
                      onRemove: () => _removeCustomRow(row),
                    )),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _addCustomRow,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add expense'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.blueAccent,
                    side: const BorderSide(color: Colors.blueAccent),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Totals ────────────────────────────────────────────────────
            BlocBuilder<HouseholdCubit, HouseholdState>(
              builder: (context, state) => _TotalsCard(budget: state.budget),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ─── Field widget ─────────────────────────────────────────────────────────────

class _BudgetField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;

  const _BudgetField({
    required this.controller,
    required this.label,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: controller,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: label,
              prefixText: '\$ ',
              border: const OutlineInputBorder(),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
      ),
    );
  }
}

// ─── Custom expense row ───────────────────────────────────────────────────────

class _CustomExpenseRow extends StatelessWidget {
  final _CustomRow row;
  final VoidCallback onRemove;

  const _CustomExpenseRow({required this.row, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: TextField(
              controller: row.nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: TextField(
              controller: row.amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: '\$ ',
                border: OutlineInputBorder(),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            onPressed: onRemove,
            icon: const Icon(Icons.remove_circle_outline,
                color: Colors.redAccent, size: 22),
            tooltip: 'Remove',
          ),
        ],
      ),
    );
  }
}

// ─── Totals card ──────────────────────────────────────────────────────────────

class _TotalsCard extends StatelessWidget {
  final HouseholdModel budget;

  const _TotalsCard({required this.budget});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.blueAccent.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.blueAccent.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'ESTIMATED BUDGET',
              style: TextStyle(
                fontSize: 10,
                letterSpacing: 2,
                color: Colors.white38,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      const Text(
                        'Monthly',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white54,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatCurrency(budget.monthlyTotal),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.blueAccent,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 48,
                  color: Colors.white10,
                ),
                Expanded(
                  child: Column(
                    children: [
                      const Text(
                        'Annual',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white54,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatCurrency(budget.annualTotal),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Custom row helper ────────────────────────────────────────────────────────

class _CustomRow {
  final String id;
  final TextEditingController nameController;
  final TextEditingController amountController;

  _CustomRow({
    required this.id,
    required this.nameController,
    required this.amountController,
  });

  factory _CustomRow.empty(VoidCallback onChange) {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final name = TextEditingController()..addListener(onChange);
    final amount = TextEditingController()..addListener(onChange);
    return _CustomRow(id: id, nameController: name, amountController: amount);
  }

  factory _CustomRow.fromExpense(CustomExpense e, VoidCallback onChange) {
    final name = TextEditingController(text: e.name)..addListener(onChange);
    final amount = TextEditingController(
      text: e.amount == 0 ? '' : e.amount.toStringAsFixed(0),
    )..addListener(onChange);
    return _CustomRow(id: e.id, nameController: name, amountController: amount);
  }

  CustomExpense toExpense() => CustomExpense(
        id: id,
        name: nameController.text.trim(),
        amount: double.tryParse(amountController.text.trim()) ?? 0,
      );

  void dispose() {
    nameController.dispose();
    amountController.dispose();
  }
}
