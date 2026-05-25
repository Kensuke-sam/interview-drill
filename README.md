# Interview Drill

Interview Drill is a small iOS app for practicing internship interview answers.
It lets you choose an interview question, answer it with a 60-second timer, record your voice, and save a short self-review locally.

![Interview Drill home screen](Docs/screenshot-home.png)

## Why I Built This

I built this app right before an iOS internship interview, starting from my own problem: I needed a simple way to practice speaking clearly within 60 seconds.

The goal was not to build a large product. The goal was to define a realistic MVP, ship it quickly, and be able to explain the design and debugging process.

## Features

- Choose from common iOS internship interview questions
- Practice with a 60-second timer
- Start and stop optional voice recording
- Save self-review notes and a 1-5 rating
- View practice history
- Replay saved recordings from the history detail screen

## Tech Stack

- SwiftUI for the UI
- SwiftData for local practice history
- AVFoundation for recording and playback
- MVVM-inspired structure for the practice timer and recording state
- XCUITest for the main user flow

## Architecture

```text
InterviewDrill/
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

`PracticeViewModel` owns the timer and recording state. SwiftUI views stay focused on rendering and user actions. SwiftData stores only the recording file name, while the actual `.m4a` audio file is saved in the app's Documents directory.

## Requirements

- Xcode 16 or later
- iOS 17.0+
- iPhone Simulator or device

## Run

Open the Xcode project directly:

```sh
open InterviewDrill.xcodeproj
```

Then select the `InterviewDrill` scheme and run it on an iPhone Simulator.

If you want to regenerate the project from `project.yml`, install XcodeGen and run:

```sh
xcodegen generate
```

## Test

The simulator name can differ by Xcode version. Check available destinations with
`xcrun simctl list devices available`, then replace the destination if needed.
This repository was verified locally with `iPhone 17` on iOS `26.5`.

```sh
xcodebuild test \
  -project InterviewDrill.xcodeproj \
  -scheme InterviewDrill \
  -destination 'platform=iOS Simulator,name=iPhone 17,OS=26.5' \
  -derivedDataPath .build/DerivedData \
  CODE_SIGNING_ALLOWED=NO
```

The UI test covers:

- Start practice
- Select a question
- Start and stop the timer
- Start and stop recording
- Save a reflection
- Relaunch the app
- Open history detail
- Play and stop the saved recording

## Data and Privacy

Interview Drill does not use a backend, login, or external API. Practice notes are stored locally with SwiftData, and recordings are saved as local `.m4a` files inside the app sandbox.

## 30-Second Interview Pitch

明日の面接前に、自分が一番困っていた「回答を60秒で整理して話す練習」に絞って、Interview DrillというSwiftUIアプリを作りました。質問を選んでタイマーで練習し、直後に自己評価・よかった点・改善点・次に意識することをSwiftDataで保存できます。最初は質問選択、タイマー、振り返り保存だけのMVPにして、あとからAVFoundationで録音と再生を追加しました。モバイル経験は浅いですが、自分の課題から逆算して、短時間で設計・実装・デバッグまで通した点を話したいです。

## What I Would Improve Next

- Add question categories
- Add simple charts for rating trends
- Add export/share for practice notes
- Improve accessibility labels and dynamic type support
