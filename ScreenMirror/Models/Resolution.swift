//
//  Resolution.swift
//  ScreenMirror
//
//  Created by Ahmed Abd El Mgeed Sahm on 01/01/2026.
//

import Foundation
import CoreGraphics

enum Resolution {
    case hd720
    case hd1080
    
    var dimensions: CGSize {
        switch self {
        case .hd720:
            return CGSize(width: 1280, height: 720)
        case .hd1080:
            return CGSize(width: 1920, height: 1080)
        }
    }
}
