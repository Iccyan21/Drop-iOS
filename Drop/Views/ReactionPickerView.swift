//
//  ReactionPickerView.swift
//  Drop
//
//  Created by 水原樹 on 2025/07/27.
//

import SwiftUI

struct ReactionPickerView: View {
    let onReactionSelected: (String) -> Void
    @Environment(\.dismiss) var dismiss
    
    private let commonReactions = ["❤️", "👍", "😂", "😮", "😢", "🔥", "🎉", "👏", "😍", "🤔", "😡", "👀"]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 32) {
                // Quick Reactions
                VStack(alignment: .leading, spacing: 20) {
                    Text("Quick Reactions")
                        .font(.system(.title3, design: .rounded, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    LazyVGrid(
                        columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 6),
                        spacing: 12
                    ) {
                        ForEach(commonReactions, id: \.self) { emoji in
                            Button(action: {
                                onReactionSelected(emoji)
                                dismiss()
                            }) {
                                Text(emoji)
                                    .font(.title2)
                                    .frame(width: 48, height: 48)
                                    .background(
                                        Circle()
                                            .fill(Color.gray.opacity(0.1))
                                    )
                            }
                            .buttonStyle(ModernButtonStyle())
                        }
                    }
                }
                
                Spacer()
                
                // More Options Button
                Button(action: {
                    // Open full emoji picker
                }) {
                    HStack(spacing: 12) {
                        Image(systemName: "face.smiling")
                            .font(.system(.body, weight: .medium))
                        Text("More Reactions")
                            .font(.system(.body, design: .rounded, weight: .medium))
                    }
                    .foregroundColor(.primary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(Color.gray.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(ModernButtonStyle())
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 32)
            .navigationTitle("Add Reaction")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .font(.system(.body, design: .rounded, weight: .medium))
                    .foregroundColor(.primary)
                }
            }
        }
    }
}
