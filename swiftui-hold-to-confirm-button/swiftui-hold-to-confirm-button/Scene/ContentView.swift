//
//  ContentView.swift
//  swiftui-hold-to-confirm-button
//
//  Created by Huisoo on 12/2/26.
//

import SwiftUI

struct ContentView: View {

    @State private var isPresented: Bool = false
    
    var body: some View {
        NavigationStack {
            VStack {
                Button {
                    isPresented.toggle()
                } label: {
                    Text("Open")
                }

            }
            .navigationTitle("Confirmation Dialog")
        }
        .confirmationDialog(config: .init(), isPresented: $isPresented) {
            /// Some Task
            
            try? await Task.sleep(for: .seconds(1.5))
        }
        .onAppear {
            isPresented = true
        }
    }
}

#Preview {
    ContentView()
}
