import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/credit_cubit.dart';
import '../../models/credit_model.dart';

class CreditInputCard extends StatefulWidget {
  const CreditInputCard({super.key});

  @override
  State<CreditInputCard> createState() => _CreditInputCardState();
}

class _CreditInputCardState extends State<CreditInputCard> {
  final _formKey = GlobalKey<FormState>();
  final _principalController = TextEditingController();
  final _rateController = TextEditingController();
  final _termController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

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
    if (_formKey.currentState!.validate()) {
      final model = CreditModel(
        principal: double.parse(_principalController.text),
        annualInterestRate: double.parse(_rateController.text),
        termInMonths: int.parse(_termController.text),
        startDate: _selectedDate,
      );
      context.read<CreditCubit>().calculate(model);
    }
  }

  String? _validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    final parsed = double.tryParse(value);
    if (parsed == null) return 'Enter a valid number';
    if (parsed <= 0) return 'Must be greater than 0';
    return null;
  }

  String? _validateRate(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    final parsed = double.tryParse(value);
    if (parsed == null) return 'Enter a valid number';
    if (parsed < 0) return 'Must be 0 or greater';
    if (parsed >= 100) return 'Must be less than 100%';
    return null;
  }

  String? _validateTerm(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    final parsed = int.tryParse(value);
    if (parsed == null) return 'Enter a whole number';
    if (parsed <= 0) return 'Must be at least 1 month';
    if (parsed > 600) return 'Max 600 months (50 years)';
    return null;
  }

  @override
  void dispose() {
    _principalController.dispose();
    _rateController.dispose();
    _termController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _principalController,
                decoration: const InputDecoration(
                  labelText: 'Debt Amount (\$)',
                  prefixIcon: Icon(Icons.money_off),
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: _validateAmount,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _rateController,
                      decoration: const InputDecoration(
                        labelText: 'Rate (%)',
                        prefixIcon: Icon(Icons.percent),
                      ),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      validator: _validateRate,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _termController,
                      decoration: const InputDecoration(
                        labelText: 'Duration (Months)',
                        prefixIcon: Icon(Icons.timer),
                      ),
                      keyboardType: TextInputType.number,
                      validator: _validateTerm,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListTile(
                  leading:
                      const Icon(Icons.calendar_month, color: Colors.blueAccent),
                  title: Text(
                    'Start Date: ${_selectedDate.year}-'
                    '${_selectedDate.month.toString().padLeft(2, '0')}-'
                    '${_selectedDate.day.toString().padLeft(2, '0')}',
                    style: const TextStyle(fontSize: 14),
                  ),
                  trailing: TextButton(
                    onPressed: _pickDate,
                    child: const Text('CHANGE DATE'),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _calculate,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                ),
                child: const Text(
                  'GENERATE REPAYMENT PLAN',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
