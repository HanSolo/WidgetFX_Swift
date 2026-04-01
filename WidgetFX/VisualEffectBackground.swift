//
//  VisualEffectBackground.swift
//  WidgetFX
//
//  Created by Gerrit Grunwald on 31.03.26.
//

import Foundation
import SwiftUI


struct VisualEffectBackground: NSViewRepresentable {
    
    func makeNSView(context: Context) -> NSVisualEffectView {
        let v = NSVisualEffectView()
        v.material     = .hudWindow
        v.blendingMode = .behindWindow
        v.state        = .active
        return v
    }
    
    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {}
}
