import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/models/favorite_route_model.dart';
//import '../../../../app/config/app_constants.dart';

class FavoriteItem extends StatelessWidget {
  final FavoriteRoute favorite;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  final bool isEditMode;

  const FavoriteItem({
    super.key,
    required this.favorite,
    required this.onTap,
    this.onDelete,
    this.isEditMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final route = favorite.route;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: isEditMode ? null : onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 헤더 (별 + 경로 이름)
              Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 24),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      favorite.routeDisplay,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (isEditMode && onDelete != null)
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: onDelete,
                    )
                  else
                    const Icon(Icons.chevron_right, color: Colors.grey),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // 경로 정보 칩
              Row(
                children: [
                  _buildInfoChip(
                    Icons.access_time,
                    '${route.totalDuration}분',
                    Colors.blue,
                  ),
                  const SizedBox(width: 8),
                  _buildInfoChip(
                    Icons.attach_money,
                    '${NumberFormat('#,###').format(route.totalCost)}원',
                    Colors.green,
                  ),
                  const SizedBox(width: 8),
                  _buildInfoChip(
                    Icons.swap_horiz,
                    '환승 ${route.transfers}회',
                    Colors.orange,
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // 경로 단계 미리보기
              _buildRouteStepsPreview(route.steps),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteStepsPreview(List steps) {
    if (steps.isEmpty) return const SizedBox.shrink();
    
    return Row(
      children: [
        for (int i = 0; i < steps.length && i < 3; i++) ...[
          if (i > 0) const Icon(Icons.arrow_forward, size: 16, color: Colors.grey),
          if (i > 0) const SizedBox(width: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(steps[i].icon, style: const TextStyle(fontSize: 14)),
                const SizedBox(width: 4),
                Text(
                  steps[i].typeName,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
        if (steps.length > 3) ...[
          const SizedBox(width: 4),
          Text(
            '+${steps.length - 3}',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ],
    );
  }
}