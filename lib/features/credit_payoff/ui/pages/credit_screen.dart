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
      child: const _CreditView(),
    );
  }
}

class _CreditView extends StatelessWidget {
  const _CreditView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Debt & Credit'),
        centerTitle: true,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const CreditInputCard(),
              const SizedBox(height: 10),
              Expanded(
                child: BlocBuilder<CreditCubit, CreditState>(
                  builder: (context, state) {
                    if (state is CreditError) {
                      return Center(
                        child: Text(
                          state.message,
                          style: const TextStyle(color: Colors.redAccent),
                          textAlign: TextAlign.center,
                        ),
                      );
                    }
                    if (state is CreditLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (state is CreditCalculated) {
                      return Column(
                        children: [
                          _StatTile(
                            label: 'Monthly Bill',
                            sub: 'Fixed amount due each month',
                            value: formatCurrency(state.monthlyPayment),
                            color: Colors.blueAccent,
                          ),
                          _StatTile(
                            label: 'Total Interest',
                            sub: 'Money paid to the bank over time',
                            value: formatCurrency(state.totalInterest),
                            color: Colors.redAccent,
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8.0),
                            child: Text(
                              'REPAYMENT TIMELINE',
                              style: TextStyle(
                                fontSize: 12,
                                letterSpacing: 1.5,
                                color: Colors.white38,
                              ),
                            ),
                          ),
                          Expanded(
                            child: ListView.builder(
                              itemCount: state.schedule.length,
                              itemBuilder: (context, index) {
                                final s = state.schedule[index];
                                return ListTile(
                                  dense: true,
                                  leading: const Icon(Icons.event, size: 18),
                                  title: Text(
                                    '${s.date.year}-${s.date.month.toString().padLeft(2, '0')} '
                                    '| Balance: ${formatCurrency(s.remainingBalance)}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                  subtitle: Text(
                                    'Principal: ${formatCurrency(s.principal)} '
                                    '| Interest: ${formatCurrency(s.interest)}',
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    }
                    return const Center(
                      child: Text(
                        'Configure debt details to see the plan',
                        style: TextStyle(color: Colors.white38),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String sub;
  final String value;
  final Color color;

  const _StatTile({
    required this.label,
    required this.sub,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label, style: const TextStyle(fontSize: 14)),
      subtitle:
          Text(sub, style: const TextStyle(fontSize: 10, color: Colors.white54)),
      trailing: Text(
        value,
        style:
            TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18),
      ),
    );
  }
}
