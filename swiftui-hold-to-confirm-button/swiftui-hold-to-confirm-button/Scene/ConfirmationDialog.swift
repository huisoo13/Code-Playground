//
//  ConfirmationDialog.swift
//  swiftui-hold-to-confirm-button
//
//  Created by Huisoo on 12/2/26.
//

import SwiftUI
import Combine

struct ConfirmationConfig {
    var tint: Color = .red
    var symbol: String = "trash"
    var title: String = "Delete Account?"
    var description: String = "Lorem Ipsum is simply dummy text of the printing and typesetting industry."
    var buttonText: String = "Hold to Delete"
    var processingButtonText: String = "Deleting..."
    var completedButtonText: String = "Deleted"
    var buttonTextColor: Color = .white
    var buttonProgressTint: Color = .black
    var cautionText: String? = "Caution: This action cannot be undone"
    var holdDuration: CGFloat = 1.6
    var showsCloseButton: Bool = true
    var showsDragIndicator: Bool = true
}

extension View {
    @ViewBuilder
    func confirmationDialog(config: ConfirmationConfig, isPresented: Binding<Bool>, action: @escaping () async -> Void) -> some View {
        self
            .sheet(isPresented: isPresented) {
                ConfirmationDialog(config: config, action: action)
                    .padding(16)
                    .presentationDetents([.height(350)])
                    .presentationDragIndicator(config.showsDragIndicator ? .visible : .hidden)
                    .presentationBackground(.windowBackground.opacity(0.1))
                    .ignoresSafeArea(.all, edges: .bottom)
            }
    }
}


