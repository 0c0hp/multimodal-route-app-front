import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_preferences_provider.dart';

class MaxTransfersPage extends StatelessWidget {
  const MaxTransfersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('최대 환승 횟수'),
      ),
      body: Consumer<UserPreferencesProvider>(
        builder: (context, provider, child) {
          final currentMax = provider.preferences.maxTransfers;
          
          return ListView(
            children: [
              _buildOption(
                context: context,
                value: 1,
                label: '1회',
                isSelected: currentMax == 1,
                onTap: () {
                  provider.updateMaxTransfers(1);
                  Navigator.pop(context);
                },
              ),
              _buildOption(
                context: context,
                value: 2,
                label: '2회',
                isSelected: currentMax == 2,
                onTap: () {
                  provider.updateMaxTransfers(2);
                  Navigator.pop(context);
                },
              ),
              _buildOption(
                context: context,
                value: 3,
                label: '3회',
                isSelected: currentMax == 3,
                onTap: () {
                  provider.updateMaxTransfers(3);
                  Navigator.pop(context);
                },
              ),
              _buildOption(
                context: context,
                value: 99,
                label: '상관없음',
                isSelected: currentMax == 99,
                onTap: () {
                  provider.updateMaxTransfers(99);
                  Navigator.pop(context);
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOption({
    required BuildContext context,
    required int value,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return ListTile(
      title: Text(label),
      trailing: isSelected
          ? const Icon(Icons.check, color: Colors.blue)
          : null,
      onTap: onTap,
    );
  }
}