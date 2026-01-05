# Plank Timer (플랭크 타이머) ✨

음성 제어와 세련된 UI를 갖춘 Flutter 기반의 플랭크 전용 타이머 애플리케이션입니다. 운동 중 손을 사용하지 않고도 음성만으로 타이머를 시작하고 정지할 수 있으며, 모든 기록은 기기에 안전하게 저장됩니다.

## 주요 기능 (Features)

- **음성 제어 (Voice Control)**: "시작", "정지", "그만" 등의 한글/영어 음성 명령으로 타이머 제어.
- **자연스러운 카운팅**: 한국어 여성 목소리로 "일, 이, 삼..."과 같이 자연스러운 한글 수사로 카운트.
- **프리미엄 UI**: 다크 오렌지 그라데이션과 원형 프로그레스 바를 적용한 세련된 운동 전용 디자인.
- **절전 모드 최적화**: 30초 이상 미사용 시 마이크 사용을 자동 중단하여 컴퓨터/기기의 슬립 모드 진입 허용.
- **운동 기록 (History)**: SQL DB를 사용하여 운동 날짜, 시간, 지속 시간을 로컬에 저장 및 확인.
- **상세 설정 (Settings)**: 타이머 목표 시간(임계치) 및 음성 인식 민감도 조절 가능.

## 기술 스택 (Tech Stack)

- **Framework**: Flutter (Cross-platform)
- **Language**: Dart
- **Database**: SQLite (sqflite)
- **Voice Services**: 
  - `flutter_tts` (Text-to-Speech)
  - `speech_to_text` (Speech-to-Text)

## 새로운 기기에서 시작하기 (Setup on New Machine)

다른 컴퓨터(Xcode, Android Studio 설치 환경)에서 프로젝트를 이어받을 경우 다음 순서를 따르세요:

1. **저장소 클론**: `git clone <repository-url>`
2. **Flutter 의존성 설치**: `flutter pub get`
3. **iOS 전용 설정 (macOS 전용)**:
   ```bash
   cd ios
   pod install
   cd ..
   ```
4. **시뮬레이터/기기 연결**: Xcode Simulator 또는 Android Emulator 실행
5. **앱 실행**: `flutter run`

> [!TIP]
> IDE(VS Code 또는 Android Studio)에서 프로젝트를 열면 필요한 플러그인 설치와 기기 연결을 더 쉽게 관리할 수 있습니다.

## 프로젝트 구조 (Structure)

```text
lib/
├── main.dart             # 앱 진입점 및 테마 설정
├── models/
│   └── workout.dart      # 운동 기록 데이터 모델
├── screens/
│   ├── home_screen.dart     # 메인 타이머 화면 (로직 중심)
│   ├── settings_screen.dart # 설정 화면
│   └── history_screen.dart  # 운동 기록 리스트 화면
└── services/
    ├── voice_service.dart   # TTS/STT 음성 통합 서비스
    ├── db_service.dart      # SQLite DB 관리 서비스
    └── korean_number_converter.dart # 숫자->한글 변환 유틸리티
```

## 향후 계획 (Roadmap)

- 소셜 공유 기능 (운동 완료 스크린샷 생성)
- 구글/애플 로그인 연동 및 클라우드 동기화
- 웨어러블(Apple Watch, Galaxy Watch) 앱 확장
- 주간/월간 운동 통계 대시보드
