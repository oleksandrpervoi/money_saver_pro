import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/flip_cubit.dart';
import '../../cubit/flip_draft_cubit.dart';
import '../../models/flip_model.dart';
import '../../models/flip_platform.dart';
import '../../../settings/cubit/settings_cubit.dart';

class FlipInputForm extends StatefulWidget {
  const FlipInputForm({super.key});

  @override
  State<FlipInputForm> createState() => _FlipInputFormState();
}

class _FlipInputFormState extends State<FlipInputForm> {
  final _formKey = GlobalKey<FormState>();
  final _purchaseController = TextEditingController();
  final _saleController = TextEditingController();
  final _expensesController = TextEditingController();
  final _taxController = TextEditingController();

  FlipPlatform? _selectedPlatform;
  double _flatFee = 0.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final defaultPlatform =
          context.read<SettingsCubit>().state.defaultPlatform;
      if (defaultPlatform != null && mounted) {
        _onPlatformSelected(defaultPlatform);
      }
    });
  }

  void _applyDraft(FlipDraftCubit draftCubit) {
    final record = draftCubit.state.record;
    if (record == null) return;
    setState(() {
      _purchaseController.text = record.purchasePrice.toStringAsFixed(2);
      _saleController.text = record.salePrice.toStringAsFixed(2);
      _expensesController.text =
          record.expenses > 0 ? record.expenses.toStringAsFixed(2) : '';
      _taxController.text = record.taxRate > 0
          ? record.taxRate.toStringAsFixed(1)
          : '';
      _flatFee = record.flatFee;
      _selectedPlatform = null; // show fees as manual
    });
    draftCubit.clearDraft();
    _onChanged();
  }

  void _onChanged() {
    final model = FlipModel(
      purchasePrice: double.tryParse(_purchaseController.text) ?? 0,
      salePrice: double.tryParse(_saleController.text) ?? 0,
      expenses: double.tryParse(_expensesController.text) ?? 0,
      taxRate: double.tryParse(_taxController.text) ?? 0,
      flatFee: _flatFee,
    );
    context.read<FlipCubit>().calculate(model);
  }

  void _onPlatformSelected(FlipPlatform? platform) {
    setState(() {
      _selectedPlatform = platform;
      if (platform != null && !platform.isCustom) {
        _taxController.text = platform.percentFee.toStringAsFixed(0);
        _flatFee = platform.flatFee;
      } else {
        _taxController.clear();
        _flatFee = 0.0;
      }
    });
    _onChanged();
  }

  bool get _taxFieldReadOnly =>
      _selectedPlatform != null && !_selectedPlatform!.isCustom;

  String get _taxHelperText {
    if (_taxFieldReadOnly) {
      return '${_selectedPlatform!.name}: ${_selectedPlatform!.feeLabel}';
    }
    return 'State tax, auction fees, marketplace %, etc.';
  }

  // ── Validators ────────────────────────────────────────────────────────────

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    final parsed = double.tryParse(value);
    if (parsed == null) return 'Enter a valid number';
    if (parsed <= 0) return '$fieldName must be greater than 0';
    return null;
  }

  String? _validateOptionalNonNegative(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final parsed = double.tryParse(value);
    if (parsed == null) return 'Enter a valid number';
    if (parsed < 0) return 'Must be 0 or greater';
    return null;
  }

  String? _validateTaxRate(String? value) {
    if (_taxFieldReadOnly) return null;
    if (value == null || value.trim().isEmpty) return null;
    final parsed = double.tryParse(value);
    if (parsed == null) return 'Enter a valid number';
    if (parsed < 0) return 'Must be 0 or greater';
    if (parsed >= 100) return 'Must be less than 100%';
    return null;
  }

  @override
  void dispose() {
    _purchaseController.dispose();
    _saleController.dispose();
    _expensesController.dispose();
    _taxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<FlipDraftCubit, FlipDraftState>(
      listenWhen: (prev, curr) => curr.record != null && prev.record == null,
      listener: (context, state) =>
          _applyDraft(context.read<FlipDraftCubit>()),
      child: Card(
      elevation: 0,
      color: Colors.white.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Colors.white10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              // ── Purchase Price ───────────────────────────────────────────
              TextFormField(
                controller: _purchaseController,
                decoration: const InputDecoration(
                  labelText: 'Purchase Price (\$)',
                  prefixIcon: Icon(Icons.shopping_bag),
                  border: OutlineInputBorder(),
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => _onChanged(),
                validator: (v) => _validateRequired(v, 'Purchase price'),
              ),
              const SizedBox(height: 16),
              // ── Expenses ─────────────────────────────────────────────────
              TextFormField(
                controller: _expensesController,
                decoration: const InputDecoration(
                  labelText: 'Expenses (\$)',
                  helperText: 'Repairs, parts, shipping, etc.',
                  prefixIcon: Icon(Icons.build),
                  border: OutlineInputBorder(),
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => _onChanged(),
                validator: _validateOptionalNonNegative,
              ),
              const SizedBox(height: 16),
              // ── Sale Price ───────────────────────────────────────────────
              TextFormField(
                controller: _saleController,
                decoration: const InputDecoration(
                  labelText: 'Expected Sale Price (\$)',
                  prefixIcon: Icon(Icons.point_of_sale),
                  border: OutlineInputBorder(),
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => _onChanged(),
                validator: (v) => _validateRequired(v, 'Sale price'),
              ),
              const SizedBox(height: 16),
              // ── Platform ─────────────────────────────────────────────────
              DropdownButtonFormField<FlipPlatform?>(
                initialValue: _selectedPlatform,
                decoration: const InputDecoration(
                  labelText: 'Platform (optional)',
                  prefixIcon: Icon(Icons.storefront_outlined),
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem<FlipPlatform?>(
                    value: null,
                    child: Text('— Enter fees manually —'),
                  ),
                  ...FlipPlatforms.all.map((p) => DropdownMenuItem(
                        value: p,
                        child: Text('${p.name}  (${p.feeLabel})'),
                      )),
                ],
                onChanged: _onPlatformSelected,
              ),
              const SizedBox(height: 16),
              // ── Tax / Fees ───────────────────────────────────────────────
              TextFormField(
                controller: _taxController,
                readOnly: _taxFieldReadOnly,
                decoration: InputDecoration(
                  labelText: 'Tax / Fees (%)',
                  helperText: _taxHelperText,
                  prefixIcon: const Icon(Icons.receipt_long),
                  border: const OutlineInputBorder(),
                  filled: _taxFieldReadOnly,
                  fillColor: _taxFieldReadOnly
                      ? Colors.white.withValues(alpha: 0.05)
                      : null,
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => _onChanged(),
                validator: _validateTaxRate,
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

