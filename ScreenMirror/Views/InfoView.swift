//
//  InfoView.swift
//  ScreenMirror
//
//  Created by Ahmed Abd El Mgeed Sahm on 01/01/2026.
//

import SwiftUI

struct InfoView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(spacing: 8) {
                        Image(systemName: "tv.and.hifispeaker.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.blue)
                        
                        Text("Screen Mirror")
                            .font(.title.bold())
                        
                        Text("Mirror your iPhone to any TV")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical)
                    
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 15) {
                        Text("How It Works")
                            .font(.headline)
                        
                        Text("This app captures your iPhone screen and streams it to any device on your local network. Your TV can display the stream by opening the provided URL in its web browser.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Requirements")
                            .font(.headline)
                        
                        RequirementRow(icon: "wifi", text: "Same WiFi network", color: .blue)
                        RequirementRow(icon: "tv", text: "Smart TV with browser", color: .purple)
                        RequirementRow(icon: "iphone", text: "iOS 15.0 or later", color: .green)
                    }
                    
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Supported Devices")
                            .font(.headline)
                        
                        Text("• Smart TVs (Samsung, LG, Sony, etc.)\n• Chromecast\n• Apple TV\n• Fire TV\n• Any device with a web browser")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Limitations")
                            .font(.headline)
                        
                        Text("⚠️ Protected content (Netflix, Apple TV+, etc.) will show a black screen due to DRM restrictions.")
                            .font(.caption)
                            .foregroundColor(.orange)
                            .padding()
                            .background(Color.orange.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
                .padding()
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

#Preview {
    InfoView()
}
