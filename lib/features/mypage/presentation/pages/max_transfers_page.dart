import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_preferences_provider.dart';
import '../../../../app/config/app_constants.dart';
import '../../../../app/core/widgets/selection_list_tile.dart';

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

          void select(int value) {
            provider.updateMaxTransfers(value);
            Navigator.pop(context);
          }

          return ListView(
            children: [
              SelectionListTile(label: '1회', isSelected: currentMax == 1, onTap: () => select(1)),
              SelectionListTile(label: '2회', isSelected: currentMax == 2, onTap: () => select(2)),
              SelectionListTile(label: '3회', isSelected: currentMax == 3, onTap: () => select(3)),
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
