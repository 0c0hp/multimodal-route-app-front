import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../data/models/route_model.dart';
import '../../../../app/config/app_constants.dart';
import '../../../favorites/providers/favorite_provider.dart';

class RouteCard extends StatelessWidget {
  final RouteModel route;
  final VoidCallback onTap;

  const RouteCard({
    super.key,
    required this.route,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ✅ 헤더: 시간 + 비용 + 별 (출발지→도착지 제거!)
              Row(
                children: [
                  // 도착 시간 (크게!)
                  Icon(Icons.access_time, size: 24, color: Colors.grey[600]),
                  const SizedBox(width: 6),
                  Text(
                    DateFormat('HH:mm').format(route.arrivalTime),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '도착',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  
                  const Spacer(),
                  
                  // 비용
                  Text(
                    '${NumberFormat('#,###').format(route.totalCost)}원',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  
                  const SizedBox(width: 8),
                  
                  // ✅ 별 버튼
                  Consumer<FavoritesProvider>(
                    builder: (context, favProvider, child) {
                      final isFavorite = favProvider.isFavorite(route);
                      
                      return IconButton(
                        icon: Icon(
                          isFavorite ? Icons.star : Icons.star_border,
                          color: isFavorite ? Colors.amber : Colors.grey,
                          size: 28,
                        ),
                        onPressed: () {
                          if (isFavorite) {
                            // 즐겨찾기 제거
                            favProvider.toggleFavorite(route);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('즐겨찾기에서 제거되었습니다'),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          } else {
                            // 즐겨찾기 추가
                            _showAddFavoriteDialog(context, route, favProvider);
                          }
                        },
                      );
                    },
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // 소요시간 + 환승
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.schedule, size: 16, color: Colors.orange[700]),
                        const SizedBox(width: 4),
                        Text(
                          '${route.totalDuration}분',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.swap_horiz, size: 16, color: Colors.green[700]),
                        const SizedBox(width: 4),
                        Text(
                          '환승 ${route.transfers}회',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.green[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              const Divider(height: 24),
              
              // 경로 단계
              _buildRouteSteps(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRouteSteps() {
    return Column(
      children: [
        for (int i = 0; i < route.steps.length; i++) ...[
          Row(
            children: [
              // 아이콘
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: _getStepColor(route.steps[i]).withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    route.steps[i].icon,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              
              // 정보
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          route.steps[i].typeName,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: _getStepColor(route.steps[i]),
                          ),
                        ),
                        if (route.steps[i].line != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: _getStepColor(route.steps[i]).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              route.steps[i].line!,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: _getStepColor(route.steps[i]),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${route.steps[i].from} → ${route.steps[i].to}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              
              // 시간
              Text(
                '${route.steps[i].duration}분',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          
          if (i < route.steps.length - 1)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  Icon(Icons.arrow_downward, size: 16, color: Colors.grey[400]),
                ],
              ),
            ),
        ],
      ],
    );
  }

  Color _getStepColor(RouteStep step) {
    switch (step.type) {
      case TransportType.subway:
        return Colors.blue;
      case TransportType.bus:
        return Colors.green;
      case TransportType.taxi:
        return Colors.orange;
      case TransportType.walk:
        return Colors.grey;
    }
  }

  void _showAddFavoriteDialog(BuildContext context, RouteModel route, FavoritesProvider provider) {
    final controller = TextEditingController(
      text: '${route.steps.first.from} → ${route.steps.last.to}',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('즐겨찾기 추가'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('이 경로를 즐겨찾기에 추가하시겠습니까?'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: '이름 (선택)',
                hintText: '예: 출근길, 퇴근길',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () {
              final name = controller.text.trim();
              provider.addFavorite(route, name.isEmpty ? null : name);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('즐겨찾기에 추가되었습니다'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
            child: const Text('추가'),
          ),
        ],
      ),
    );
  }
}