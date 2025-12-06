import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:async';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  GoogleMapController? _mapController;
  Position? _currentPosition;
  final Set<Marker> _markers = {};
  
  // 기본 위치: 서울 시청
  static const LatLng _defaultLocation = LatLng(37.5665, 126.9780);

  @override
  void initState() {
    super.initState();
    _requestLocationPermission();
  }

  /// 위치 권한 요청
  Future<void> _requestLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showInfo('위치 서비스를 활성화해주세요. 기본 위치로 표시합니다.');
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _showInfo('위치 권한이 거부되었습니다. 기본 위치로 표시합니다.');
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _showInfo('설정에서 위치 권한을 허용해주세요. 기본 위치로 표시합니다.');
      return;
    }

    _getCurrentLocation();
  }

  /// 현재 위치 가져오기
  Future<void> _getCurrentLocation() async {
    try {
      // ✅ deprecated 경고 수정: LocationSettings 사용
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      
      setState(() {
        _currentPosition = position;
      });

      if (_mapController != null) {
        _mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(
            LatLng(position.latitude, position.longitude),
            16,
          ),
        );
      }

      _addMarker(
        LatLng(position.latitude, position.longitude),
        '현재 위치',
        '여기에 계신가요?',
      );
      
      _showSuccess('현재 위치를 찾았습니다!');
    } catch (e) {
      _showInfo('현재 위치를 가져올 수 없습니다. 기본 위치로 표시합니다.');
    }
  }

  /// 마커 추가
  void _addMarker(LatLng position, String title, String snippet) {
    setState(() {
      _markers.add(
        Marker(
          markerId: MarkerId(position.toString()),
          position: position,
          infoWindow: InfoWindow(
            title: title,
            snippet: snippet,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        ),
      );
    });
  }

  /// 내 위치로 이동
  void _moveToMyLocation() {
    if (_currentPosition != null && _mapController != null) {
      _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          16,
        ),
      );
    } else {
      _getCurrentLocation();
    }
  }

  /// 성공 메시지
  void _showSuccess(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// 정보 메시지
  void _showInfo(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.orange,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('지도'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _moveToMyLocation,
            tooltip: '내 위치로',
          ),
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('위치 권한 설정'),
                  content: const Text(
                    '내 위치를 표시하려면:\n\n'
                    '1. 설정 → 앱 → multimodal_route_app\n'
                    '2. 권한 → 위치\n'
                    '3. "허용" 선택\n'
                    '4. 앱 다시 실행',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('확인'),
                    ),
                  ],
                ),
              );
            },
            tooltip: '도움말',
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _currentPosition != null
                  ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
                  : _defaultLocation,
              zoom: 14,
            ),
            markers: _markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            onMapCreated: (GoogleMapController controller) {
              _mapController = controller;
              if (_currentPosition != null) {
                _moveToMyLocation();
              }
            },
            onTap: (LatLng position) {
              _addMarker(
                position,
                '선택한 위치',
                '위도: ${position.latitude.toStringAsFixed(4)}, 경도: ${position.longitude.toStringAsFixed(4)}',
              );
            },
          ),
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _currentPosition != null
                              ? Icons.location_on
                              : Icons.location_off,
                          color: _currentPosition != null
                              ? Colors.blue
                              : Colors.grey,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _currentPosition != null ? '현재 위치' : '기본 위치 (서울 시청)',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_currentPosition != null) ...[
                      Text(
                        '위도: ${_currentPosition!.latitude.toStringAsFixed(6)}',
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                      Text(
                        '경도: ${_currentPosition!.longitude.toStringAsFixed(6)}',
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ] else ...[
                      Text(
                        '위치 권한을 허용하면 내 위치를 표시합니다',
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (_markers.isNotEmpty)
            Positioned(
              bottom: 16,
              left: 16,
              child: Card(
                color: Colors.blue,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.place, color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        '마커: ${_markers.length}개',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (_markers.isNotEmpty) ...[
            // ✅ child를 마지막으로 이동
            FloatingActionButton(
              heroTag: 'clear',
              mini: true,
              backgroundColor: Colors.red,
              onPressed: () {
                setState(() {
                  _markers.clear();
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('모든 마커를 삭제했습니다'),
                    duration: Duration(seconds: 1),
                  ),
                );
              },
              child: const Icon(Icons.clear_all),
            ),
            const SizedBox(height: 8),
          ],
          FloatingActionButton(
            heroTag: 'refresh',
            onPressed: () {
              _requestLocationPermission();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('위치를 다시 확인하고 있습니다...'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
            child: const Icon(Icons.refresh),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}