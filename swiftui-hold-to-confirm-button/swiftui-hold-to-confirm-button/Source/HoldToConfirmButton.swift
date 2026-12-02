//
//  HoldToConfirmButton.swift
//  swiftui-hold-to-confirm-button
//
//  Created by Huisoo on 12/2/26.
//

import SwiftUI
import Combine

struct HoldToConfirmButton: View {
        
    var text: String
    var holdingText: String
    var scheduledText: String
    var completedText: String
    var duration: CGFloat
    
    init(_ text: String, holdingText: String, scheduledText: String, completedText: String, for duration: CGFloat = 1.5) {
        self.text = text
        self.holdingText = holdingText
        self.scheduledText = scheduledText
        self.completedText = completedText
        self.duration = duration
    }

    @State private var holdDuration: CGFloat = 0
    
    @State private var isHolding: Bool = false
    @State private var isScheduled: Bool = false
    @State private var isCompleted: Bool = false
    
    @State private var failTrigger: Bool = false

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: isCompleted ? "checkmark": "trash")
                .opacity(isScheduled && !isCompleted ? 0 : 1)
                .overlay{
                    if isScheduled && !isCompleted {
                        ProgressView()
                            .tint (.white)
                            .controlSize(.mini)
                    }
                }
            Text (isScheduled ? (isCompleted ? completedText : scheduledText) : (isHolding ? holdingText : text))
                .font(.callout.bold())
        }
        .animation(.linear(duration: 0.1), value: isHolding)
        .foregroundStyle(.white)
        .fontWeight(.medium)
        .frame(height: 48)
        .padding(.horizontal, 15)
        .frame(maxWidth: .infinity)
        .background {
            let scaleX = max(min(holdDuration / duration, 1), 0)
            
            Rectangle()
                .fill(Color.black.tertiary)
                .scaleEffect(x: scaleX, anchor: .leading)
                .clipShape(.capsule)
        }
        .background(isCompleted ? Color.green : .red, in: .capsule)
        .contentShape(.capsule)
        .onLongPressGesture(minimumDuration: 0) {
            
        } onPressingChanged: { status in
            isHolding = status
        }
        .background {
            if isHolding && !isScheduled {
                Rectangle()
                    .foregroundStyle(.clear)
                    .onReceive(Timer.publish(every: 0.01, on: .current, in: .default).autoconnect()) { _ in
                        holdDuration += 0.01

                        if holdDuration >= duration {
                            isScheduled = true
                        }
                    }
                    .onDisappear {
                        guard !isScheduled else { return }
                        failTrigger.toggle()
                        withAnimation(.snappy) {
                            holdDuration = 0
                        }
                    }
            }
        }
        .failedEffect(trigger: failTrigger)
        .animation(.smooth(duration: 0.3, extraBounce: 0), value: isScheduled)
        .sensoryFeedback(.selection, trigger: isHolding) { $1 }
        .sensoryFeedback(.selection, trigger: isScheduled) { $1 }
        .sensoryFeedback(.error, trigger: failTrigger)
        .onChange(of: isScheduled) { oldValue, newValue in
            guard newValue else { return }
            
            Task {
                /// willCompleted
                print("willComplted")
                try? await Task.sleep(for: .seconds(2))

                withAnimation(.snappy(duration: 0.3, extraBounce: 0)) {
                    isCompleted = true
                }
                
                try? await Task.sleep(for: .seconds(0.3))

                /// didCompleted
                print("didCompleted")
            }
        }
        .interactiveDismissDisabled(isScheduled || isHolding)

    }
}

fileprivate extension View {
    @ViewBuilder
    func failedEffect(trigger: Bool) -> some View {
        self
            .compositingGroup()
            .keyframeAnimator(initialValue: CGFloat.zero, trigger: trigger) { content, value in
                content
                    .offset(x: value)
            } keyframes: { _ in
                for value in [2, -2, 3, -3, 4, -4] {
                    CubicKeyframe(CGFloat(value), duration: 0.07)
                }
            }
    }
}


#Preview {
    HoldToConfirmButton("길게 눌러 삭제", holdingText: "계속 누르세요.", scheduledText: "삭제 중...", completedText: "삭제 완료")
        .padding(.horizontal, 16)
}
