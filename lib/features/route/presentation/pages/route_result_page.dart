import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/route_provider.dart';
import '../../data/models/route_model.dart';
import '../../../../app/config/app_constants.dart';
import 'navigation_guide_page.dart';

class RouteResultPage extends StatefulWidget {
  final int initialTab; // ✅ 초기 탭 인덱스

  const RouteResultPage({
    super.key,
    this.initialTab = 3, // 기본값: 맞춤형
  });

  @override
  State<RouteResultPage> createState() => _RouteResultPageState();
}

class _RouteResultPageState extends State<RouteResultPage> 
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 4,
      vsync: this,
      initialIndex: widget.initialTab, // ✅ 선택한 탭으로 시작
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RouteProvider>(
      builder: (context, routeProvider, child) {
        if (routeProvider.isLoading) {
          return Scaffold(
            appBar: AppBar(title: const Text('경로 검색 중')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (routeProvider.error != null) {
          return Scaffold(
            appBar: AppBar(title: const Text('오류')),
            body: Center(
              child: Text(
                routeProvider.error!,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          );
        }

        final fastRoute = routeProvider.fastRoute;
        final cheapRoute = routeProvider.cheapRoute;
        final taxiRoute = routeProvider.taxiRoute;
        final customRoute = routeProvider.customRoute;

        return Scaffold(
          appBar: AppBar(
            title: const Text('경로 결과'),
            bottom: TabBar(
              controller: _tabController, // ✅ TabController 연결
              tabs: const [
                Tab(text: '빠르게'),
                Tab(text: '저렴하게'),
                Tab(text: '택시만'),
                Tab(text: '맞춤형'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController, // ✅ TabController 연결
            children: [
              _buildRouteTab(context, fastRoute, RouteMode.fast),
              _buildRouteTab(context, cheapRoute, RouteMode.cheap),
              _buildRouteTab(context, taxiRoute, RouteMode.taxi),
              _buildRouteTab(context, customRoute, RouteMode.custom),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRouteTab(BuildContext context, RouteModel? route, RouteMode mode) {
    if (route == null) {
      return Center(
        child: Text('${_getModeText(mode)} 경로를 찾을 수 없습니다'),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 경로 요약 카드
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '이 소요 시간',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    Text(
                      '${route.totalDuration}분',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '이 비용',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    Text(
                      '${NumberFormat('#,###').format(route.totalCost)}원',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '환승',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    Text(
                      '${route.transfers}회',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
                if (route.recommendReason != null) ...[
                  const Divider(height: 24),
                  Row(
                    children: [
                      const Icon(Icons.info_outline, size: 20, color: Colors.blue),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          route.recommendReason!,
                          style: const TextStyle(
                            color: Colors.blue,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 단계별 안내
        const Text(
          '상세 경로',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),

        ...route.steps.map<Widget>((step) {
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: _getStepColor(step.type),
                child: Icon(
                  _getStepIcon(step.type),
                  color: Colors.white,
                ),
              ),
              title: Text(
                '${step.from} → ${step.to}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (step.line != null)
                    Text(
                      step.line!,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  Text('${step.duration}분 · ${NumberFormat('#,###').format(step.distance ?? 0)}m'),
                ],
              ),
              trailing: step.cost != null
                  ? Text(
                      '${NumberFormat('#,###').format(step.cost)}원',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    )
                  : null,
            ),
          );
        }),

        const SizedBox(height: 16),

        // 안내 시작 버튼
        ElevatedButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => NavigationGuidePage(route: route),
              ),
            );
          },
          icon: const Icon(Icons.navigation),
          label: const Text('안내 시작'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }

  String _getModeText(RouteMode mode) {
    switch (mode) {
      case RouteMode.fast:
        return '빠르게';
      case RouteMode.cheap:
        return '저렴하게';
      case RouteMode.taxi:
        return '택시만';
      case RouteMode.custom:
        return '맞춤형';
    }
  }

  IconData _getStepIcon(TransportType type) {
    switch (type) {
      case TransportType.subway:
        return Icons.subway;
      case TransportType.bus:
        return Icons.directions_bus;
      case TransportType.taxi:
        return Icons.local_taxi;
      case TransportType.walk:
        return Icons.directions_walk;
    }
  }

  Color _getStepColor(TransportType type) {
    switch (type) {
      case TransportType.subway:
        return Colors.blue;
      case TransportType.bus:
        return Colors.green;
      case TransportType.taxi:
        return Colors.orange;
      case TransportType.walk:
        return Colors.purple;
    }
  }
}