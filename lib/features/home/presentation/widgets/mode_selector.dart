import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/config/app_constants.dart';
import '../../../route/providers/route_provider.dart';

class ModeSelector extends StatelessWidget {
  const ModeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<RouteProvider>(
      builder: (context, routeProvider, child) {
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildModeButton(
                    context: context,
                    mode: RouteMode.fast,
                    icon: Icons.bolt,
                    label: '빠르게',
                    isSelected: routeProvider.selectedMode == RouteMode.fast,
                    onTap: () => routeProvider.setMode(RouteMode.fast),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildModeButton(
                    context: context,
                    mode: RouteMode.cheap,
                    icon: Icons.attach_money,
                    label: '저렴하게',
                    isSelected: routeProvider.selectedMode == RouteMode.cheap,
                    onTap: () => routeProvider.setMode(RouteMode.cheap),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildModeButton(
                    context: context,
                    mode: RouteMode.taxi,
                    icon: Icons.local_taxi,
                    label: '택시만',
                    isSelected: routeProvider.selectedMode == RouteMode.taxi,
                    onTap: () => routeProvider.setMode(RouteMode.taxi),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildModeButton(
                    context: context,
                    mode: RouteMode.custom,
                    icon: Icons.settings,
                    label: '맞춤형',
                    isSelected: routeProvider.selectedMode == RouteMode.custom,
                    onTap: () => routeProvider.setMode(RouteMode.custom),
                  ),
                ),
              ],
            ),
            
            // AI 맞춤형 프롬프트 입력 (맞춤형 선택 시)
            if (routeProvider.selectedMode == RouteMode.custom) ...[
              const SizedBox(height: 16),
              TextField(
                decoration: InputDecoration(
                  hintText: '예: 8시까지 가야 해, 걷기 싫어',
                  prefixIcon: const Icon(Icons.chat),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                maxLines: 2,
                onChanged: (value) {
                  // TODO: AI 프롬프트 저장
                },
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildModeButton({
    required BuildContext context,
    required RouteMode mode,
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.white,
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey[300]!,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : Colors.grey[700],
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }
}