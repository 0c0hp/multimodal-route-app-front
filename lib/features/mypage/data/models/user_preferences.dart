class UserPreferences {
  final String defaultMode; // 'fast', 'cheap', 'taxi', 'custom'
  final int maxTransfers;
  final int maxWalkMinutes;
  final bool departureNotification;
  final bool voiceGuidance;
  final String? nickname;       // ✅ 닉네임 추가
  final String? homeAddress;    // ✅ 집 주소
  final String? workAddress;    // ✅ 회사 주소

  UserPreferences({
    this.defaultMode = 'custom',
    this.maxTransfers = 3,
    this.maxWalkMinutes = 10,
    this.departureNotification = true,
    this.voiceGuidance = true,
    this.nickname,                 // ✅ 추가
    this.homeAddress,
    this.workAddress,
  });

  Map<String, dynamic> toJson() {
    return {
      'defaultMode': defaultMode,
      'maxTransfers': maxTransfers,
      'maxWalkMinutes': maxWalkMinutes,
      'departureNotification': departureNotification,
      'voiceGuidance': voiceGuidance,
      'nickname': nickname,          // ✅ 추가
      'homeAddress': homeAddress,
      'workAddress': workAddress,
    };
  }

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      defaultMode: json['defaultMode'] ?? 'custom',
      maxTransfers: json['maxTransfers'] ?? 3,
      maxWalkMinutes: json['maxWalkMinutes'] ?? 10,
      departureNotification: json['departureNotification'] ?? true,
      voiceGuidance: json['voiceGuidance'] ?? true,
      nickname: json['nickname'],          // ✅ 추가
      homeAddress: json['homeAddress'],
      workAddress: json['workAddress'],
    );
  }

  UserPreferences copyWith({
    String? defaultMode,
    int? maxTransfers,
    int? maxWalkMinutes,
    bool? departureNotification,
    bool? voiceGuidance,
    String? nickname,           // ✅ 추가
    String? homeAddress,
    String? workAddress,
  }) {
    return UserPreferences(
      defaultMode: defaultMode ?? this.defaultMode,
      maxTransfers: maxTransfers ?? this.maxTransfers,
      maxWalkMinutes: maxWalkMinutes ?? this.maxWalkMinutes,
      departureNotification: departureNotification ?? this.departureNotification,
      voiceGuidance: voiceGuidance ?? this.voiceGuidance,
      nickname: nickname ?? this.nickname,              // ✅ 추가
      homeAddress: homeAddress ?? this.homeAddress,
      workAddress: workAddress ?? this.workAddress,
    );
  }
}