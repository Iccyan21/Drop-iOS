//
//  ModernButtonStyle.swift
//  Drop
//
//  Created by 水原樹 on 2025/07/28.
//

import SwiftUI


struct ModernButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.2), value: configuration.isPressed)
    }
}
