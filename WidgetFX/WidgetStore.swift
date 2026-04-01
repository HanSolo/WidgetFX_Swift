//
//  WidgetStore.swift
//  WidgetFX
//
//  Created by Gerrit Grunwald on 30.03.26.
//

import SwiftUI
import Combine

// MARK: - WidgetStore
// Single source of truth. Owns the WidgetFileWatcher and publishes
// WidgetData changes to every SwiftUI view that observes it.

@MainActor
final class WidgetStore: ObservableObject {

    @Published var current: WidgetData = .placeholder

    private let watcher = WidgetFileWatcher()

    init() {
        watcher.onChange = { [weak self] data in
            //WidgetFileWatcher already dispatches to main queue
            self?.current = data
        }
        watcher.start()
    }

    deinit {
        watcher.stop()
    }
}
