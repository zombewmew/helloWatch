//
//  HeartBeatView.swift
//  helloWatch
//
//  Created by christina on 01.09.2025.
//

import SwiftUI
import WatchKit

struct HeartBeatView: View {
    let bpm: Int?
    @State private var isOn = false
    @State private var animKey = 0

    private var halfBeat: Double {
        guard let b = bpm, b > 0 else { return 0.5 }
        let period = max(0.4, min(2.0, 60.0 / Double(b)))
        return period / 2.0
    }

    var body: some View {
        Image(systemName: "heart.fill")
            .font(.system(size: 56, weight: .regular))
            .symbolRenderingMode(.palette)
            .foregroundStyle(.red, .red.opacity(0.35))
            .scaleEffect(isOn ? 1.12 : 0.88)
            .shadow(radius: isOn ? 6 : 1)
            .animation(.easeInOut(duration: halfBeat).repeatForever(autoreverses: true), value: isOn)
            .id(animKey)
            .onAppear {
                isOn = true
            }
            .onChange(of: bpm) { _, new in
                guard new != nil else { return }
                restartAnimationAndHaptic()
            }
    }

    private func restartAnimationAndHaptic() {
        isOn = false
        animKey &+= 1
        DispatchQueue.main.async { isOn = true }
        WKInterfaceDevice.current().play(.click)
    }
}
