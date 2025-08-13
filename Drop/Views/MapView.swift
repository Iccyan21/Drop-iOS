//
//  MapView.swift
//  Drop
//
//  Created by 水原樹 on 2025/07/27.
//

import SwiftUI
import MapKit

struct MapView: View {
    // 初期位置
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 35.683792, longitude: 139.7021732), // 東京
        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
    )
    
    // カメラの位置
    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude:  35.683792, longitude: 139.7021732),
            span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
        )
    )
    
    @StateObject private var locationManager = LocationManager()
    
    // Test Drops with modern data
    @State private var drops: [Drop] = [
        Drop(icon: "😤", content: "渋谷人混みすぎ！", latitude: 35.6580, longitude: 139.7016, reactions: ["👍": 3, "😅": 1]),
        Drop(icon: "☕️", content: "新宿にいいカフェがあった！", latitude: 35.6896, longitude: 139.6917, reactions: ["❤️": 5, "☕️": 2]),
        Drop(icon: "🍰", content: "原宿初めてきた", latitude: 35.6702, longitude: 139.7025, reactions: ["🤤": 4, "👍": 2]),
        Drop(icon: "🍜", content: "美味しいラーメン屋が池袋に!", latitude: 35.7295, longitude: 139.7109, reactions: ["🍜": 3, "👍": 1, "🔥": 2])
    ]
    
    @State private var showingDropCreation = false
    @State private var selectedCoordinate: CLLocationCoordinate2D?
    @State private var showingDropList = false
    @State private var selectedMapStyle: MapStyle = .standard
    @State private var showingLocationPermission = false
    
    // Map style options
    private let mapStyles: [(MapStyle, String, String)] = [
        (.standard, "Standard", "map"),
        (.hybrid, "Hybrid", "map.fill"),
        (.imagery, "Satellite", "globe.asia.australia")
    ]
    
    var body: some View {
        ZStack {
            // Main Map
            Map(position: $cameraPosition, interactionModes: .all) {
                // User location
                UserAnnotation()
                
                // Drop annotations
                ForEach(drops) { drop in
                    Annotation(
                        drop.content,
                        coordinate: drop.coordinate
                    ) {
                        DropAnnotationView(drop: drop)
                    }
                }
            }
            .mapStyle(selectedMapStyle)
            .edgesIgnoringSafeArea(.all)
            .onAppear {
                locationManager.requestLocation()
                checkLocationPermission()
            }
            
            // Top Control Panel
            VStack {
                topControlPanel
                Spacer()
            }
            
            // Bottom Control Panel
            VStack {
                Spacer()
                bottomControlPanel
            }
            
            // Floating Create Button
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    createDropButton
                }
            }
        }
        .sheet(isPresented: $showingDropCreation) {
            DropCreationView { newDrop in
                withAnimation(.spring(response: 0.6)) {
                    drops.append(newDrop)
                }
                print("Drop created: \(newDrop.content)")
            }
        }
        .sheet(isPresented: $showingDropList) {
            ModernDropListView(drops: drops)
        }
        //           .alert("Location Access", isPresented: $showingLocationPermission) {
        //               Button("Settings") {
        //                   if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
        //                       UIApplication.shared.open(settingsUrl)
        //                   }
        //               }
        //               Button("Cancel", role: .cancel) { }
        //           } message: {
        //               Text("To show nearby drops and your location, please enable location access in Settings.")
        //           }
    }
    
    // MARK: - View Components
    
    private var topControlPanel: some View {
        HStack(spacing: 12) {
            // Location button
            Button(action: centerOnUserLocation) {
                Image(systemName: locationManager.annotations.isEmpty ? "location.slash" : "location.fill")
                    .font(.system(.body, weight: .medium))
                    .foregroundColor(locationManager.annotations.isEmpty ? .red : .white)
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(.black)
                            .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                    )
            }
            .buttonStyle(ModernButtonStyle())
            
            Spacer()
            
            // Map style selector
            Menu {
                ForEach(mapStyles.indices, id: \.self) { index in
                    let (style, name, icon) = mapStyles[index]
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            selectedMapStyle = style
                        }
                    }) {
                        Label(name, systemImage: icon)
                    }
                }
            } label: {
                Image(systemName: "map")
                    .font(.system(.body, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(.black)
                            .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                    )
            }
            .buttonStyle(ModernButtonStyle())
            
            // Drop list button
            Button(action: {
                showingDropList = true
            }) {
                Image(systemName: "list.bullet")
                    .font(.system(.body, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(.black)
                            .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                    )
            }
            .buttonStyle(ModernButtonStyle())
        }.padding()
    }
    
    private var bottomControlPanel: some View {
        HStack {
            // Drops counter
            HStack(spacing: 8) {
                Image(systemName: "drop.fill")
                    .font(.system(.caption, weight: .medium))
                    .foregroundColor(.white)
                
                Text("\(drops.count) drops nearby")
                    .font(.system(.caption, design: .rounded, weight: .medium))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(.black.opacity(0.8))
            )
            
            Spacer()
            
            // Current location info
            if let annotation = locationManager.annotations.first {
                HStack(spacing: 8) {
                    Image(systemName: "location.fill")
                        .font(.system(.caption, weight: .medium))
                        .foregroundColor(.green)
                    
                    Text("Tokyo, Japan")
                        .font(.system(.caption, design: .rounded, weight: .medium))
                        .foregroundColor(.primary)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(.white.opacity(0.9))
                )
            }
        }.padding()
    }
    
    private var createDropButton: some View {
        VStack(spacing: 12) {
            Button(action: {
                selectedCoordinate = region.center
                showingDropCreation = true
            }) {
                Image(systemName: "plus")
                    .font(.system(.title2, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 60, height: 60)
                    .background(
                        Circle()
                            .fill(.black)
                            .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 6)
                    )
            }
            .buttonStyle(CreateButtonStyle())
        }.padding()
    }
    
    // MARK: - Methods
    
    private func centerOnUserLocation() {
        guard let annotation = locationManager.annotations.first else {
            showingLocationPermission = true
            return
        }
        
        withAnimation(.easeInOut(duration: 1.0)) {
            cameraPosition = .region(
                MKCoordinateRegion(
                    center: annotation.coordinate,
                    span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                )
            )
        }
    }
    
    private func checkLocationPermission() {
        if locationManager.annotations.isEmpty {
            // Small delay to allow location manager to initialize
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                if locationManager.annotations.isEmpty {
                    showingLocationPermission = true
                }
            }
        }
    }
}

   // MARK: - Modern Drop List View
