//
//  ContentView.swift
//  swiftui-border-beam-effect
//
//  Created by Huisoo on 12/3/26.
//

import SwiftUI

struct ContentView: View {
    
    var body: some View {
        VStack {
            VStack(alignment: .leading, spacing: 24) {
                TextField("Ask Anything...", text: .constant(""))
                    .padding(.top, 8)
                
                HStack(spacing: 20) {
                    Button {
                        
                    } label: {
                        Text("Model name")
                            .font(.caption)
                            .foregroundStyle(Color.primary.opacity(0.8))
                            .padding(.vertical, 8)
                            .padding(.horizontal, 16)
                            .background(.fill, in: .capsule)
                    }

                    Spacer(minLength: 0)
                    
                    Group {
                        Button {
                            
                        } label: {
                            Image(systemName: "plus")
                        }

                        Button {
                            
                        } label: {
                            Image(systemName: "cloud")
                        }

                        Button {
                            
                        } label: {
                            Image(systemName: "mic")
                        }

                        Button {
                            
                        } label: {
                            Image(systemName: "arrow.up")
                                .frame(width: 36, height: 36)
                                .borderBeam(
                                    border: .primary,
                                    beam: [.green, .blue, .pink, .orange, .indigo],
                                    beamBlur: 16,
                                    cornerRadius: 20,
                                    isEnabled: true
                                )
                                .background(.background, in: .circle)
                        }
                    }
                    .foregroundStyle(Color.primary)
                }
            }
            .padding(16)
            .background(.gray.opacity(0.1), in: .rect(cornerRadius: 20))
            .background {
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.primary.tertiary, lineWidth: 0.6)
            }
            .borderBeam(
                border: .primary,
                beam: [.green, .blue, .pink, .orange, .indigo],
                beamBlur: 16,
                cornerRadius: 20,
                isEnabled: true
            )
        }
        .padding()
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}
