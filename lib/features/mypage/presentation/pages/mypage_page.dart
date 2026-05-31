import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/config/app_routes.dart';
import '../../data/models/user_preferences.dart';
import '../../providers/user_preferences_provider.dart';
import '../../../auth/providers/auth_provider.dart';

class MyPagePage extends StatelessWidget {
  const MyPagePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('마이페이지'),
      ),
      body: Consumer<UserPreferencesProvider>(
        builder: (context, prefsProvider, child) {
          if (prefsProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (prefsProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('에러: ${prefsProvider.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => prefsProvider.loadPreferences(),
                    child: const Text('다시 시도'),
                  ),
                ],
              ),
            );
          }

          final preferences = prefsProvider.preferences;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // 프로필 섹션
              _buildProfileSection(context, preferences),
              
              const SizedBox(height: 24),
              
              // ✅ 집/회사 설정
              _buildSectionTitle('자주 가는 곳'),
              const SizedBox(height: 8),
              _buildAddressCard(
                context,
                icon: Icons.home,
                title: '집',
                address: preferences.homeAddress,
                onTap: () => context.push('${AppRoutes.editProfile}?tab=1'),  // ✅ 탭 1 (집)
              ),
              _buildAddressCard(
                context,
                icon: Icons.work,
                title: '회사',
                address: preferences.workAddress,
                onTap: () => context.push('${AppRoutes.editProfile}?tab=2'),  // ✅ 탭 2 (회사)
              ),
              
              const SizedBox(height: 24),
              
              // 경로 설정
              _buildSectionTitle('경로 설정'),
              const SizedBox(height: 8),
              _buildPreferenceCard(
                context,
                icon: Icons.swap_horiz,
                title: '최대 환승 횟수',
                value: '${preferences.maxTransfers}회',
                onTap: () => context.push(AppRoutes.maxTransfers),
              ),
              _buildPreferenceCard(
                context,
                icon: Icons.directions_walk,
                title: '최대 도보 시간',
                value: '${preferences.maxWalkMinutes}분',
                onTap: () => context.push(AppRoutes.maxWalkTime),
              ),
              _buildPreferenceCard(
                context,
                icon: Icons.route,
                title: '기본 경로 모드',
                value: _getModeName(preferences.defaultMode),
                onTap: () => context.push(AppRoutes.defaultMode),
              ),
              
              const SizedBox(height: 24),
              
              // 계정
              _buildSectionTitle('계정'),
              const SizedBox(height: 8),
              _buildActionCard(
                context,
                icon: Icons.logout,
                title: '로그아웃',
                color: Colors.red,
                onTap: () => _handleLogout(context),
              ),
              _buildActionCard(
                context,
                icon: Icons.person_remove,
                title: '회원 탈퇴',
                color: Colors.grey,
                onTap: () => _handleWithdraw(context),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProfileSection(BuildContext context, UserPreferences preferences) {
    // ✅ AuthProvider에서 사용자 정보 가져오기
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;
    
    // ✅ 닉네임 우선 표시! (nickname이 있으면 nickname, 없으면 user.name)
    final displayName = preferences.nickname?.isNotEmpty == true 
        ? preferences.nickname! 
        : (user?.name ?? '게스트');

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.blue[100],
              child: Text(
                displayName.substring(0, 1).toUpperCase(),
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ✅ 닉네임 우선 표시
                  Text(
                    displayName,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => context.push(AppRoutes.editProfile),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ✅ 집/회사 주소 카드
  Widget _buildAddressCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? address,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(title),
        subtitle: address != null && address.isNotEmpty
            ? Text(
                address,
                style: const TextStyle(fontSize: 12),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              )
            : const Text(
                '장소를 검색하여 등록하세요',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  Widget _buildPreferenceCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(title),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right),
          ],
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(
          title,
          style: TextStyle(color: color),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  String _getModeName(String mode) {
    switch (mode) {
      case 'fast':
        return '빠르게';
      case 'cheap':
        return '저렴하게';
      case 'taxi':
        return '택시만';
      case 'custom':
        return '맞춤형';
      default:
        return '맞춤형';
    }
  }

  Future<void> _handleWithdraw(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('회원 탈퇴'),
        content: const Text('탈퇴 시 모든 데이터가 삭제되며\n복구할 수 없습니다. 정말 탈퇴하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('탈퇴', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await context.read<AuthProvider>().logout();
      if (context.mounted) {
        context.go(AppRoutes.socialLogin);
      }
    }
  }

  // ✅ 로그아웃 처리
  Future<void> _handleLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('로그아웃'),
        content: const Text('정말 로그아웃하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              '로그아웃',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await context.read<AuthProvider>().logout();
      await Future.delayed(const Duration(milliseconds: 100));
      
      if (context.mounted) {
        context.go(AppRoutes.socialLogin);
      }
    }
  }
}