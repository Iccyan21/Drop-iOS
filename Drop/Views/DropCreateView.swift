//
//  DropCreateView.swift
//  Drop
//
//  Created by 水原樹 on 2025/07/27.
//

import SwiftUI
import MapKit
import CoreLocation

struct DropCreationView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var locationManager = LocationManager()
    
    @State private var selectedIcon = "😊"
    @State private var content = ""
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var showingIconPicker = false
    @FocusState private var isTextFieldFocused: Bool
    
    // 作成されたDropを親ビューに渡すためのクロージャ
    let onDropCreated: ((Drop) -> Void)?
    
    // カテゴリ別アイコン
    private let iconCategories = [
        "Mood": ["😊", "😎", "🤔", "😴", "🥳", "😋", "🤗", "😍", "🤪", "😌", "🙂", "😉"],
        "Weather": ["☀️", "🌧️", "❄️", "⛅", "🌈", "⚡", "🔥", "💨", "🌙", "⭐", "🌟", "💫"],
        "Food": ["🍕", "☕", "🍜", "🍰", "🍺", "🥤", "🍔", "🍣", "🥗", "🍎", "🥑", "🍓"],
        "Activity": ["🎵", "📚", "💼", "🏃", "🚶", "🛌", "🎮", "📱", "🎨", "🏋️", "🧘", "✈️"]
    ]
    
    private var allIcons: [String] {
        iconCategories.values.flatMap { $0 }
    }
    
    private var quickIcons: [String] {
        ["😊", "😎", "🤔", "☀️", "🍕", "🎵", "💼", "🏃"]
    }
    
    init(onDropCreated: ((Drop) -> Void)? = nil) {
        self.onDropCreated = onDropCreated
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 40) {
                    // ヘッダー
                    headerSection
                    
                    // Content Input
                    contentInputSection
                    
                    // Icon Selection
                    iconSelectionSection
                    
                    // Location
                    locationSection
                    
                    // Create Button
                    createDropButton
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
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Create") {
                        createDrop()
                    }
                    .font(.system(.body, design: .rounded, weight: .semibold))
                    .foregroundColor(canCreateDrop ? .black : .gray)
                    .disabled(!canCreateDrop)
                }
            }
            .onAppear {
                locationManager.requestLocation()
            }
            .alert("Error", isPresented: $showingAlert) {
                Button("OK") { }
            } message: {
                Text(alertMessage)
            }
            .sheet(isPresented: $showingIconPicker) {
                ModernIconPickerSheet(selectedIcon: $selectedIcon)
            }
        }
    }
    
    // MARK: - View Components
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ドロップしよう")
                .font(.system(.largeTitle, design: .rounded, weight: .bold))
                .foregroundColor(.primary)
            
            Text("周りで起こっていることを共有しよう")
                .font(.system(.body, design: .rounded))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var contentInputSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("メッセージ")
                .font(.system(.title3, design: .rounded, weight: .semibold))
                .foregroundColor(.primary)
            
            VStack(alignment: .leading, spacing: 12) {
                TextField("何を考えてる？？", text: $content, axis: .vertical)
                    .font(.system(.body, design: .default))
                    .lineLimit(4...8)
                    .focused($isTextFieldFocused)
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.gray.opacity(0.05))
                            .stroke(isTextFieldFocused ? Color.black : Color.clear, lineWidth: 1)
                    )
                
                HStack {
                    Spacer()
                    Text("\(content.count)/280")
                        .font(.system(.caption, design: .rounded))
                        .foregroundColor(content.count > 280 ? .red : .secondary)
                }
            }
        }
    }
    
    private var iconSelectionSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Choose Icon")
                    .font(.system(.title3, design: .rounded, weight: .semibold))
                    .foregroundColor(.primary)
                
                Spacer()
                
                Button("More") {
                    showingIconPicker = true
                }
                .font(.system(.body, design: .rounded, weight: .medium))
                .foregroundColor(.black)
            }
            
            // Selected Icon Display
            HStack(spacing: 16) {
                Text(selectedIcon)
                    .font(.system(size: 48))
                    .frame(width: 80, height: 80)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.gray.opacity(0.1))
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("選択した絵文字")
                        .font(.system(.caption, design: .rounded, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Text("タップして絵文字を変更する")
                        .font(.system(.body, design: .rounded))
                        .foregroundColor(.primary)
                }
                
                Spacer()
            }
            .contentShape(Rectangle())
            .onTapGesture {
                showingIconPicker = true
            }
            
            // Quick Selection
            Text("Quick Selection")
                .font(.system(.body, design: .rounded, weight: .medium))
                .foregroundColor(.secondary)
            
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 8),
                spacing: 8
            ) {
                ForEach(quickIcons, id: \.self) { icon in
                    Button(action: {
                        withAnimation(.spring(response: 0.3)) {
                            selectedIcon = icon
                        }
                    }) {
                        Text(icon)
                            .font(.title3)
                            .frame(width: 40, height: 40)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(selectedIcon == icon ? Color.black : Color.gray.opacity(0.1))
                            )
                            .scaleEffect(selectedIcon == icon ? 1.1 : 1.0)
                    }
                    .buttonStyle(ModernButtonStyle())
                }
            }
        }
    }
    
    private var locationSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("位置情報")
                .font(.system(.title3, design: .rounded, weight: .semibold))
                .foregroundColor(.primary)
            
            HStack(spacing: 16) {
                Image(systemName: locationManager.annotations.isEmpty ? "location.slash" : "location.fill")
                    .font(.system(.title3, weight: .medium))
                    .foregroundColor(locationManager.annotations.isEmpty ? .red : .green)
                    .frame(width: 24, height: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    if locationManager.annotations.isEmpty {
                        Text("位置情報を取得中...")
                            .font(.system(.body, design: .rounded))
                            .foregroundColor(.primary)
                        
                        Text("位置情報を許可してください🙏")
                            .font(.system(.caption, design: .rounded))
                            .foregroundColor(.secondary)
                    } else {
                        Text("Location found")
                            .font(.system(.body, design: .rounded))
                            .foregroundColor(.primary)
                        
                        let coordinate = locationManager.annotations.first!.coordinate
                        Text("\(coordinate.latitude, specifier: "%.4f"), \(coordinate.longitude, specifier: "%.4f")")
                            .font(.system(.caption, design: .rounded))
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                Button(action: {
                    locationManager.requestLocation()
                }) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(.body, weight: .medium))
                        .foregroundColor(.black)
                        .frame(width: 32, height: 32)
                        .background(Color.gray.opacity(0.1))
                        .clipShape(Circle())
                }
                .buttonStyle(ModernButtonStyle())
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.gray.opacity(0.05))
            )
        }
    }
    
    private var createDropButton: some View {
        Button(action: createDrop) {
            HStack(spacing: 12) {
                Image(systemName: "plus")
                    .font(.system(.body, weight: .semibold))
                
                Text("Create Drop")
                    .font(.system(.body, design: .rounded, weight: .semibold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(canCreateDrop ? Color.black : Color.gray.opacity(0.3))
            )
        }
        .disabled(!canCreateDrop)
        .buttonStyle(ModernButtonStyle())
        .animation(.easeInOut(duration: 0.2), value: canCreateDrop)
    }
    
    // MARK: - Computed Properties
    
    private var canCreateDrop: Bool {
        !content.isEmpty &&
        content.count <= 280 &&
        !locationManager.annotations.isEmpty &&
        !selectedIcon.isEmpty
    }
    
    // MARK: - Methods
    
    private func createDrop() {
        guard let annotation = locationManager.annotations.first else {
            showAlert(message: "Unable to get location. Please try again.")
            return
        }
        
        guard !content.isEmpty else {
            showAlert(message: "Please enter a message.")
            return
        }
        
        guard content.count <= 280 else {
            showAlert(message: "Message is too long. Please keep it under 280 characters.")
            return
        }
        
        let newDrop = Drop(
            icon: selectedIcon,
            content: content,
            latitude: annotation.coordinate.latitude,
            longitude: annotation.coordinate.longitude
        )
        
        // 親ビューに新しいDropを渡す
        onDropCreated?(newDrop)
        
        dismiss()
    }
    
    private func showAlert(message: String) {
        alertMessage = message
        showingAlert = true
    }
}



#Preview {
    DropCreationView() { drop in
        print("新しいDropが作成されました: \(drop.content)")
    }
}
