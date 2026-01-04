//
//  ContentView.swift
//  ScreenMirror
//
//  Created by Ahmed Abd El Mgeed Sahm on 01/01/2026.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var mirrorManager = ScreenMirrorManager()
    @State private var showSettings = false
    @State private var showInfo = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(
                    gradient: Gradient(colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 25) {
                        headerSection
                        statusSection
                        
                        if !mirrorManager.discoveredDevices.isEmpty {
                            deviceListSection
                        }
                        
                        controlButtonsSection
                        
                        if !mirrorManager.isStreaming {
                            instructionsSection
                        }
                        
                        Spacer(minLength: 20)
                    }
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { showInfo = true }) {
                        Image(systemName: "info.circle")
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showSettings = true }) {
                        Image(systemName: "gear")
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView(manager: mirrorManager)
            }
            .sheet(isPresented: $showInfo) {
                InfoView()
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 8) {
            Image(systemName: "tv.and.hifispeaker.fill")
                .font(.system(size: 50))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Text("Screen Mirror")
                .font(.title.bold())
        }
        .padding(.top, 20)
    }
    
    // MARK: - Status Section
    private var statusSection: some View {
        VStack(spacing: 15) {
            ZStack {
                Circle()
                    .fill(mirrorManager.isStreaming ? Color.green.opacity(0.2) : Color.gray.opacity(0.2))
                    .frame(width: 100, height: 100)
                
                Image(systemName: mirrorManager.isStreaming ? "tv.fill" : "tv")
                    .font(.system(size: 50))
                    .foregroundColor(mirrorManager.isStreaming ? .green : .gray)
            }
            
            Text(mirrorManager.statusMessage)
                .font(.headline)
                .multilineTextAlignment(.center)
            
            if mirrorManager.isStreaming, let device = mirrorManager.connectedDevice {
                HStack {
                    Image(systemName: "link.circle.fill")
                        .foregroundColor(.green)
                    Text(device.name)
                        .font(.subheadline)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.green.opacity(0.1))
                .cornerRadius(20)
            }
            
            if mirrorManager.isStreaming {
                Text("Open on TV: http://\(NetworkUtilities.getLocalIPAddress()):\(mirrorManager.streamingPort)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.horizontal)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
    
    // MARK: - Device List Section
    private var deviceListSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "antenna.radiowaves.left.and.right")
                    .foregroundColor(.blue)
                Text("Available Devices")
                    .font(.headline)
            }
            .padding(.horizontal, 4)
            
            VStack(spacing: 10) {
                ForEach(mirrorManager.discoveredDevices) { device in
                    DeviceRow(
                        device: device,
                        isConnected: mirrorManager.connectedDevice?.id == device.id
                    ) {
                        mirrorManager.connectToDevice(device)
                    }
                }
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
    
    // MARK: - Control Buttons Section
    private var controlButtonsSection: some View {
        VStack(spacing: 12) {
            if !mirrorManager.isStreaming {
                Button(action: {
                    mirrorManager.startDiscovery()
                }) {
                    HStack {
                        Image(systemName: "magnifyingglass")
                        Text("Discover Devices")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [.blue, .blue.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .foregroundColor(.white)
                    .cornerRadius(15)
                }
                
                Button(action: {
                    mirrorManager.startMirroring()
                }) {
                    HStack {
                        Image(systemName: "play.circle.fill")
                        Text("Start Mirroring")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: mirrorManager.connectedDevice != nil ? [.green, .green.opacity(0.8)] : [.gray, .gray.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .foregroundColor(.white)
                    .cornerRadius(15)
                }
                .disabled(mirrorManager.connectedDevice == nil)
                .opacity(mirrorManager.connectedDevice == nil ? 0.6 : 1.0)
            } else {
                Button(action: {
                    mirrorManager.stopMirroring()
                }) {
                    HStack {
                        Image(systemName: "stop.circle.fill")
                        Text("Stop Mirroring")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [.red, .red.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .foregroundColor(.white)
                    .cornerRadius(15)
                }
            }
        }
    }
    
    // MARK: - Instructions Section
    private var instructionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Quick Start", systemImage: "lightbulb.fill")
                .font(.headline)
                .foregroundColor(.orange)
            
            VStack(alignment: .leading, spacing: 8) {
                InstructionRow(number: "1", text: "Tap 'Discover Devices' to find TVs")
                InstructionRow(number: "2", text: "Select your TV from the list")
                InstructionRow(number: "3", text: "Tap 'Start Mirroring' to begin")
                InstructionRow(number: "4", text: "Open the URL on your TV's browser")
            }
        }
        .padding(16)
        .background(Color.orange.opacity(0.1))
        .cornerRadius(15)
    }
}

#Preview {
    ContentView()
}
