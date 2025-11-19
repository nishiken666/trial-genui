# AI占いアプリ (GenUI試用プロジェクト)

FlutterのGenUIパッケージを試すための占いアプリです。

## 概要

このアプリは、Flutterの最新パッケージ[genui](https://pub.dev/packages/genui)を使用して、AIが動的にUIを生成する占いアプリケーションです。

## 主な機能

- **AI駆動のUI生成**: ユーザーの入力に応じて、AIがリアルタイムでUIを構築
- **占い結果の表示**: 名前、生年月日などの情報から運勢を占い、以下の項目を表示
  - 全体運
  - 恋愛運
  - 仕事運
  - 金運
  - ラッキーカラー
  - ラッキーナンバー
  - 今日のアドバイス

## 技術スタック

- **Flutter**: 3.38.2
- **Dart**: 3.10.0
- **genui**: 0.5.1
- **genui_firebase_ai**: 0.5.1
- **Firebase AI (Gemini API)**: AI生成エンジン

## セットアップ

### 前提条件

- Flutter SDKのインストール（fvm推奨）
- Firebaseプロジェクトの作成
- Gemini APIの有効化

### インストール手順

1. 依存関係のインストール:
```bash
fvm flutter pub get
```

2. Firebaseの設定が完了していることを確認:
   - `lib/firebase_options.dart`が存在すること
   - Firebase AIが有効化されていること

3. macOSで実行する場合、ネットワークアクセス権限が設定されていることを確認:
   - `macos/Runner/DebugProfile.entitlements`
   - `macos/Runner/Release.entitlements`

### 実行方法

```bash
fvm flutter run
```

または、VSCodeの実行ボタンからアプリを起動できます。

## 使い方

1. アプリを起動
2. テキストフィールドに以下のような情報を入力:
   - 例: `田中太郎、1990年1月1日生まれ、今日の運勢は？`
3. 送信ボタンをタップ
4. AIが占い結果をUIとして動的に生成します

## GenUIについて

GenUIは、Flutterチームが開発した新しいパッケージで、AIがリアルタイムでFlutterのUIを生成できるようにします。

### 主要なコンポーネント

- **GenUiManager**: ウィジェットカタログの管理
- **GenUiConversation**: AI会話の統合
- **FirebaseAiContentGenerator**: Firebase AI (Gemini)との連携
- **GenUiSurface**: 生成されたUIの表示

詳細は[GenUI公式ドキュメント](https://pub.dev/packages/genui)を参照してください。

## プロジェクト構成

```
lib/
  ├── main.dart              # メインアプリケーション
  └── firebase_options.dart  # Firebase設定（自動生成）
```

## ライセンス

このプロジェクトはFlutterのGenUIパッケージを試用する目的で作成されています。
