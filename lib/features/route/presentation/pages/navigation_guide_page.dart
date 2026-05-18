import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import '../../data/models/route_model.dart';
import '../../../../app/config/app_constants.dart';

class NavigationGuidePage extends StatefulWidget {
  final RouteModel route;

  const NavigationGuidePage({
    super.key,
    required this.route,
  });

  @override
  State<NavigationGuidePage> createState() => _NavigationGuidePageState();
}

class _NavigationGuidePageState extends State<NavigationGuidePage> {
  int _currentStepIndex = 0;
  Timer? _timer;
  int _secondsElapsed = 0;
  final List<String> _messages = [];
  final ScrollController _scrollController = ScrollController();
  final FlutterTts _tts = FlutterTts();
  bool _isMuted = false;
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    _initTts();
    _startNavigation();
  }

  Future<void> _initTts() async {
    await _tts.setLanguage('ko-KR');
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);
    _tts.setCompletionHandler(() => _isSpeaking = false);
  }

  Future<void> _speak(String text) async {
    if (_isMuted || _isSpeaking) return;
    // 이모지 제거 후 읽기
    final clean = text.replaceAll(RegExp(r'[^\w\s가-힣.,!?~]'), '');
    _isSpeaking = true;
    await _tts.speak(clean);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    _tts.stop();
    super.dispose();
  }

  void _startNavigation() {
    // 첫 메시지 추가
    _addMessage(_getGuidanceMessage(_currentStepIndex, 0));
    
    // TODO: API 연동 시 이 부분을 GPS 기반으로 변경!
    // ========================================
    // 현재: Mock 타이머 (10초마다 자동 업데이트)
    // 실제 API 연동 후:
    // - GPS LocationService 사용
    // - 실시간 위치 추적
    // - 경로와 비교해서 다음 단계 판단
    // ========================================
    
    // ✅ Mock 버전 (개발/테스트용)
    _timer = Timer.periodic(const Duration(seconds: 10), (timer) {
      setState(() {
        _secondsElapsed += 10;
      });
      
      // 일정 시간 지나면 다음 단계로 자동 전환
      if (_secondsElapsed % 30 == 0 && _currentStepIndex < widget.route.steps.length - 1) {
        _moveToNextStep();
      } else {
        // 중간 안내 메시지
        _addMessage(_getProgressMessage(_currentStepIndex, _secondsElapsed));
      }
    });
    
    /* 
    // ✅ 실제 API 연동 버전 (나중에 사용)
    // TODO: 아래 코드의 주석을 풀고 위의 Timer 코드는 삭제
    
    LocationService.startTracking();
    
    LocationService.onLocationChanged.listen((position) {
      // 현재 위치
      final currentLat = position.latitude;
      final currentLng = position.longitude;
      
      // 현재 단계의 목적지
      final targetStep = widget.route.steps[_currentStepIndex];
      
      // 거리 계산 (Haversine formula)
      final distance = _calculateDistance(
        currentLat, currentLng,
        targetStep.lat, targetStep.lng,
      );
      
      // 목적지에 가까워지면 (50m 이내)
      if (distance < 50) {
        _moveToNextStep();
      } else if (distance < 200) {
        // 200m 이내면 알림
        _addMessage(_getProgressMessage(_currentStepIndex, _secondsElapsed));
      }
    });
    */
  }

  void _moveToNextStep() {
    if (_currentStepIndex < widget.route.steps.length - 1) {
      setState(() {
        _currentStepIndex++;
      });
      _addMessage(_getGuidanceMessage(_currentStepIndex, 0));
    } else {
      // 마지막 단계 - 도착
      _addMessage('🎉 ${widget.route.steps.last.to}에 도착했습니다!');
      _timer?.cancel();
      
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          Navigator.pop(context);
        }
      });
    }
  }

  void _addMessage(String message) {
    setState(() {
      _messages.add(message);
    });
    _speak(message);

    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _getGuidanceMessage(int stepIndex, int elapsed) {
    final step = widget.route.steps[stepIndex];
    final arrivalTime = DateFormat('HH:mm').format(widget.route.arrivalTime);
    
    switch (step.type) {
      case TransportType.subway:
        if (stepIndex == 0) {
          return '✓ 지금 출발하세요! $arrivalTime 도착 ${step.line ?? ''} ${step.from} → ${step.to}';
        } else {
          return '✓ ${step.line} 지하철을 타세요 (${step.from} → ${step.to})';
        }
        
      case TransportType.bus:
        return '✓ ${step.line} 버스를 타세요 (${step.from} → ${step.to})';
        
      case TransportType.taxi:
        return '✓ 지금 택시를 호출하세요! (${step.from} → ${step.to})';
        
      case TransportType.walk:
        return '✓ ${step.to}까지 도보 ${step.duration}분';
    }
  }

  String _getProgressMessage(int stepIndex, int elapsed) {
    final step = widget.route.steps[stepIndex];
    final remainingSteps = widget.route.steps.length - stepIndex - 1;
    
    switch (step.type) {
      case TransportType.subway:
        if (remainingSteps > 5) {
          return '✓ 왼쪽으로 역까지 $remainingSteps개 역 남았어요';
        } else if (remainingSteps > 0) {
          return '✓ $remainingSteps개 역 후 하차 준비하세요';
        } else {
          return '✓ 다음 정거장에서 하차하세요';
        }
        
      case TransportType.bus:
        final remainingMin = step.duration - (elapsed ~/ 60);
        if (remainingMin > 5) {
          return '✓ 약 $remainingMin분 후 하차';
        } else {
          return '✓ 곧 하차하세요';
        }
        
      case TransportType.taxi:
        return '✓ 택시 탑승 중...';
        
      case TransportType.walk:
        return '✓ 계속 직진하세요';
    }
  }

  /* 
  // TODO: API 연동 시 사용할 거리 계산 함수
  double _calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    const R = 6371000; // 지구 반지름 (미터)
    final dLat = _toRadians(lat2 - lat1);
    final dLng = _toRadians(lng2 - lng1);
    
    final a = sin(dLat / 2) * sin(dLat / 2) +
              cos(_toRadians(lat1)) * cos(_toRadians(lat2)) *
              sin(dLng / 2) * sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    
    return R * c; // 미터 단위
  }
  
  double _toRadians(double degree) {
    return degree * pi / 180;
  }
  */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.route.steps.last.to),
            Text(
              '${DateFormat('HH:mm').format(widget.route.arrivalTime)} 도착 예정',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(_isMuted ? Icons.volume_off : Icons.volume_up),
            tooltip: _isMuted ? '음성 켜기' : '음성 끄기',
            onPressed: () {
              setState(() => _isMuted = !_isMuted);
              if (_isMuted) _tts.stop();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 경로 요약 정보
          _buildRouteSummary(),
          
          const Divider(height: 1),
          
          // 메시지 목록
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return _buildMessageBubble(_messages[index]);
              },
            ),
          ),
          
          // 하단 버튼
          _buildBottomButton(),
        ],
      ),
    );
  }

  Widget _buildRouteSummary() {
    final currentStep = widget.route.steps[_currentStepIndex];
    
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey[100],
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: currentStep.type.color.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Text(currentStep.icon, style: const TextStyle(fontSize: 24)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  currentStep.typeName,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: currentStep.type.color,
                  ),
                ),
                if (currentStep.line != null)
                  Text(
                    currentStep.line!,
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${currentStep.duration}분',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              if (currentStep.cost != null)
                Text(
                  '${NumberFormat('#,###').format(currentStep.cost)}원',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(String message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                message,
                style: const TextStyle(fontSize: 15),
              ),
            ),
          ),
          const SizedBox(width: 50), // 오른쪽 여백
        ],
      ),
    );
  }

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('안내 종료'),
                content: const Text('안내를 종료하시겠습니까?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('취소'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                    child: const Text('종료'),
                  ),
                ],
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Colors.grey[700],
            side: BorderSide(color: Colors.grey[300]!),
          ),
          child: const Text('안내 종료'),
        ),
      ),
    );
  }

}