import 'package:flutter/material.dart';

class SummaryCard extends StatelessWidget {
  final double monthlyPayment;
  final String endDate;

  const SummaryCard({
    super.key,
    required this.monthlyPayment,
    required this.endDate,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: isDark ? Colors.blueGrey.shade800 : Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "Your Action Plan",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.blue.shade900,
              ),
            ),
            Divider(color: isDark ? Colors.white24 : Colors.blue.shade200),
            const SizedBox(height: 12),
            const Text(
              "Estimated Monthly Payment:",
              style: TextStyle(fontSize: 14),
            ),
            Text(
              "\$${monthlyPayment.toStringAsFixed(2)}",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.greenAccent : Colors.blue.shade900,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: isDark ? Colors.greenAccent : Colors.green,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "You will be debt-free by $endDate",
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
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
