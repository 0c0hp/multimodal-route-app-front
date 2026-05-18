import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_preferences_provider.dart';
import '../../../../app/core/widgets/selection_list_tile.dart';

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

          void select(String value) {
            provider.updateDefaultMode(value);
            Navigator.pop(context);
          }

          return ListView(
            children: [
              SelectionListTile(
                label: '맞춤형',
                description: 'AI가 상황에 맞게 추천',
                isSelected: currentMode == 'custom',
                onTap: () => select('custom'),
              ),
              SelectionListTile(
                label: '빠르게',
                description: '시간 우선 경로',
                isSelected: currentMode == 'fast',
                onTap: () => select('fast'),
              ),
              SelectionListTile(
                label: '저렴하게',
                description: '비용 우선 경로',
                isSelected: currentMode == 'cheap',
                onTap: () => select('cheap'),
              ),
            ],
          );
        },
      ),
    );
  }
}
