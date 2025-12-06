# 🚇 Multimodal Route App

AI 기반 멀티모달 교통 경로 추천 서비스

---

## 📱 프로젝트 개요

지하철, 버스, 택시를 **조합한 최적 경로**를 AI가 추천해주는 Flutter 앱

### 🎯 핵심 기능
- ✅ **멀티모달 경로 검색** (지하철 + 택시 조합)
- ✅ **AI 맞춤형 추천** (자연어 입력)
- ✅ **실시간 날씨 연동** (날씨 기반 경로 조정)
- ✅ **실시간 알림** (출발, 탑승, 하차 음성 안내)
- ✅ **즐겨찾기 관리**
- ✅ **사용자 선호도 설정**

---

## 🛠️ 기술 스택

### Frontend
- **Flutter** 3.0+
- **Dart** 3.x
- **Provider** 6.1.5 (상태관리)
- **GoRouter** 16.0.0 (라우팅)
- **Dio** 5.8.0 (API 통신)

### Backend
- **Node.js** + Express + TypeScript
- **PostgreSQL** 15
- **Prisma** ORM
- **Redis** (캐싱)

### External APIs
- ODsay API (대중교통)
- Tmap API (택시)
- Kakao Map API (지도)
- OpenAI GPT-4 (AI 추천)
- OpenWeatherMap (날씨)

---

## 🚀 설치 및 실행

### 1️⃣ 의존성 설치

```bash
flutter pub get
```

### 2️⃣ 환경변수 설정

루트 디렉토리에 `.env` 파일 생성:

```env

GOOGLE_PLACES_API_KEY=AIzaSyD3z7miPHWKb1LZiw1XZHnHGEDwDluMThs
GOOGLE_MAPS_API_KEY_IOS=AIzaSyBZwkpEw0oxNqiWWXEtKqI1zUEZ5USTn8c
```

### 3️⃣ Mock/Real API 전환

`lib/main.dart`에서:

```dart
const bool useMock = true;  // Mock 데이터
const bool useMock = false; // Real API
```

### 4️⃣ 실행

```bash
# Chrome (빠른 UI 개발)
flutter run -d chrome

# Android 에뮬레이터
flutter run

# iOS 시뮬레이터
flutter run -d ios
```

---

## 📁 프로젝트 구조

```
lib/
├── main.dart
├── app/
│   ├── config/              # 라우팅, 테마, 상수
│   │   ├── app_router.dart
│   │   ├── app_routes.dart
│   │   ├── app_theme.dart
│   │   └── app_constants.dart
│   └── core/                # 공통 위젯, 서비스
│       ├── network/
│       ├── services/
│       └── widgets/
└── features/
    ├── home/                # 홈 화면
    ├── route/               # 경로 검색
    ├── favorites/           # 즐겨찾기
    └── mypage/              # 마이페이지
```

---

## 🏗️ Clean Architecture

```
feature/
├── data/
│   ├── models/              # 데이터 모델
│   ├── api/                 # API 통신
│   └── repositories/        # 데이터 소스 통합
│       ├── *_repository.dart       (인터페이스)
│       ├── *_mock_repository.dart  (Mock)
│       └── *_api_repository.dart   (Real)
├── providers/               # 상태 관리
└── presentation/
    ├── pages/               # 화면
    └── widgets/             # UI 컴포넌트
```


## 🔧 주요 명령어

```bash
# 의존성 설치
flutter pub get

# 코드 분석
flutter analyze

# 테스트 실행
flutter test

# 빌드
flutter build apk --release
flutter build appbundle --release
flutter build ios --release
```
