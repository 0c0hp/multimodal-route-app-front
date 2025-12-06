import 'package:flutter/material.dart';

class SocialLoginButton extends StatelessWidget {
  final String provider; // 'kakao', 'naver', 'google'
  final VoidCallback onPressed;

  const SocialLoginButton({
    super.key,
    required this.provider,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: _getBackgroundColor(),
          foregroundColor: _getTextColor(),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _getIcon(),
            const SizedBox(width: 12),
            Text(
              _getLabel(),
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

  Color _getBackgroundColor() {
    switch (provider) {
      case 'kakao':
        return const Color(0xFFFEE500);
      case 'naver':
        return const Color(0xFF03C75A);
      case 'google':
        return Colors.white;
      default:
        return Colors.grey;
    }
  }

  Color _getTextColor() {
    switch (provider) {
      case 'kakao':
        return Colors.black87;
      case 'naver':
        return Colors.white;
      case 'google':
        return Colors.black87;
      default:
        return Colors.white;
    }
  }

  Widget _getIcon() {
    IconData iconData;
    Color iconColor;
    
    switch (provider) {
      case 'kakao':
        iconData = Icons.chat_bubble;
        iconColor = Colors.black87;
        break;
      case 'naver':
        iconData = Icons.account_circle;
        iconColor = Colors.white;
        break;
      case 'google':
        iconData = Icons.g_mobiledata;
        iconColor = Colors.black87;
        break;
      default:
        iconData = Icons.login;
        iconColor = Colors.white;
    }
    
    return Icon(iconData, color: iconColor, size: 24);
  }

  String _getLabel() {
    switch (provider) {
      case 'kakao':
        return '카카오로 시작하기';
      case 'naver':
        return '네이버로 시작하기';
      case 'google':
        return 'Google로 시작하기';
      default:
        return '로그인';
    }
  }
}