struct ModernDropListView: View {
    let drops: [Drop]
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            List {
                ForEach(drops) { drop in
                    ModernDropRowView(drop: drop)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                }
            }
            .listStyle(PlainListStyle())
            .navigationTitle("All Drops")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .font(.system(.body, design: .rounded, weight: .semibold))
                    .foregroundColor(.black)
                }
            }
        }
    }
}

   // MARK: - Modern Drop Row View
struct ModernDropRowView: View {
    let drop: Drop
    
    var body: some View {
        HStack(spacing: 16) {
            Text(drop.icon)
                .font(.title2)
                .frame(width: 40, height: 40)
                .background(
                    Circle()
                        .fill(Color.gray.opacity(0.1))
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(drop.content)
                    .font(.system(.body, design: .default))
                    .foregroundColor(.primary)
                    .lineLimit(2)
                
                HStack(spacing: 8) {
                    Image(systemName: "location.fill")
                        .font(.system(.caption2, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Text("Tokyo, Japan")
                        .font(.system(.caption, design: .rounded))
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    if !drop.reactions.isEmpty {
                        HStack(spacing: 2) {
                            ForEach(Array(drop.reactions.keys.prefix(3)), id: \.self) { emoji in
                                Text(emoji)
                                    .font(.caption2)
                            }
                            if drop.reactions.count > 3 {
                                Text("+\(drop.reactions.count - 3)")
                                    .font(.system(.caption2, design: .rounded))
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
            
            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
    }
}

// MARK: - Button Styles
struct CreateButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.9 : 1.0)
            .animation(.spring(response: 0.3), value: configuration.isPressed)
    }
}

// MARK: - Blur Effect
struct BlurEffect: UIViewRepresentable {
    let style: UIBlurEffect.Style
    
    func makeUIView(context: Context) -> UIVisualEffectView {
        UIVisualEffectView(effect: UIBlurEffect(style: style))
    }
    
    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {}
}

// MARK: - View Extension for Backdrop
extension View {
    func backdrop<T: View>(_ content: T) -> some View {
        background(content)
    }
}

#Preview {
    MapView()
}
