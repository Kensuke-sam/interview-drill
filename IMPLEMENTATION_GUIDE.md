# Interview Drill 実装ガイド

## 1. Xcodeでの新規プロジェクト作成手順

このフォルダには XcodeGen 用の `project.yml` を置いているので、まずは次で Xcode プロジェクトを生成できます。

```sh
xcodegen generate
open InterviewDrill.xcodeproj
```

手作業で作る場合は、Xcode で `File > New > Project...` を開き、`iOS > App` を選びます。

- Product Name: `InterviewDrill`
- Interface: `SwiftUI`
- Language: `Swift`
- Minimum Deployments: `iOS 17.0`
- Storage: SwiftData を使うので、生成後に `InterviewDrillApp.swift` をこのリポジトリの内容に差し替えます。
- 録音を使う場合は `Info.plist` または Build Settings に `Privacy - Microphone Usage Description` を追加します。

## 2. ファイル構成

```text
InterviewDrill/
  InterviewDrillApp.swift
  Models/
    InterviewQuestion.swift
    PracticeSession.swift
  ViewModels/
    PracticeViewModel.swift
  Services/
    RecordingManager.swift
    PlaybackManager.swift
  Views/
    HomeView.swift
    QuestionListView.swift
    PracticeView.swift
    ReflectionView.swift
    HistoryDetailView.swift
```

## 3. 各Swiftファイルの完成コード

完成コードは上の構成どおり、このリポジトリ内に省略なしで配置済みです。XcodeGen で生成した場合は、そのままビルド対象に入ります。

## 4. 実装順序

1. `PracticeSession` と `InterviewQuestion` を作り、保存するデータと質問リストを決める。
2. `HomeView` と `QuestionListView` を作り、画面遷移を通す。
3. `PracticeViewModel` と `PracticeView` を作り、60秒タイマーを動かす。
4. `ReflectionView` で自己評価とメモを SwiftData に保存する。
5. `HistoryDetailView` で保存した内容を表示する。
6. Phase 2 として `RecordingManager` と `PlaybackManager` を追加し、録音と再生をつなぐ。

## 5. つまずきやすいポイント

- SwiftData は `@Model` を付けたクラスを `.modelContainer(for:)` に登録しないと保存できません。
- iOS Simulator の録音は Mac 側のマイク権限にも影響されます。録音が動かない場合も、メモ保存までできれば Phase 1 のMVPとして説明できます。
- `@Query` は SwiftData の保存内容を自動で画面に反映します。履歴一覧を手動更新する必要はありません。
- タイマーは画面を戻ると止めるようにしています。動きっぱなしになると初心者には原因調査が難しいためです。
- 録音ファイルはアプリの Documents フォルダに `.m4a` として保存し、SwiftData にはファイル名だけを残しています。

## 6. 面接でこのアプリをどう説明するかの30秒トーク

「明日の面接前に、自分が一番困っていた“回答を60秒で整理して話す練習”に絞って、Interview Drill というSwiftUIアプリを作りました。質問を選び、60秒タイマーで回答練習をして、直後に自己評価・よかった点・改善点・次に意識することをSwiftDataで保存できます。最初から大きく作らず、Phase 1では質問選択、タイマー、振り返り保存までをMVPにし、Phase 2でAVFoundationの録音と再生を追加しました。モバイル経験は浅いですが、自分の課題から逆算して、実際に使える形まで短時間で設計・実装・デバッグした点を話したいです。」

## 7. 技術説明チートシート

- SwiftUI: 画面を宣言的に作るために使いました。`HomeView`、`QuestionListView`、`PracticeView`、`ReflectionView`、`HistoryDetailView` に画面を分けています。
- MVVM寄り: `PracticeViewModel` にタイマーと録音状態を寄せ、Viewは表示とボタン操作に集中させています。
- SwiftData: `PracticeSession` を `@Model` にして、評価・メモ・練習時間・録音ファイル名をローカル保存しています。
- AVFoundation: `RecordingManager` で録音、`PlaybackManager` で再生を担当しています。SwiftDataには音声本体ではなくファイル名だけを保存します。
- デバッグ: XCUITestで「録音付き保存」「再起動後の履歴表示」「録音再生」まで確認しています。テスト時だけ保存データを初期化し、確認のたびに履歴が増え続けないようにしました。

## 8. 面接直前セルフチェック

1. Xcodeで `InterviewDrill.xcodeproj` を開く。
2. Scheme が `InterviewDrill`、Run先が iPhone Simulator になっていることを確認する。
3. Runして、ホーム画面が表示されることを確認する。
4. `練習を始める` から質問を選び、タイマーと録音を試す。
5. 振り返りを保存し、ホームの履歴から詳細を開く。
6. 録音がある履歴で `再生` が `停止` に切り替わることを確認する。
