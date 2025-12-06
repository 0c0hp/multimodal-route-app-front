import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../route/providers/route_provider.dart';
import '../../providers/weather_provider.dart';
import '../widgets/weather_card.dart';
import '../widgets/location_input_section.dart';
import '../../../../app/config/app_routes.dart';
import '../../../../app/config/app_constants.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  RouteMode? _selectedMode;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WeatherProvider>().fetchWeather();
    });
  }

  void _onModeSelected(RouteMode mode) {
    setState(() {
      _selectedMode = mode;
    });
    
    final routeProvider = context.read<RouteProvider>();
    routeProvider.setMode(mode);
    
    if (mode == RouteMode.custom) {
      _showCustomInputDialog();
    }
  }

  void _onSearchPressed() async {
    final routeProvider = context.read<RouteProvider>();
    
    if (routeProvider.origin == null || routeProvider.destination == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('출발지와 도착지를 입력해주세요')),
      );
      return;
    }

    // ✅ 전체 검색 (4가지 모드 한번에)
    await routeProvider.searchAllRoutes();
    
    // ✅ 결과 페이지로 이동 - 선택한 모드 전달
    if (mounted) {
      context.push(
        '${AppRoutes.routeResult}?initialTab=${_selectedMode?.index ?? 3}',
      );
    }
  }

  void _showCustomInputDialog() {
    final controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('✨ 맞춤형 경로 요청'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '원하시는 경로를 자유롭게 입력하세요',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: '예: 환승은 최대 2번까지만 하고 싶어요\n예: 도보는 10분 이내로 줄여주세요\n예: 지하철은 타기 싫어요',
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
              final input = controller.text.trim();
              Navigator.pop(context);
              
              if (input.isNotEmpty) {
                context.read<RouteProvider>().setCustomNaturalLanguage(input);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('맞춤형 요청이 적용되었습니다: $input'),
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
            child: const Text('적용'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('어디로 갈까요?'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await context.read<WeatherProvider>().refresh();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const WeatherCard(),
              const SizedBox(height: 24),
              const LocationInputSection(),
              const SizedBox(height: 24),
              const Text(
                '⚡ 나만의 경로 설정',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildModeButtons(),
              const SizedBox(height: 16),
              _buildBottomModeButtons(),
              const SizedBox(height: 24),
              _buildSearchButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeButtons() {
    return Row(
      children: [
        Expanded(
          child: _buildModeButton(
            mode: RouteMode.fast,
            icon: Icons.bolt,
            label: '빠르게',
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildModeButton(
            mode: RouteMode.cheap,
            icon: Icons.attach_money,
            label: '저렴하게',
            color: Colors.green,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomModeButtons() {
    return Row(
      children: [
        Expanded(
          child: _buildModeButton(
            mode: RouteMode.taxi,
            icon: Icons.local_taxi,
            label: '택시만',
            color: Colors.orange,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildModeButton(
            mode: RouteMode.custom,
            icon: Icons.tune,
            label: '맞춤형',
            color: Colors.purple,
          ),
        ),
      ],
    );
  }

  Widget _buildModeButton({
    required RouteMode mode,
    required IconData icon,
    required String label,
    required Color color,
  }) {
    final isSelected = _selectedMode == mode;
    
    return InkWell(
      onTap: () => _onModeSelected(mode),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: isSelected 
              ? color.withValues(alpha: 0.2)
              : color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? color
                : color.withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _onSearchPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          '경로 찾기',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}