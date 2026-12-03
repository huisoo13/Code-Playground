# SwiftUI 길게 눌러 확인하기 샘플

버튼을 일정 시간 동안 누르고 있어야 작업을 시작하는 확인 시트와 독립 버튼을 보여주는 SwiftUI 예제입니다.

## 최소 버전

iOS 26.6 이상 (Xcode 앱 타깃의 배포 대상)

## 시연 영상

버튼을 일찍 놓으면 진행률이 초기화됩니다. 다시 길게 누르면 처리와 완료 상태를 거쳐 시트가 닫힙니다.

![버튼에서 손을 일찍 뗀 뒤 다시 길게 눌러 작업을 완료하는 시연](hold-to-confirm-demo.gif)

## 구성

- **확인 시트** — `confirmationDialog(config:isPresented:action:)`으로 확인 UI를 표시합니다. `ConfirmationConfig`에서 버튼 문구, 색상, 아이콘, 누르는 시간 등을 설정할 수 있습니다.
- **길게 누르기** — 기본 설정에서 버튼을 1.6초 동안 누르면 비동기 작업을 시작합니다. 누르는 동안 진행률을 표시하고, 너무 일찍 손을 떼면 진행률을 초기화하면서 흔들림과 햅틱 피드백을 줍니다.
- **처리 및 완료** — 처리 중에는 스피너를, 작업이 끝나면 체크 표시와 완료 애니메이션을 보여준 뒤 시트를 닫습니다. 예제 앱의 삭제 작업은 1.5초 대기로 시뮬레이션합니다.
- **독립 버튼** — `HoldToConfirmButton` 프리뷰에서 시트 없이 버튼의 진행, 처리, 완료 상태를 확인할 수 있습니다.

## 실행하기

Xcode에서 `swiftui-hold-to-confirm-button.xcodeproj`를 열어 실행합니다. 처음 표시되는 시트에서 `Hold to Delete`를 짧게 눌렀다 떼거나 끝까지 눌러 두 동작을 비교합니다. 화면의 `Open` 버튼으로 시트를 다시 열 수 있습니다.

## 주요 파일

| 파일 | 역할 |
| --- | --- |
| [`Scene/ContentView.swift`](Scene/ContentView.swift) | 확인 시트 표시와 예제 비동기 작업 |
| [`Scene/ConfirmationDialog.swift`](Scene/ConfirmationDialog.swift) | 설정 모델, 시트 모디파이어, 진행 및 완료 애니메이션 |
| [`Source/HoldToConfirmButton.swift`](Source/HoldToConfirmButton.swift) | 독립 버튼 구현과 프리뷰 |

## 사용 기술

SwiftUI의 `onLongPressGesture`, `sheet`, `keyframeAnimator`, `sensoryFeedback`, Combine의 `Timer.publish`, Swift Concurrency

## 참고 자료

이 예제는 Kavsoft의 SwiftUI 튜토리얼을 참고해 만들었습니다. [Kavsoft YouTube 채널](https://www.youtube.com/@Kavsoft)