fileprivate struct ConfirmationDialog: View {
    
    @Environment(\.dismiss) private var dismiss
    
    var config: ConfirmationConfig
    var action: () async -> Void
    
    @State private var isHolding: Bool = false
    @State private var holdDuration: CGFloat = 0
    @State private var pulseTrigger: Bool = false
    @State private var failTrigger: Bool = false
    @State private var isScheduled: Bool = false
    @State private var isCompleted: Bool = false
    
    var body: some View {
        VStack(spacing: 16) {
            VStack(spacing: 16) {
                iconView()
                
                textContentsView()
            }
            .frame(maxHeight: .infinity)
            .padding(.top, 10)
            
            VStack(spacing: 10) {
                /// HoldToConfirmButton 으로 별도 분리해서 사용 가능하도록 수정
                actionButton()
                
                if let cautionText = config.cautionText {
                    Text(cautionText)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 16)
        .overlay(alignment: .topLeading) {
            if config.showsCloseButton && !isScheduled {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .frame(width: 20, height: 30)
                }
                .buttonStyle(.glass)
            }
        }
        .animation(.smooth(duration: 0.3, extraBounce: 0), value: isScheduled)
        .sensoryFeedback(.selection, trigger: isHolding) { $1 }
        .sensoryFeedback(.selection, trigger: isScheduled) { $1 }
        .sensoryFeedback(.error, trigger: failTrigger)
        .onChange(of: isScheduled) { oldValue, newValue in
            guard newValue else { return }
            
            Task {
                await action()
                
                withAnimation(.snappy(duration: 0.3, extraBounce: 0)) {
                    isCompleted = true
                }
                
                try? await Task.sleep(for: .seconds(1.8))
                dismiss()
            }
        }
        .interactiveDismissDisabled(isScheduled || isHolding)
    }
    
    @ViewBuilder
    private func actionButton() -> some View {
        HStack(spacing: 10) {
            Image(systemName: isCompleted ? "checkmark": config.symbol)
                .opacity(isScheduled && !isCompleted ? 0 : 1)
                .overlay{
                    if isScheduled && !isCompleted {
                        ProgressView()
                            .tint (config.buttonTextColor)
                            .controlSize(.mini)
                    }
                }
            Text (isScheduled ? (isCompleted ? config.completedButtonText : config.processingButtonText)
                  : (isHolding ? "Keep Holding" : config.buttonText))
        }
        .animation(.linear(duration: 0.1), value: isHolding)
        .foregroundStyle(isCompleted ? .white: config.buttonTextColor)
        .fontWeight(.medium)
        .frame(height: 48)
        .padding(.horizontal, 15)
        .frame(maxWidth: .infinity)
        .background {
            let scaleX = max(min(holdDuration / config.holdDuration, 1), 0)
            
            Rectangle()
                .fill(config.buttonProgressTint.tertiary)
                .scaleEffect(x: scaleX, anchor: .leading)
                .clipShape(.capsule)
        }
        .background(isCompleted ? Color.green : config.tint, in: .capsule)
        .contentShape(.capsule)
        .onLongPressGesture(minimumDuration: 0) {
            
        } onPressingChanged: { status in
            isHolding = status
            if status {
                pulseTrigger.toggle()
            }
        }
        .background {
            if isHolding && !isScheduled {
                Rectangle()
                    .foregroundStyle(.clear)
                    .onReceive(Timer.publish(every: 0.01, on: .current, in: .default).autoconnect()) { _ in
                        holdDuration += 0.01

                        if holdDuration >= config.holdDuration {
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
    }
    
    @ViewBuilder
    private func iconView() -> some View {
        ZStack {
            let tint = isCompleted ? Color.green : config.tint
            
            Circle()
                .fill(tint.opacity(0.12))
                .pulse(trigger: pulseTrigger, isActive: isHolding, tint: config.tint, duration: config.holdDuration)
            
            Circle()
                .fill(Color.green)
                .frame(width: 50, height: 50)
                .opacity(isCompleted ? 1 : 0)
            
            Image(systemName: config.symbol)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .fontWeight(.medium)
                .foregroundStyle(config.tint)
                .frame(width: 50, height: 50)
                .wiggle(isActive: isHolding && !isScheduled)
                .opacity(isCompleted ? 0 : 1)

            if isCompleted {
                Image(systemName: "checkmark")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .fontWeight(.medium)
                    .foregroundStyle(.white)
                    .frame(width: 18, height: 18)
                    .transition(.symbolEffect(.drawOn))
            }
        }
        .frame(width: 100, height: 100)
        .overlay {
            if isCompleted {
                BurstAnimationView()
            }
        }
    }
    
    @ViewBuilder
    private func textContentsView() -> some View {
        VStack(spacing: 12) {
            Text(config.title)
                .font(.title.bold())
                .lineLimit(1)
            
            Text(config.description)
                .font(.callout)
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .multilineTextAlignment(.center)
    }
}

fileprivate extension View {
    @ViewBuilder
    func wiggle(isActive: Bool) -> some View {
        self
            .keyframeAnimator(initialValue: CGFloat.zero, repeating: isActive) { content, value in
                content
                    .rotationEffect(isActive ? .degrees(value) : .degrees(0))
            } keyframes: { _ in
                LinearKeyframe(-5, duration: 0.07)
                LinearKeyframe(5, duration: 0.07)
            }

    }
    
    @ViewBuilder
    func pulse(trigger: Bool, isActive: Bool, tint: Color, duration: CGFloat) -> some View {
        self
            .background {
                Circle()
                    .stroke(tint.opacity(0.25), lineWidth: 2)
                    .animation(.linear(duration: 0.15)) {
                        $0.opacity(isActive ? 1 : 0)
                    }
                    .keyframeAnimator(initialValue: CGFloat.zero, trigger: trigger) { content, value in
                        let progress = (value - 1) / 0.6
                        let opacity = 1 - progress
                        let initialOpacity = progress / 0.1
                        
                        content
                            .opacity(initialOpacity)
                            .opacity(opacity)
                            .scaleEffect(value)
                    } keyframes: { _ in
                        MoveKeyframe(1.0)
                        LinearKeyframe(1.0, duration: 0.1)
                        LinearKeyframe(1.6, duration: duration)
                    }
            }
    }
    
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

fileprivate struct BurstAnimationView: View {
    
    private enum Phase {
        case idle, exploding, finished
    }
    
    @State private var phase: Phase = .idle
    
    var body: some View {
        let radius: CGFloat = 70
        let count: Int = 12
        
        ZStack {
            ForEach(0..<count, id: \.self) { index in
                let angle = Double(index) / Double(count) * 2 * .pi
                let isLarge = index.isMultiple(of: 2)
                let distance = phase == .idle ? 0 : radius * (isLarge ? 1.0 : 0.8)
                let size: CGFloat = isLarge ? 6 : 3
                
                Circle()
                    .fill(.green.opacity(isLarge ? 1 : 0.6))
                    .frame(width: size, height: size)
                    .opacity(phase == .exploding ? 1 : 0)
                    .offset(x: cos(angle) * distance, y: sin(angle) * distance)
                
            }
        }
        .onAppear(perform: animate)
    }
    
    private func animate() {
        withAnimation(.smooth(duration: 0.65, extraBounce: 0), completionCriteria: .logicallyComplete) {
            phase = .exploding
        } completion: {
            withAnimation(.easeInOut(duration: 0.25)) {
                phase = .finished
            }
        }
    }
}

#Preview {
    ContentView()
}
