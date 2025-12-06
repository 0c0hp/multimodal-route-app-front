import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_preferences_provider.dart';

class DefaultModePage extends StatelessWidget {
  const DefaultModePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('기본 모드'),
      ),
      body: Consumer<UserPreferencesProvider>(
        builder: (context, provider, child) {
          final currentMode = provider.preferences.defaultMode;
          
          return ListView(
            children: [
              _buildOption(
                context: context,
                value: 'custom',
                label: '맞춤형',
                description: 'AI가 상황에 맞게 추천',
                isSelected: currentMode == 'custom',
                onTap: () {
                  provider.updateDefaultMode('custom');
                  Navigator.pop(context);
                },
              ),
              _buildOption(
                context: context,
                value: 'fast',
                label: '빠르게',
                description: '시간 우선 경로',
                isSelected: currentMode == 'fast',
                onTap: () {
                  provider.updateDefaultMode('fast');
                  Navigator.pop(context);
                },
              ),
              _buildOption(
                context: context,
                value: 'cheap',
                label: '저렴하게',
                description: '비용 우선 경로',
                isSelected: currentMode == 'cheap',
                onTap: () {
                  provider.updateDefaultMode('cheap');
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
    required String value,
    required String label,
    required String description,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return ListTile(
      title: Text(label),
      subtitle: Text(description, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      trailing: isSelected
          ? const Icon(Icons.check, color: Colors.blue)
          : null,
      onTap: onTap,
    );
  }
}