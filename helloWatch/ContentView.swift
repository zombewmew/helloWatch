//
//  ContentView.swift
//  helloWatch
//
//  Created by christina on 29.08.2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var hk = HealthKitManager.shared

    var body: some View {
        VStack(spacing: 24) {
            Text("helloWatch")
                .font(.largeTitle).bold()

            VStack {
                Text("Steps Today")
                    .font(.headline)
                Text("\(hk.todaySteps)")
                    .font(.system(size: 48, weight: .semibold, design: .rounded))
            }

            VStack {
                Text("Heart Rate")
                    .font(.headline)
                Text(hk.lastHeartRate.map { "\($0) bpm" } ?? "—")
                    .font(.title2)
            }

            Button("Update") {
                hk.refreshAll()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .onAppear {
            hk.requestAuthorization()
        }
    }
}

#Preview {
    ContentView()
}
