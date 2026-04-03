//
//  WidgetPanelManager.swift
//  WidgetFX
//
//  Created by Gerrit Grunwald on 30.03.26.
//

import AppKit
import SwiftUI

// MARK: - WidgetPanelManager
// Hosts the SwiftUI WidgetView inside a non-activating, always-on-top NSPanel.
// SwiftUI's built-in Window/WindowGroup cannot be configured as a floating,
// non-activating panel, so we bridge via NSHostingController here.

final class WidgetPanelManager {

    static let shared = WidgetPanelManager()
    
    var jsonFilePath: String { WidgetFileWatcher.jsonFilePath }
    private var panel         : NSPanel?
    private var panelDelegate : DragDelegate?
    private var originX       : CGFloat = CGFloat(UserDefaults.standard.double(forKey: Constants.ORIGIN_X_UD))
    private var originY       : CGFloat = CGFloat(UserDefaults.standard.double(forKey: Constants.ORIGIN_Y_UD))
    
    
    private init() {
        self.panelDelegate = DragDelegate()
    }
    
    
    func show(store: WidgetStore) {
        guard panel == nil else { panel?.orderFront(nil); return }

        let rootView = WidgetView()
            .environmentObject(store)
        
        let hosting = NSHostingController(rootView: rootView)
        hosting.view.frame = NSRect(x: 0, y: 0, width: Constants.WIDTH, height: Constants.HEIGHT)
        
        let p = NSPanel(contentRect: hosting.view.frame, styleMask: [.nonactivatingPanel, .fullSizeContentView, .borderless], backing: .buffered, defer: false)
        p.isFloatingPanel             = true
        p.level                       = .floating
        p.isOpaque                    = false
        p.backgroundColor             = .clear
        p.hasShadow                   = true
        p.isMovableByWindowBackground = true
        p.collectionBehavior          = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        p.contentViewController       = hosting
        //p.hidesOnDeactivate           = true // hides panel when click happens anywhere outside of it

        // Position
        let x : CGFloat = originX
        let y : CGFloat = originY
        p.setFrameOrigin(NSPoint(x: x, y: y))

        p.makeKeyAndOrderFront(nil)
        panel           = p
        panel?.delegate = panelDelegate
    }

    func hide() {
        panel?.orderOut(nil)
    }
    
    func toggle() {
        guard let p = panel else { return }
        p.isVisible ? p.orderOut(nil) : p.makeKeyAndOrderFront(nil)
    }
    
    func isVisible() -> Bool {
        guard let p = panel else { return false }
        return p.isVisible
    }
    
    
    // Store window origin to user defaults
    class DragDelegate: NSObject, NSWindowDelegate {
        func windowDidMove(_ notification: Notification) {
            let origin : CGPoint = (notification.object as! NSPanel).frame.origin
            UserDefaults.standard.set(origin.x, forKey: Constants.ORIGIN_X_UD)
            UserDefaults.standard.set(origin.y, forKey: Constants.ORIGIN_Y_UD)
        }
    }
}

