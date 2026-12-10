import 'package:flutter/material.dart';

import '../utils/app_utils.dart';

class NetSummaryScreen extends StatelessWidget {
  final String monthLabel;
  final List<String> institutions;
  final int Function(String inst) countFor;
  final double Function(String inst) totalFor;
  final int Function(String inst) minutesFor;
  final double net;

  const NetSummaryScreen({
    super.key,
    required this.monthLabel,
    required this.institutions,
    required this.countFor,
    required this.totalFor,
    required this.minutesFor,
    required this.net,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('صافي الثمن — $monthLabel')),
      body: Column(
        children: [
          Expanded(
            child: institutions.isEmpty
                ? const Center(child: Text('لا توجد مؤسسات مسجلة'))
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: institutions.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (_, i) {
                      final name = institutions[i];
                      final count = countFor(name);
                      final mins = minutesFor(name);
                      return ListTile(
                        leading: const Icon(
                          Icons.account_balance_outlined,
                          color: ink,
                        ),
                        title: Text(
                          name,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          '$count حصة  •  ${fmtDuration(mins)}',
                          style: const TextStyle(color: Colors.black54),
                        ),
                        trailing: Text(
                          fmt(totalFor(name)),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            color: ink,
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  const Text(
                    'المجموع الكلي',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    fmt(net),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
