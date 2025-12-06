import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import '../../providers/user_preferences_provider.dart';
import '../../../route/data/models/route_model.dart';

class EditProfilePage extends StatefulWidget {
  final int initialTab;

  const EditProfilePage({
    super.key,
    this.initialTab = 0,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late TextEditingController _nicknameController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: widget.initialTab);
    
    final provider = context.read<UserPreferencesProvider>();
    _nicknameController = TextEditingController(text: provider.preferences.nickname ?? '');
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nicknameController.dispose();
    super.dispose();
  }

  void _saveNickname() {
    final nickname = _nicknameController.text.trim();
    if (nickname.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('닉네임을 입력해주세요')),
      );
      return;
    }
    
    context.read<UserPreferencesProvider>().updateNickname(nickname);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('닉네임이 변경되었습니다')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('프로필 편집'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '닉네임'),
            Tab(text: '집'),
            Tab(text: '회사'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildNicknameTab(),
          _buildHomeTab(),
          _buildWorkTab(),
        ],
      ),
    );
  }

  Widget _buildNicknameTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '닉네임',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _nicknameController,
            decoration: InputDecoration(
              hintText: '닉네임을 입력하세요',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _saveNickname,
              child: const Text('저장'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab() {
    return Consumer<UserPreferencesProvider>(
      builder: (context, provider, child) {
        final homeAddress = provider.preferences.homeAddress;
        
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.home, color: Colors.blue),
                  SizedBox(width: 8),
                  Text(
                    '집 주소',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              if (homeAddress != null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          homeAddress,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          provider.updateHomeAddress(null);
                        },
                      ),
                    ],
                  ),
                ),
              ],
              
              const SizedBox(height: 16),
              
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final result = await Navigator.push<LocationModel>(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const _LocationPickerPage(title: '집 주소 검색'),
                      ),
                    );
                    
                    if (!mounted) return;
                    
                    if (result != null) {
                      provider.updateHomeAddress(result.address);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('집 주소가 저장되었습니다')),
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.search),
                  label: Text(homeAddress == null ? '주소 검색' : '주소 변경'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWorkTab() {
    return Consumer<UserPreferencesProvider>(
      builder: (context, provider, child) {
        final workAddress = provider.preferences.workAddress;
        
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.business, color: Colors.orange),
                  SizedBox(width: 8),
                  Text(
                    '회사 주소',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              if (workAddress != null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          workAddress,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          provider.updateWorkAddress(null);
                        },
                      ),
                    ],
                  ),
                ),
              ],
              
              const SizedBox(height: 16),
              
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final result = await Navigator.push<LocationModel>(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const _LocationPickerPage(title: '회사 주소 검색'),
                      ),
                    );
                    
                    if (!mounted) return;
                    
                    if (result != null) {
                      provider.updateWorkAddress(result.address);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('회사 주소가 저장되었습니다')),
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.search),
                  label: Text(workAddress == null ? '주소 검색' : '주소 변경'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// 위치 선택 페이지
class _LocationPickerPage extends StatelessWidget {
  final String title;

  const _LocationPickerPage({required this.title});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pop(context, null);
        }
      },
      child: LocationSearchPageForAddress(title: title),
    );
  }
}

// Google Places 검색 페이지
class LocationSearchPageForAddress extends StatefulWidget {
  final String title;

  const LocationSearchPageForAddress({
    super.key,
    required this.title,
  });

  @override
  State<LocationSearchPageForAddress> createState() => _LocationSearchPageForAddressState();
}

class _LocationSearchPageForAddressState extends State<LocationSearchPageForAddress> {
  final TextEditingController _searchController = TextEditingController();
  
  // API 키 (.env에서 불러오기)
  static final String _apiKey = dotenv.env['GOOGLE_PLACES_API_KEY'] ?? '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            GooglePlaceAutoCompleteTextField(
              textEditingController: _searchController,
              googleAPIKey: _apiKey,
              inputDecoration: InputDecoration(
                hintText: '장소를 검색하세요',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              debounceTime: 400,
              countries: const ["kr"],
              isLatLngRequired: true,
              language: "ko",
              
              getPlaceDetailWithLatLng: (Prediction prediction) {
                final location = LocationModel(
                  name: prediction.description?.split(',').first ?? '',
                  address: prediction.description ?? '',
                  lat: double.tryParse(prediction.lat ?? '') ?? 37.5665,
                  lng: double.tryParse(prediction.lng ?? '') ?? 126.9780,
                );
                
                Navigator.pop(context, location);
              },
              
              itemClick: (Prediction prediction) {
                _searchController.text = prediction.description ?? '';
                _searchController.selection = TextSelection.fromPosition(
                  TextPosition(offset: _searchController.text.length),
                );
              },
              
              seperatedBuilder: const Divider(),
              containerHorizontalPadding: 10,
              
              itemBuilder: (context, index, Prediction prediction) {
                return Container(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      const Icon(Icons.place, color: Colors.blue),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              prediction.description?.split(',').first ?? '',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              prediction.description ?? '',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
              
              isCrossBtnShown: true,
            ),
          ],
        ),
      ),
    );
  }
}