//
//  DropAnnotationView.swift
//  Drop
//
//  Created by 水原樹 on 2025/07/27.
//

import SwiftUI

struct DropAnnotationView: View {
    let drop: Drop
    @State private var showModal = false
    
    var body: some View {
        Button(action: {
            showModal = true
        }) {
            Text(drop.icon)
                .font(.title2)
                .frame(width: 40, height: 40)
                .background(
                    Circle()
                        .fill(.white)
                        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(showModal ? 0.95 : 1.0)
        .animation(.spring(response: 0.2), value: showModal)
        .sheet(isPresented: $showModal) {
            DropDetailModalView(drop: drop)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.hidden)
        }
    }
}
