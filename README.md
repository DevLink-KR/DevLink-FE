
# DevLink — Frontend

> 개발자와 개발자를 연결하다.
>
> Developer Project Matching Platform

## Overview

**DevLink**는 개발자의 기술 스택, 희망 역할, 관심 분야를 기반으로
적합한 프로젝트와 팀원을 추천하는 개발자 매칭 플랫폼입니다.

이 레포지토리는 DevLink의 Flutter 기반 모바일 애플리케이션을 관리합니다.

## Tech Stack

### Frontend

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Riverpod](https://img.shields.io/badge/Riverpod-02569B?style=for-the-badge)

### Development Tools

![Android Studio](https://img.shields.io/badge/Android_Studio-3DDC84?style=for-the-badge&logo=androidstudio&logoColor=white)
![Xcode](https://img.shields.io/badge/Xcode-147EFB?style=for-the-badge&logo=xcode&logoColor=white)
![Figma](https://img.shields.io/badge/Figma-F24E1E?style=for-the-badge&logo=figma&logoColor=white)
![GitHub](https://img.shields.io/badge/GitHub-181717?style=for-the-badge&logo=github&logoColor=white)

## Features

- JWT 기반 회원 인증
- 개발자 프로필 등록 및 관리
- 프로젝트 모집 및 검색
- 사용자 맞춤형 프로젝트 추천
- 매칭 점수 및 추천 이유 제공
- 프로젝트 지원 및 모집 관리

## Project Structure

```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── network/
│   ├── router/
│   ├── storage/
│   ├── theme/
│   └── widgets/
└── features/
    ├── auth/
    ├── profile/
    └── project/
```

Feature-first 구조를 기반으로 기능별 책임을 분리하고,
코드의 유지보수성과 확장성을 고려하여 설계합니다.

## Getting Started

### Install Dependencies

```bash
flutter pub get
```

### Run Application

```bash
flutter run
```

### Code Analysis & Test

```bash
flutter analyze
flutter test
```

## Supported Platforms

![Android](https://img.shields.io/badge/Android-3DDC84?style=flat-square&logo=android&logoColor=white)
![iOS](https://img.shields.io/badge/iOS-000000?style=flat-square&logo=apple&logoColor=white)

## Developer

| Name | Role | GitHub |
| --- | --- | --- |
| 이재용 | PO / Frontend | [@digerati09](https://github.com/digerati09) |

## Project Status

![Status](https://img.shields.io/badge/Status-In_Development-2563EB?style=flat-square)

- 경북소프트웨어마이스터고등학교
- 기술연수 프로젝트
- 2인 팀 프로젝트

---

<div align="center">

**DevLink — Connect Developers, Build Together.**

</div>
