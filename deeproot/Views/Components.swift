//
//  Components.swift
//  deeproot
//
//  Created by AJ Mastrangelo on 1/12/26.
//

import SwiftUI

// Pulsing circle for active status
struct PulsingCircle: View {
    let color: Color
    let size: CGFloat
    @State private var scale: CGFloat = 1.0
    @State private var opacity: Double = 1.0
    
    init(color: Color, size: CGFloat = 12) {
        self.color = color
        self.size = size
    }
    
    var body: some View {
        ZStack {
            Circle()
                .fill(color.opacity(0.3))
                .frame(width: size, height: size)
                .scaleEffect(scale)
                .opacity(opacity)
            
            Circle()
                .fill(color)
                .frame(width: size, height: size)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                scale = size == 12 ? 1.5 : 1.8
                opacity = 0.3
            }
        }
    }
}
