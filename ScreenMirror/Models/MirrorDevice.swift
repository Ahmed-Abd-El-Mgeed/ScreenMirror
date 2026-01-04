//
//  MirrorDevice.swift
//  ScreenMirror
//
//  Created by Ahmed Abd El Mgeed Sahm on 01/01/2026.
//

import Foundation

struct MirrorDevice: Identifiable {
    let id = UUID()
    let name: String
    let address: String
    let type: DeviceType
    
    var icon: String {
        switch type {
        case .smartTV:
            return "tv.fill"
        case .chromecast:
            return "tv.and.mediabox"
        case .computer:
            return "desktopcomputer"
        case .other:
            return "network"
        }
    }
}
