import 'package:flutter/material.dart';

class SocialLoginButton extends StatelessWidget {
  final String provider; // 'kakao', 'naver', 'google'
  final VoidCallback onPressed;

  const SocialLoginButton({
    super.key,
    required this.provider,
    required this.onPressed,
  });

  static const _configs = <String, _ProviderConfig>{
    'kakao': _ProviderConfig(
      backgroundColor: Color(0xFFFEE500),
      textColor: Colors.black87,
      iconData: Icons.chat_bubble,
      iconColor: Colors.black87,
      label: '카카오로 시작하기',
    ),
    'naver': _ProviderConfig(
      backgroundColor: Color(0xFF03C75A),
      textColor: Colors.white,
      iconData: Icons.account_circle,
      iconColor: Colors.white,
      label: '네이버로 시작하기',
    ),
    'google': _ProviderConfig(
      backgroundColor: Colors.white,
      textColor: Colors.black87,
      iconData: Icons.g_mobiledata,
      iconColor: Colors.black87,
      label: 'Google로 시작하기',
    ),
  };

  static const _defaultConfig = _ProviderConfig(
    backgroundColor: Colors.grey,
    textColor: Colors.white,
    iconData: Icons.login,
    iconColor: Colors.white,
    label: '로그인',
  );

  @override
  Widget build(BuildContext context) {
    final config = _configs[provider] ?? _defaultConfig;

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: config.backgroundColor,
          foregroundColor: config.textColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(config.iconData, color: config.iconColor, size: 24),
            const SizedBox(width: 12),
            Text(
              config.label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProviderConfig {
  final Color backgroundColor;
  final Color textColor;
  final IconData iconData;
  final Color iconColor;
  final String label;

  const _ProviderConfig({
    required this.backgroundColor,
    required this.textColor,
    required this.iconData,
    required this.iconColor,
    required this.label,
  });
}
