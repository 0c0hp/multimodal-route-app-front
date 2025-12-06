import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/config/app_routes.dart';
import '../../../route/providers/route_provider.dart';

class LocationInputSection extends StatelessWidget {
  const LocationInputSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<RouteProvider>(
      builder: (context, routeProvider, child) {
        return Column(
          children: [
            // ✅ 출발지/도착지 한 줄로 표시
            Row(
              children: [
                // 출발지 (왼쪽 절반)
                Expanded(
                  child: _buildLocationField(
                    context: context,
                    icon: Icons.my_location,
                    iconColor: Colors.blue,  // ✅ 파란색
                    label: '출발지',
                    value: routeProvider.origin?.name,
                    onTap: () {
                      context.push('${AppRoutes.locationSearch}?isOrigin=true');
                    },
                  ),
                ),
                
                const SizedBox(width: 12),
                
                // 도착지 (오른쪽 절반)
                Expanded(
                  child: _buildLocationField(
                    context: context,
                    icon: Icons.place,
                    iconColor: Colors.red,  // ✅ 빨간색
                    label: '도착지',
                    value: routeProvider.destination?.name,
                    onTap: () {
                      context.push('${AppRoutes.locationSearch}?isOrigin=false');
                    },
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // 도착 시간 입력
            _buildTimeField(
              context: context,
              icon: Icons.access_time,
              label: '도착 시각 입력',
              onTap: () async {
                final TimeOfDay? time = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.now(),
                );
                
                if (time != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('도착 시간: ${time.format(context)}')),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildLocationField({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String label,
    String? value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor, size: 20),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value ?? '입력',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: value != null ? Colors.black : Colors.grey[400],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeField({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.grey[700]),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label, style: const TextStyle(fontSize: 16)),
            ),
            Icon(Icons.chevron_right, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
}