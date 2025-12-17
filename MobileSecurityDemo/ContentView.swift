//
//  ContentView.swift
//  MobileSecurityDemo
//
//  Created by Sumit Kumar on 16/12/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Image(systemName: "shield.lefthalf.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .foregroundStyle(.tint)

                Text("Mobile Security Demo")
                    .font(.title2)
                    .bold()

                NavigationLink("Open Demo") {
                    CryptoDemoView()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

                Spacer()
            }
            .padding()
            .navigationTitle("Home")
        }
    }
}

#Preview {
    ContentView()
}
