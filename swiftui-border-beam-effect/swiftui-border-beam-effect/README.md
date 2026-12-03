# SwiftUI Border Beam Effect 샘플

다채로운 빛이 뷰의 테두리를 따라 움직이는 효과를 SwiftUI로 구현한 예제입니다. 같은 모디파이어를 입력 카드와 원형 전송 버튼에 적용합니다.

## 최소 버전

iOS 18.6 이상 (Xcode 앱 타깃의 배포 대상)

## 시연 영상

입력 카드와 전송 버튼의 테두리를 따라 다채로운 빛이 순환하는 모습을 담았습니다.

![입력 카드와 전송 버튼에 적용한 Border Beam 애니메이션](../demo.gif)

## 구성

- **테두리 애니메이션** — `KeyframeAnimator`가 각도 그레이디언트를 2.5초마다 한 바퀴 회전시킵니다.
- **색상과 광채** — 선형 그레이디언트를 마스크와 블러로 테두리 주변에만 표시하고, 회전하는 각도 그레이디언트와 위치를 맞춥니다.
- **재사용 모디파이어** — `.borderBeam(...)`에서 테두리 색, 빛의 색상 배열, 퍼짐 정도, 모서리 반경과 표시 여부를 지정합니다.

## 실행하기

Xcode에서 `swiftui-border-beam-effect.xcodeproj`를 열어 실행합니다. 앱이 열리면 다크 모드의 입력 카드와 전송 버튼에서 애니메이션이 자동으로 반복됩니다.

## 주요 파일

| 파일 | 역할 |
| --- | --- |
| [`Scene/ContentView.swift`](Scene/ContentView.swift) | 입력 카드와 전송 버튼에 효과를 적용하는 예제 화면 |
| [`Source/BorderBeamEffect.swift`](Source/BorderBeamEffect.swift) | 뷰 모디파이어, 테두리 회전, 그레이디언트와 마스킹 처리 |

## 사용 기술

SwiftUI, `ViewModifier`, `KeyframeAnimator`, `AngularGradient`, `LinearGradient`, 마스킹 및 블렌드 모드

## 참고 자료

[Kavsoft · Border Beam Effect Using SwiftUI](https://www.youtube.com/watch?v=DHqLSjgBNPY)
