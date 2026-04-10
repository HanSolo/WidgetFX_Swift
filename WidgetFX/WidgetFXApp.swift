//
//  WidgetFXApp.swift
//  WidgetFX
//
//  Created by Gerrit Grunwald on 30.03.26.
//

import SwiftUI
import Network
import Combine

// MARK: - App Entry Point

@main
struct WidgetFXApp: App {
    @State               var model : WidgetFXModel = WidgetFXModel.shared
    @StateObject private var store : WidgetStore   = WidgetStore()
    var trayIcon : Image = Image(.trayicon)
    
    
    var body: some Scene {
    
        MenuBarExtra {
            MenuBarContent(store: store)
                .environment(self.model)
        } label: {
            let image: NSImage = {
                    let ratio = $0.size.height / $0.size.width
                    $0.size.height = 18
                    $0.size.width  = 18 / ratio
                    return $0
                }(NSImage(named: "trayicon")!)

                Image(nsImage: image)
                .background(.white)
        }        
    }
}

// MARK: - App Extension: lifecycle hooks

extension WidgetFXApp {

    /// Called once after the run loop is ready.
    /// Wires the store to the panel and starts the file watcher.
    static func bootstrap(store: WidgetStore) {
                 
        let tcpReceiver : TcpReceiver = TcpReceiver(host: "0.0.0.0", port: Constants.TCP_PORT)
        tcpReceiver.onWidgetDataReceived = { widgetData in
            WidgetFileWatcher.write(widgetData)
            // Play Sound if enabled
            if let alert = widgetData.alert {
                if alert {
                    NSSound.blow?.play()
                }
            }
            store.current = widgetData
            WidgetPanelManager.shared.show(store: store)
        }
        tcpReceiver.onError = { message in
            print("Error received: \(message)")
        }
        tcpReceiver.start()
        
        
        let udpListener : UdpReceiver = UdpReceiver(on: Constants.UDP_PORT)
        udpListener.onWidgetDataReceived = { widgetData in
            WidgetFileWatcher.write(widgetData)
            // Play Sound if enabled
            if let alert = widgetData.alert {
                if alert {
                    NSSound.blow?.play()
                }
            }
            store.current = widgetData
            WidgetPanelManager.shared.show(store: store)
        }
        
        WidgetPanelManager.shared.show(store: store)
    }
}
