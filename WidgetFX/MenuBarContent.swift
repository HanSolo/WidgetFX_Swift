//
//  MenuBarContent.swift
//  WidgetFX
//
//  Created by Gerrit Grunwald on 30.03.26.
//

import SwiftUI

// MARK: - MenuBarContent
// Shown inside the MenuBarExtra popover.

struct MenuBarContent: View {
    @Environment(WidgetFXModel.self)  var model
    @ObservedObject                   var store: WidgetStore
    

    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Group {
                Button("Show Widget") {
                    WidgetPanelManager.shared.show(store: store)
                }
                Button("Hide Widget") {
                    WidgetPanelManager.shared.hide()
                }
                Toggle("Hide on click", isOn: self.model.hideOnClickBinding)
                    .toggleStyle(.checkbox)
            }
            
            Divider()
            
            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
        .frame(minWidth: 220)
        // Bootstrap the panel on first appearance of the menu bar icon
        .onAppear {
            WidgetFXApp.bootstrap(store: store)
        }
    }
}

