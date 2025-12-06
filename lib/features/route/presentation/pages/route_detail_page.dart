import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/models/route_model.dart';
import '../../../../app/config/app_constants.dart';

class RouteDetailPage extends StatelessWidget {
  const RouteDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Mock 데이터
    final route = RouteModel(
      id: 'route_1',
      mode: RouteMode.fast,
      totalDuration: 35,
      totalCost: 15000,
      transfers: 1,
      arrivalTime: DateTime.now().add(const Duration(minutes: 35)),
      steps: [
        RouteStep(
          type: TransportType.subway,
          from: '잠실역',
          to: '복정역',
          duration: 15,
          cost: 1400,
          distance: 8500,
          line: '8호선',
        ),
        RouteStep(
          type: TransportType.taxi,
          from: '복정역',
          to: '가천대학교',
          duration: 15,
          cost: 7500,
          distance: 5200,
        ),
      ],
      recommendReason: '가장 빠른 경로입니다',
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('경로 상세'),
        actions: [
          IconButton(
            icon: const Icon(Icons.star_outline),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('즐겨찾기에 추가되었습니다')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.blue[50],
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildSummaryItem(Icons.access_time, '도착', DateFormat('HH:mm').format(route.arrivalTime)),
                  _buildSummaryItem(Icons.schedule, '소요', '${route.totalDuration}분'),
                  _buildSummaryItem(Icons.attach_money, '비용', '${NumberFormat('#,###').format(route.totalCost)}원'),
                  _buildSummaryItem(Icons.swap_horiz, '환승', '${route.transfers}회'),
                ],
              ),
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: route.steps.length,
              itemBuilder: (context, index) => _buildStepCard(route.steps[index], index == route.steps.length - 1),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('안내를 시작합니다')),
                    );
                  },
                  child: const Text('안내 시작', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildStepCard(RouteStep step, bool isLast) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _getStepColor(step).withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Text(step.icon, style: const TextStyle(fontSize: 24)),
                ),
                if (!isLast) Container(width: 2, height: 60, color: Colors.grey[300]),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            step.typeName,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _getStepColor(step),
                            ),
                          ),
                          if (step.line != null) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: _getStepColor(step).withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                step.line!,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: _getStepColor(step),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('${step.from} → ${step.to}', style: const TextStyle(fontSize: 14)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.schedule, size: 16, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Text('${step.duration}분', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                          if (step.cost != null) ...[
                            const SizedBox(width: 16),
                            Icon(Icons.attach_money, size: 16, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text('${NumberFormat('#,###').format(step.cost)}원', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        if (!isLast) const SizedBox(height: 8),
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
}