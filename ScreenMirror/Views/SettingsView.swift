//
//  SettingsView.swift
//  ScreenMirror
//
//  Created by Ahmed Abd El Mgeed Sahm on 01/01/2026.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var manager: ScreenMirrorManager
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Streaming Quality")) {
                    Picker("Resolution", selection: $manager.resolution) {
                        Text("720p HD").tag(Resolution.hd720)
                        Text("1080p Full HD").tag(Resolution.hd1080)
                    }
                    .pickerStyle(.segmented)
                    
                    Picker("Frame Rate", selection: $manager.frameRate) {
                        Text("30 FPS").tag(30)
                        Text("60 FPS").tag(60)
                    }
                    .pickerStyle(.segmented)
                }
                
                Section(header: Text("Network Settings")) {
                    Toggle("Auto-discover devices", isOn: $manager.autoDiscover)
                    
                    HStack {
                        Text("Streaming Port")
                        Spacer()
                        TextField("Port", value: $manager.streamingPort, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                }
                
                Section(header: Text("About")) {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Build")
                        Spacer()
                        Text("2024.01")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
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

