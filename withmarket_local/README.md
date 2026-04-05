# withmarket_local (Flutter)

`withmarket` 느낌으로 화면을 꾸민 **로컬 전용 미니 쇼핑 앱**입니다.
- 서버/로그인/실결제 없이 동작
- 안드로이드 APK로 설치 가능
- 장바구니는 기기 내부(`SharedPreferences`)에 저장

## 구현된 화면/기능
- 홈: 메인 배너, 검색, 카테고리 칩, 상품 카드
- 상품 상세: 이미지/가격/설명 + 장바구니 담기
- 장바구니: 수량 변경, 총 합계, 로컬 주문 완료
- 마이: 로컬 앱 안내 + 메뉴 카드

## 제외된 기능
- 회원가입/로그인
- 실결제(PG)
- 관리자 페이지
- 서버 API 연동

---

## 1) 개발 PC에서 실행하는 방법

```bash
cd withmarket_local
flutter pub get
flutter run
```

---

## 2) 안드로이드 휴대폰에 설치하는 방법 (가장 쉬운 방법)

### 준비물
- Windows/Mac/Linux PC (Flutter 설치)
- Android 휴대폰 + USB 케이블

### 단계별
1. 휴대폰에서 **개발자 옵션 + USB 디버깅** 켭니다.
2. PC에서 프로젝트로 이동합니다.
   ```bash
   cd withmarket_local
   ```
3. APK 빌드:
   ```bash
   flutter build apk --release
   ```
4. 생성된 APK 경로:
   - `build/app/outputs/flutter-apk/app-release.apk`
5. APK를 휴대폰에 복사합니다.
6. 휴대폰에서 APK 파일 실행 후 설치합니다.
   - 설치 시 "출처를 알 수 없는 앱 허용" 권한이 필요할 수 있습니다.

---

## 3) PC 없이 직접 설치하고 싶다면

현실적으로는 **PC 1회 사용**이 가장 쉽고 안정적입니다.
(휴대폰 단독 빌드는 Termux + Flutter 환경 세팅이 복잡해서 초보자에게 비추천)

---

## 커스터마이징 포인트
- 상품 목록 데이터: `lib/main.dart`의 `products`
- 카테고리 목록: `lib/main.dart`의 `categories`
- 메인 배너 스타일: `_MainBanner`
- 색상 테마: `ThemeData` / `ColorScheme.fromSeed`
