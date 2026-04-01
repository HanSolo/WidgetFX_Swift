//
//  WidgetFileWatcher.swift
//  WidgetFX
//
//  Created by Gerrit Grunwald on 30.03.26.
//

import Foundation

// MARK: - JSON File Watcher
// Monitors ~/widget_data.json using DispatchSourceFileSystemObject (kqueue)

final class WidgetFileWatcher {

    // Full path: ~/widget_data.json
    static var jsonFilePath: String {
        return "\(Constants.HOME_FOLDER)\(Constants.JSON_FILENAME)"
    }

    private var source         : DispatchSourceFileSystemObject?
    private var fileDescriptor : Int32 = -1
    private var pollingTimer   : Timer?
    private var currentData    : WidgetData?
    private var dataUpdated    : Bool = false
    

    var onChange: ((WidgetData) -> Void)?

    // MARK: Start / Stop
    func start() {
        ensureFileExists()
        startKqueueWatch()
        // Fallback polling every 2 s (covers network drives / Docker mounts)
        pollingTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            self?.readAndNotify()
        }
        readAndNotify() // initial read
    }

    func stop() {
        source?.cancel()
        source = nil
        if fileDescriptor != -1 {
            close(fileDescriptor)
            fileDescriptor = -1
        }
        pollingTimer?.invalidate()
        pollingTimer = nil
    }

    // MARK: - Private helpers
    private func ensureFileExists() {
        let path = Self.jsonFilePath
        guard !FileManager.default.fileExists(atPath: path) else { return }
        // Write a starter file so Java can see the format
        let sample = """
        {
          "title": "WidgetFX",
          "message": "Ready – waiting for update.",
          "icon": "antenna.radiowaves.left.and.right",
          "style": "info",
          "timestamp": \(Date().timeIntervalSince1970)
        }
        """
        try? sample.write(toFile: path, atomically: true, encoding: .utf8)
        NSLog("[WidgetFX] Created: %@", path)
    }

    private func startKqueueWatch() {
        let path = Self.jsonFilePath
        fileDescriptor = open(path, O_EVTONLY)
        guard fileDescriptor != -1 else {
            NSLog("[WidgetFX] Can't open file (kqueue): %@", path)
            return
        }

        source = DispatchSource.makeFileSystemObjectSource(fileDescriptor: fileDescriptor,eventMask: [.write, .extend, .attrib, .rename],queue: DispatchQueue.global(qos: .utility))

        source?.setEventHandler { [weak self] in
            // Small delay so the writer can finish flushing
            DispatchQueue.global().asyncAfter(deadline: .now() + 0.1) {
                self?.readAndNotify()
            }
        }

        source?.setCancelHandler { [weak self] in
            guard let self = self, self.fileDescriptor != -1 else { return }
            close(self.fileDescriptor)
            self.fileDescriptor = -1
        }

        source?.resume()
        NSLog("[WidgetFX] kqueue-Watch started at: %@", path)
    }

    // MARK: - Read & Decode

    func readAndNotify() {
        guard let data = readCurrentData() else { return }
        DispatchQueue.main.async { [weak self] in
            self?.onChange?(data)
            if self!.dataUpdated && !WidgetPanelManager.shared.isVisible() { WidgetPanelManager.shared.toggle() }
        }
    }

    func readCurrentData() -> WidgetData? {
        let path = Self.jsonFilePath
        guard let raw = FileManager.default.contents(atPath: path),
              !raw.isEmpty else { return nil }

        do {
            let decoder = JSONDecoder()
            let newData = try decoder.decode(WidgetData.self, from: raw)
            self.dataUpdated = !(newData == self.currentData)
            self.currentData = newData
            return self.currentData
        } catch {
            NSLog("[WidgetFX] JSON-Error: %@", error.localizedDescription)
            return nil
        }
    }
    
    @discardableResult
    public static func write(_ data: WidgetData) -> Bool {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .secondsSince1970
        encoder.outputFormatting     = [.prettyPrinted, .sortedKeys]
        do {
            let raw = try encoder.encode(data)
            try raw.write(to: URL(fileURLWithPath: jsonFilePath), options: .atomic)
            return true
        } catch {
            NSLog("[WidgetFX] Writing failed: %@", error.localizedDescription)
            return false
        }
    }
}
