import 'package:flutter/material.dart';

import '../utils/app_utils.dart';

class AppDrawer extends StatelessWidget {
  final List<String> institutions;
  final String? selected;
  final String monthLabel;
  final double Function(String inst) totalFor;
  final double net;
  final ValueChanged<String> onSelect;
  final VoidCallback onAddInstitution;
  final ValueChanged<String> onDeleteInstitution;
  final VoidCallback onOpenNet;

  const AppDrawer({
    super.key,
    required this.institutions,
    required this.selected,
    required this.monthLabel,
    required this.totalFor,
    required this.net,
    required this.onSelect,
    required this.onAddInstitution,
    required this.onDeleteInstitution,
    required this.onOpenNet,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: soft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 26,
                    backgroundColor: Color(0xFFF5EEDC),
                    child: Icon(Icons.menu_book, color: ink),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'مذكرتي المالية',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        monthLabel,
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                children: [
                  ...institutions.map(
                    (n) => ListTile(
                      leading: const Icon(Icons.account_balance_outlined),
                      title: Text(n, style: const TextStyle(fontSize: 17)),
                      trailing: Text(fmt(totalFor(n))),
                      selected: n == selected,
                      selectedTileColor: soft,
                      onTap: () {
                        onSelect(n);
                        Navigator.pop(context);
                      },
                      onLongPress: () => onDeleteInstitution(n),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(
                      Icons.add_business_outlined,
                      color: ink,
                    ),
                    title: const Text(
                      'إضافة مؤسسة',
                      style: TextStyle(color: ink),
                    ),
                    onTap: onAddInstitution,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.all(18),
                    textStyle: const TextStyle(fontSize: 17),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    onOpenNet();
                  },
                  icon: const Icon(Icons.calculate_outlined),
                  label: Text('صافي الثمن: ${fmt(net)}'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
