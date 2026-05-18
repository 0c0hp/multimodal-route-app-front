import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_preferences_provider.dart';
import '../../../../app/config/app_constants.dart';
import '../../../../app/core/widgets/selection_list_tile.dart';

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

          void select(int value) {
            provider.updateMaxWalkMinutes(value);
            Navigator.pop(context);
          }

          return ListView(
            children: [
              SelectionListTile(label: '3분 이내',  isSelected: currentMax == 3,  onTap: () => select(3)),
              SelectionListTile(label: '5분 이내',  isSelected: currentMax == 5,  onTap: () => select(5)),
              SelectionListTile(label: '10분 이내', isSelected: currentMax == 10, onTap: () => select(10)),
              SelectionListTile(label: '15분 이내', isSelected: currentMax == 15, onTap: () => select(15)),
              SelectionListTile(
                label: '상관없음',
                isSelected: currentMax == AppConstants.unlimited,
                onTap: () => select(AppConstants.unlimited),
              ),
            ],
          );
        },
      ),
    );
  }
}
