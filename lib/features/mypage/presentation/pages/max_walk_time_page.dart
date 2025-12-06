import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_preferences_provider.dart';

class MaxWalkTimePage extends StatelessWidget {
  const MaxWalkTimePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('최대 도보 시간'),
      ),
      body: Consumer<UserPreferencesProvider>(
        builder: (context, provider, child) {
          final currentMax = provider.preferences.maxWalkMinutes;
          
          return ListView(
            children: [
              _buildOption(
                context: context,
                value: 3,
                label: '3분 이내',
                isSelected: currentMax == 3,
                onTap: () {
                  provider.updateMaxWalkMinutes(3);
                  Navigator.pop(context);
                },
              ),
              _buildOption(
                context: context,
                value: 5,
                label: '5분 이내',
                isSelected: currentMax == 5,
                onTap: () {
                  provider.updateMaxWalkMinutes(5);
                  Navigator.pop(context);
                },
              ),
              _buildOption(
                context: context,
                value: 10,
                label: '10분 이내',
                isSelected: currentMax == 10,
                onTap: () {
                  provider.updateMaxWalkMinutes(10);
                  Navigator.pop(context);
                },
              ),
              _buildOption(
                context: context,
                value: 15,
                label: '15분 이내',
                isSelected: currentMax == 15,
                onTap: () {
                  provider.updateMaxWalkMinutes(15);
                  Navigator.pop(context);
                },
              ),
              _buildOption(
                context: context,
                value: 99,
                label: '상관없음',
                isSelected: currentMax == 99,
                onTap: () {
                  provider.updateMaxWalkMinutes(99);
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