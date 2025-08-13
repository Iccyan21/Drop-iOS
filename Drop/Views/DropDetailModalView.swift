//
//  DropDetailView.swift
//  Drop
//
//  Created by 水原樹 on 2025/07/27.
//

import SwiftUI

struct DropDetailModalView: View {
    @State private var drop: Drop
    @State private var showReactionPicker = false
    @Environment(\.dismiss) var dismiss
    
    init(drop: Drop) {
        self._drop = State(initialValue: drop)
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    // Header Section
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(alignment: .center, spacing: 16) {
                            Text(drop.icon)
                                .font(.system(size: 48))
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Drop")
                                    .font(.system(.title3, design: .rounded, weight: .semibold))
                                    .foregroundColor(.primary)
                                
                                Text(formatTime(drop.timestamp))
                                    .font(.system(.caption, design: .rounded))
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                        }
                        
                        // Content
                        Text(drop.content)
                            .font(.system(.body, design: .default))
                            .lineSpacing(4)
                            .foregroundColor(.primary)
                    }
                    
                    // Reactions Section
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Reactions")
                            .font(.system(.title3, design: .rounded, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        if !drop.reactions.isEmpty {
                            LazyVGrid(
                                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4),
                                spacing: 8
                            ) {
                                ForEach(Array(drop.reactions.keys.sorted()), id: \.self) { emoji in
                                    ReactionButton(
                                        emoji: emoji,
                                        count: drop.reactions[emoji] ?? 0,
                                        onTap: {
                                            withAnimation(.spring(response: 0.3)) {
                                                drop = drop.removeReaction(emoji: emoji)
                                            }
                                        }
                                    )
                                }
                            }
                        } else {
                            Text("リアクションがありません💀")
                                .font(.system(.body, design: .rounded))
                                .foregroundColor(.secondary)
                        }
                        
                        
                        
                        // Add Reaction Button
                        Button(action: {
                            showReactionPicker = true
                        }) {
                            HStack(spacing: 12) {
                                Image(systemName: "plus")
                                    .font(.system(.body, weight: .medium))
                                Text("リアクションを追加する")
                                    .font(.system(.body, design: .rounded, weight: .medium))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(Color.black)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                        .buttonStyle(ModernButtonStyle())
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 32)
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.system(.body, weight: .medium))
                            .foregroundColor(.primary)
                            .frame(width: 32, height: 32)
                            .background(Color.gray.opacity(0.1))
                            .clipShape(Circle())
                    }
                }
            }
        }
        .sheet(isPresented: $showReactionPicker) {
            ReactionPickerView { selectedEmoji in
                withAnimation(.spring(response: 0.3)) {
                    drop = drop.addReaction(emoji: selectedEmoji)
                }
            }
        }
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, HH:mm"
        return formatter.string(from: date)
    }
}
