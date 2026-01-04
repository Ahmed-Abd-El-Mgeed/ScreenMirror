//
//  DeviceDiscoveryManager.swift
//  ScreenMirror
//
//  Created by Ahmed Abd El Mgeed Sahm on 01/01/2026.
//

import Foundation
import Network
import Combine

class DeviceDiscoveryManager: NSObject, ObservableObject {
    @Published var discoveredDevices: [MirrorDevice] = []
    
    private var browser: NWBrowser?
    private var isScanning = false
    
    // MARK: - Start Discovery
    func startDiscovery() {
        guard !isScanning else { return }
        
        isScanning = true
        discoveredDevices.removeAll()
        
        // البحث عن أجهزة HTTP على الشبكة
        let parameters = NWParameters()
        parameters.includePeerToPeer = true
        
        // البحث عن خدمات مختلفة
        startBonjourBrowser() // Smart TVs
        startNetworkScan()    // أي جهاز على الشبكة
    }
    
    // MARK: - Stop Discovery
    func stopDiscovery() {
        browser?.cancel()
        browser = nil
        isScanning = false
    }
    
    // MARK: - Bonjour Browser (للأجهزة الذكية)
    private func startBonjourBrowser() {
        // البحث عن خدمات Chromecast
        let browserDescriptor = NWBrowser.Descriptor.bonjour(type: "_googlecast._tcp", domain: nil)
        let parameters = NWParameters()
        parameters.includePeerToPeer = true
        
        browser = NWBrowser(for: browserDescriptor, using: parameters)
        
        browser?.stateUpdateHandler = { newState in
            switch newState {
            case .ready:
                print("✓ Browser ready")
            case .failed(let error):
                print("✗ Browser failed: \(error)")
            default:
                break
            }
        }
        
        browser?.browseResultsChangedHandler = { [weak self] results, changes in
            guard let self = self else { return }
            
            for result in results {
                switch result.endpoint {
                case .service(let name, let type, let domain, let interface):
                    self.resolveService(name: name, type: type, domain: domain)
                default:
                    break
                }
            }
        }
        
        browser?.start(queue: .main)
    }
    
    private func resolveService(name: String, type: String, domain: String) {
        let endpoint = NWEndpoint.service(name: name, type: type, domain: domain, interface: nil)
        let connection = NWConnection(to: endpoint, using: .tcp)
        
        connection.stateUpdateHandler = { [weak self] state in
            switch state {
            case .ready:
                if let innerEndpoint = connection.currentPath?.remoteEndpoint {
                    self?.addDevice(from: innerEndpoint, name: name, type: .chromecast)
                }
                connection.cancel()
            case .failed(let error):
                print("Connection failed: \(error)")
                connection.cancel()
            default:
                break
            }
        }
        
        connection.start(queue: .main)
    }
    
    // MARK: - Network Scan (للأجهزة العادية)
    private func startNetworkScan() {
        // الحصول على عنوان الشبكة المحلية
        let localIP = NetworkUtilities.getLocalIPAddress()
        guard localIP != "localhost" else {
            return
        }
        
        // استخراج subnet (مثلاً: 192.168.1)
        let components = localIP.components(separatedBy: ".")
        guard components.count == 4 else { return }
        
        let subnet = "\(components[0]).\(components[1]).\(components[2])"
        
        // فحص نطاق من العناوين (1-254)
        // ملحوظة: هذا بطيء، يفضل استخدام Bonjour فقط في الإنتاج
        DispatchQueue.global(qos: .utility).async {
            for i in 1...254 {
                let ip = "\(subnet).\(i)"
                self.checkHost(ip: ip)
            }
        }
    }
    
    private func checkHost(ip: String) {
        // محاولة الاتصال بمنفذ HTTP الشائعة
        let ports: [UInt16] = [8008, 8009, 80, 8080, 5000] // Chromecast, HTTP, etc.
        
        for port in ports {
            let host = NWEndpoint.Host(ip)
            let portEndpoint = NWEndpoint.Port(integerLiteral: port)
            let connection = NWConnection(host: host, port: portEndpoint, using: .tcp)
            
            connection.stateUpdateHandler = { [weak self] state in
                switch state {
                case .ready:
                    DispatchQueue.main.async {
                        // جهاز متاح على هذا المنفذ
                        let deviceType = self?.detectDeviceType(port: port) ?? .other
                        let device = MirrorDevice(
                            name: self?.generateDeviceName(ip: ip, port: port) ?? "Device",
                            address: "\(ip):\(port)",
                            type: deviceType
                        )
                        
                        // تجنب التكرار
                        if !self!.discoveredDevices.contains(where: { $0.address == device.address }) {
                            self?.discoveredDevices.append(device)
                        }
                    }
                    connection.cancel()
                case .failed:
                    connection.cancel()
                default:
                    break
                }
            }
            
            // تحديد timeout قصير
            connection.start(queue: .global(qos: .utility))
            
            // إلغاء بعد ثانية واحدة إذا لم يتصل
            DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + 1) {
                if connection.state != .ready {
                    connection.cancel()
                }
            }
        }
    }
    
    // MARK: - Helper Methods
    private func addDevice(from endpoint: NWEndpoint, name: String, type: DeviceType) {
        var address = ""
        
        switch endpoint {
        case .hostPort(let host, let port):
            address = "\(host):\(port)"
        default:
            return
        }
        
        let device = MirrorDevice(
            name: name,
            address: address,
            type: type
        )
        
        DispatchQueue.main.async {
            if !self.discoveredDevices.contains(where: { $0.address == device.address }) {
                self.discoveredDevices.append(device)
            }
        }
    }
    
    private func detectDeviceType(port: UInt16) -> DeviceType {
        switch port {
        case 8008, 8009:
            return .chromecast
        case 80, 8080:
            return .smartTV
        default:
            return .other
        }
    }
    
    private func generateDeviceName(ip: String, port: UInt16) -> String {
        // محاولة الحصول على اسم الجهاز عبر reverse DNS
        var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
        var addr = sockaddr_in()
        addr.sin_family = sa_family_t(AF_INET)
        inet_pton(AF_INET, ip, &addr.sin_addr)
        
        let result = withUnsafePointer(to: &addr) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) { sockaddrPtr in
                getnameinfo(
                    sockaddrPtr,
                    socklen_t(MemoryLayout<sockaddr_in>.size),
                    &hostname,
                    socklen_t(hostname.count),
                    nil,
                    0,
                    NI_NAMEREQD
                )
            }
        }
        
        if result == 0 {
            let name = String(cString: hostname)
            return name.components(separatedBy: ".").first ?? "Device \(ip)"
        }
        
        // إذا فشل، استخدم اسم افتراضي
        switch port {
        case 8008, 8009:
            return "Chromecast (\(ip))"
        case 80, 8080:
            return "Smart TV (\(ip))"
        default:
            return "Device (\(ip))"
        }
    }
}

// MARK: - Additional Service Types
extension DeviceDiscoveryManager {
    
    // يمكن إضافة المزيد من أنواع الخدمات
    func searchForAppleTV() {
        let descriptor = NWBrowser.Descriptor.bonjour(type: "_airplay._tcp", domain: nil)
        // ... نفس الطريقة
    }
    
    func searchForSmartTVs() {
        // Samsung TV
        let samsungDescriptor = NWBrowser.Descriptor.bonjour(type: "_samsung-tv._tcp", domain: nil)
        
        // LG TV
        let lgDescriptor = NWBrowser.Descriptor.bonjour(type: "_lgtv._tcp", domain: nil)
        
        // ... يمكن إضافة المزيد
    }
}
