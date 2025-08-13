//
//  ReactionButton.swift
//  Drop
//
//  Created by 水原樹 on 2025/07/27.
//

import SwiftUI

struct ReactionButton: View {
    let emoji: String
    let count: Int
    let onTap: () -> Void
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            onTap()
        }) {
            HStack(spacing: 6) {
                Text(emoji)
                    .font(.system(.body))
                Text("\(count)")
                    .font(.system(.caption, design: .rounded, weight: .medium))
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gray.opacity(0.1))
            )
        }
        .buttonStyle(ModernButtonStyle())
    }
}
