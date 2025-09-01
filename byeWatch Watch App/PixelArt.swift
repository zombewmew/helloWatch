//
//  PixelHeart.swift
//  helloWatch
//
//  Created by christina on 01.09.2025.
//

import SwiftUI

struct PixelArt: View {
    let map: [[Int]]
    let colors: [Int: Color]
    let pixel: CGFloat
    let spacing: CGFloat

    var body: some View {
        VStack(spacing: spacing) {
            ForEach(map.indices, id: \.self) { r in
                HStack(spacing: spacing) {
                    ForEach(map[r].indices, id: \.self) { c in
                        let code = map[r][c]
                        Rectangle()
                            .fill(colors[code] ?? .clear)
                            .frame(width: pixel, height: pixel)
                    }
                }
            }
        }
        .drawingGroup()
    }
}
