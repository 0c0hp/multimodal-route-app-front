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
      initialIndex: widget.initialTab,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkArrivalTime());
  }

  void _checkArrivalTime() {
    final routeProvider = context.read<RouteProvider>();
    if (!routeProvider.noRouteInTime) return;

    final desired = routeProvider.desiredArrivalTime!;
    final timeStr =
        '${desired.hour.toString().padLeft(2, '0')}:${desired.minute.toString().padLeft(2, '0')}';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('⚠️ 시간 내 도착 불가'),
        content: Text('$timeStr까지 도착 가능한 경로가 없습니다.\n현재 가능한 최적 경로를 보여드립니다.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('확인'),
          ),
        ],
      ),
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
          return const _AiLoadingScreen();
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
                      _formatDuration(route.totalDuration),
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
                      '도착 예정',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    Text(
                      '${route.arrivalTime.hour}시 ${route.arrivalTime.minute.toString().padLeft(2, '0')}분',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepOrange,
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
                backgroundColor: step.type.color,
                child: Icon(
                  step.type.icon,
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

  String _formatDuration(int minutes) {
    if (minutes < 60) return '$minutes분';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m == 0 ? '$h시간' : '$h시간 $m분';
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

}

class _AiLoadingScreen extends StatefulWidget {
  const _AiLoadingScreen();

  @override
  State<_AiLoadingScreen> createState() => _AiLoadingScreenState();
}

class _AiLoadingScreenState extends State<_AiLoadingScreen> {
  static const _steps = [
    '📍 출발지·도착지 분석 중...',
    '🚇 대중교통 경로 탐색 중...',
    '🚕 택시 경로 계산 중...',
    '🤖 AI 최적 경로 선별 중...',
    '✅ 경로 결과 정리 중...',
  ];

  int _currentStep = 0;

  @override
  void initState() {
    super.initState();
    _tick();
  }

  void _tick() {
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      if (_currentStep < _steps.length - 1) {
        setState(() => _currentStep++);
        _tick();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('경로 검색 중')),
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(strokeWidth: 3),
            const SizedBox(height: 40),
            ...List.generate(_steps.length, (i) {
              final done = i < _currentStep;
              final active = i == _currentStep;
              return AnimatedOpacity(
                opacity: i <= _currentStep ? 1.0 : 0.25,
                duration: const Duration(milliseconds: 400),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Icon(
                        done ? Icons.check_circle : Icons.radio_button_unchecked,
                        color: done ? Colors.green : (active ? Colors.blue : Colors.grey),
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _steps[i],
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: active ? FontWeight.bold : FontWeight.normal,
                          color: active ? Colors.blue[800] : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}