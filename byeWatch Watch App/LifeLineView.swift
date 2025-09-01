//
//  LifeLineView.swift
//  helloWatch
//
//  Created by christina on 01.09.2025.
//

import SwiftUI

struct LifeLineView: View {
    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            let midX = size.width * 0.5
            let lineY = size.height * 0.7

            ZStack {
                // left
                pulseShape()
                    .stroke(Color.green, style: StrokeStyle(lineWidth: 2,
                                                            lineCap: .round,
                                                            lineJoin: .round))
                    .scaleEffect(x: -1, y: 1, anchor: .center)
                    .frame(width: midX, height: 30)
                    .position(x: midX/2, y: lineY)
                // right
                Path { p in
                    p.move(to: CGPoint(x: midX, y: lineY))
                    p.addLine(to: CGPoint(x: size.width, y: lineY))
                }
                .stroke(Color.green, lineWidth: 2)                

                // TODO: find walking animation
                Image(systemName: "figure.walk")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .foregroundStyle(.green)
                    .position(x: midX, y: lineY - 12)
            }
        }
        .frame(height: 50)
    }

    private func pulseShape() -> Path {
        var path = Path()
        let h: CGFloat = 30
        let w: CGFloat = 100

        path.move(to: CGPoint(x: 0, y: h/2))
        path.addLine(to: CGPoint(x: w*0.1, y: h*0.6))
        path.addLine(to: CGPoint(x: w*0.2, y: h*0.5))
        path.addLine(to: CGPoint(x: w*0.3, y: h*0.35))
        path.addLine(to: CGPoint(x: w*0.4, y: h*0.65))
        path.addLine(to: CGPoint(x: w*0.5, y: h*0.1))
        path.addLine(to: CGPoint(x: w*0.6, y: h*0.8))
        path.addLine(to: CGPoint(x: w*0.7, y: h*0.5))
        path.addLine(to: CGPoint(x: w, y: h*0.5))

        return path
    }
}
