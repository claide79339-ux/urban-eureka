name: Build ProPlay APK

on:
  push:
    branches: [ "main" ]
  workflow_dispatch:

jobs:
  build:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Set up Java 17
        uses: actions/setup-java@v4
        with:
          distribution: 'temurin'
          java-version: '17'

      - name: Set up Flutter
        uses: subosito/flutter-action@v2
        with:
          channel: 'stable'

      - name: Create Flutter project and build APK
        run: |
          flutter create --org com.proplay.app --project-name proplay_player temp_app
          cp lib/main.dart temp_app/lib/main.dart
          cd temp_app
          flutter pub add video_player file_picker
          flutter build apk --release

      - name: Upload APK
        uses: actions/upload-artifact@v4
        with:
          name: proplay-video-player-apk
          path: temp_app/build/app/outputs/flutter-apk/app-release.apk

