//
//  ContentView.swift
//  byeWatch Watch App
//
//  Created by christina on 31.08.2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var hk = WatchHealthKitManager.shared

    var body: some View {
        VStack(spacing: 8) {
            PixelHeartBeatView(bpm: hk.lastHeartRate)

            Text(hk.lastHeartRate.map { "\($0) bpm" } ?? "—")
                .font(.title2).bold()
                .contentTransition(.numericText())

            LifeLineView()
        }
        .padding()
        .onAppear { hk.requestAuthAndStart() }
    }
}

#Preview {
    ContentView()
}
