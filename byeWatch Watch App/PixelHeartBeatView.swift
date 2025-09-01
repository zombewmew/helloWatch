//
//  PixelHeartBeatView.swift
//  helloWatch
//
//  Created by christina on 01.09.2025.
//

import SwiftUI

struct PixelHeartBeatView: View {
    let bpm: Int?

    @State private var isOn = false
    @State private var animKey = 0

    private var period: Double {
        guard let b = bpm, b > 0 else { return 1.0 }
        return max(0.4, min(2.0, 60.0 / Double(b)))
    }

    private let heart: [[Int]] = [
        [0,0,1,1,0,0,0,1,1,0,0],
        [0,1,1,1,1,0,1,1,1,1,0],
        [1,1,1,1,1,1,1,1,1,1,1],
        [1,1,1,1,1,1,1,1,1,1,1],
        [0,1,1,1,1,1,1,1,1,1,0],
        [0,0,1,1,1,1,1,1,1,0,0],
        [0,0,0,1,1,1,1,1,0,0,0],
        [0,0,0,0,1,1,1,0,0,0,0],
        [0,0,0,0,0,1,0,0,0,0,0],
    ]

    var body: some View {
        let pixel: CGFloat = 6
        let spacing: CGFloat = 1

        PixelArt(map: heart,
                 colors: [0: .clear,
                          1: .red,
                          2: Color(red: 0.6, green: 0, blue: 0)],
                 pixel: pixel,
                 spacing: spacing
        )
        .scaleEffect(isOn ? 1.12 : 0.88)
        .shadow(radius: isOn ? 6 : 1)
        .animation(.easeInOut(duration: period/2).repeatForever(autoreverses: true),
                   value: isOn)
        .id(animKey)
        .onAppear { isOn = true }
        .onChange(of: bpm) { _, new in
            guard new != nil else { return }
            restartAnimationAndHaptic()
        }
        .accessibilityLabel(Text("\(bpm ?? 0) beats per minute"))
    }

    private func restartAnimationAndHaptic() {
        isOn = false
        animKey &+= 1
        DispatchQueue.main.async { isOn = true }
        WKInterfaceDevice.current().play(.click)
    }
}
