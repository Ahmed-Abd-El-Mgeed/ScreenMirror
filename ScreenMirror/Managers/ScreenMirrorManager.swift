//
//  ScreenMirrorManager.swift
//  ScreenMirror
//
//  Created by Ahmed Abd El Mgeed Sahm on 01/01/2026.
//

import Foundation
import ReplayKit
import Combine
import CoreMedia

class ScreenMirrorManager: NSObject, ObservableObject {
    @Published var isStreaming = false
    @Published var statusMessage = "Ready to mirror"
    @Published var discoveredDevices: [MirrorDevice] = []
    @Published var connectedDevice: MirrorDevice?
    
    // Settings
    @Published var resolution: Resolution = .hd720
    @Published var frameRate: Int = 30
    @Published var autoDiscover = true
    @Published var streamingPort: Int = 8080
    
    private let screenRecorder = RPScreenRecorder.shared()
    private var webServer: HTTPServer?
    private let deviceDiscovery = DeviceDiscoveryManager() // إضافة مدير الاكتشاف
    private var cancellables = Set<AnyCancellable>()
    
    override init() {
        super.init()
        setupRecorder()
        setupDiscoveryObserver()
    }
    
    private func setupRecorder() {
        screenRecorder.isMicrophoneEnabled = false
    }
    
    // ربط الأجهزة المكتشفة
    private func setupDiscoveryObserver() {
        deviceDiscovery.$discoveredDevices
            .receive(on: DispatchQueue.main)
            .sink { [weak self] devices in
                self?.discoveredDevices = devices
                if !devices.isEmpty {
                    self?.statusMessage = "Found \(devices.count) device(s)"
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Device Discovery (محدث)
    func startDiscovery() {
        statusMessage = "Discovering devices..."
        discoveredDevices.removeAll()
        
        // استخدام الاكتشاف الحقيقي
        deviceDiscovery.startDiscovery()
        
        // إضافة timeout بعد 10 ثواني
        DispatchQueue.main.asyncAfter(deadline: .now() + 10) {
            self.deviceDiscovery.stopDiscovery()
            if self.discoveredDevices.isEmpty {
                self.statusMessage = "No devices found. Try again."
            }
        }
    }
    
    func connectToDevice(_ device: MirrorDevice) {
        connectedDevice = device
        statusMessage = "Connected to \(device.name)"
    }
    
    // MARK: - Screen Mirroring
    func startMirroring() {
        guard connectedDevice != nil else {
            statusMessage = "Please select a device first"
            return
        }
        
        guard screenRecorder.isAvailable else {
            statusMessage = "Screen recording not available"
            return
        }
        
        statusMessage = "Starting mirror..."
        
        screenRecorder.startCapture { [weak self] sampleBuffer, bufferType, error in
            guard let self = self else { return }
            
            if let error = error {
                DispatchQueue.main.async {
                    self.statusMessage = "Error: \(error.localizedDescription)"
                }
                return
            }
            
            if bufferType == .video {
                self.processVideoFrame(sampleBuffer)
            }
        } completionHandler: { [weak self] error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                if let error = error {
                    self.statusMessage = "Failed: \(error.localizedDescription)"
                    self.isStreaming = false
                } else {
                    self.statusMessage = "🎬 Mirroring Active"
                    self.isStreaming = true
                    self.startHTTPServer()
                }
            }
        }
    }
    
    func stopMirroring() {
        screenRecorder.stopCapture { [weak self] error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.isStreaming = false
                self.statusMessage = error == nil ? "✓ Stopped" : "Error stopping"
                self.stopHTTPServer()
            }
        }
    }
    
    private func processVideoFrame(_ sampleBuffer: CMSampleBuffer) {
        // TODO: Implement video encoding
        // 1. Convert CMSampleBuffer to CVPixelBuffer
        // 2. Encode using VideoToolbox (H.264)
        // 3. Stream via HTTP/WebRTC
    }
    
    // MARK: - HTTP Server
    private func startHTTPServer() {
        webServer = HTTPServer(port: streamingPort)
        webServer?.start()
    }
    
    private func stopHTTPServer() {
        webServer?.stop()
        webServer = nil
    }
}
