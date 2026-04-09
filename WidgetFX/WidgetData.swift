//
//  WidgetData.swift
//  WidgetFX
//
//  Created by Gerrit Grunwald on 30.03.26.
//

import Foundation

// MARK: - Widget Data Model
// JSON file location: ~/widget_data.json

nonisolated struct WidgetData: Codable, Equatable {
    var title     : String
    var message   : String
    var value     : Double?
    var unit      : String?
    var color     : WidgetColor?
    var style     : WidgetStyle?
    var timestamp : Date?
    var progress  : Double?       // 0.0 - 1.0
    var icon      : String?       // SF Symbol name
    var badge     : String?       // small badge text (optional)
    var alert     : Bool?

    enum CodingKeys: String, CodingKey {
        case title, message, value, unit, color, style, timestamp, progress, icon, badge, alert
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        title    = try container.decodeIfPresent(String.self,      forKey: .title)   ?? "WidgetFX"
        message  = try container.decodeIfPresent(String.self,      forKey: .message) ?? ""
        value    = try container.decodeIfPresent(Double.self,      forKey: .value)
        unit     = try container.decodeIfPresent(String.self,      forKey: .unit)
        color    = try container.decodeIfPresent(WidgetColor.self, forKey: .color)
        style    = try container.decodeIfPresent(WidgetStyle.self, forKey: .style)
        progress = try container.decodeIfPresent(Double.self,      forKey: .progress)
        icon     = try container.decodeIfPresent(String.self,      forKey: .icon)
        badge    = try container.decodeIfPresent(String.self,      forKey: .badge)
        alert    = try container.decodeIfPresent(Bool.self,        forKey: .alert)

        if let ts = try container.decodeIfPresent(Double.self, forKey: .timestamp) {
            timestamp = Date(timeIntervalSince1970: ts)
        } else {
            timestamp = Date.now
        }
    }
    
    static func ==(lhs: WidgetData, rhs: WidgetData) -> Bool {
        return lhs.title     == rhs.title &&
               lhs.message   == rhs.message &&
               lhs.timestamp == rhs.timestamp
    }
}

struct WidgetColor: Codable {
    var red   : Double  // 0.0 - 1.0
    var green : Double  // 0.0 - 1.0
    var blue  : Double  // 0.0 - 1.0
    var alpha : Double  // 0.0 - 1.0 (default 1.0)

    init(red: Double, green: Double, blue: Double, alpha: Double = 1.0) {
        self.red   = max(0, min(1, red))
        self.green = max(0, min(1, green))
        self.blue  = max(0, min(1, blue))
        self.alpha = max(0, min(1, alpha))
    }
}

enum WidgetStyle: String, Codable {
    case info       = "info"
    case success    = "success"
    case warning    = "warning"
    case error      = "error"
    case progress   = "progress"
    case metric     = "metric"
}

// MARK: - Default data
extension WidgetData {
    static var placeholder: WidgetData {
        WidgetData(
            title     : "WidgetFX",
            message   : "Waiting for data…",
            value     : nil,
            unit      : nil,
            color     : nil,
            style     : .info,
            timestamp : Date(),
            progress  : nil,
            icon      : "antenna.radiowaves.left.and.right",
            badge     : nil,
            alert     : nil
        )
    }

    init(title: String, message: String, value: Double? = nil, unit: String? = nil,
         color: WidgetColor? = nil, style: WidgetStyle? = .info, timestamp: Date? = Date(),
         progress: Double? = nil, icon: String? = nil, badge: String? = nil, alert: Bool? = nil) {
        self.title     = title
        self.message   = message
        self.value     = value
        self.unit      = unit
        self.color     = color
        self.style     = style
        self.timestamp = timestamp
        self.progress  = progress
        self.icon      = icon
        self.badge     = badge
        self.alert     = alert
    }
    
    public func print() -> Void {
        debugPrint()
        debugPrint("title     : \(self.title)")
        debugPrint("message   : \(self.message)")
        debugPrint("value     : \(self.value ?? -1)")
        debugPrint("unit      : \(self.unit ?? "")")
        debugPrint("color     : \(self.color ?? WidgetColor(red: 0, green: 0, blue: 0))")
        debugPrint("style     : \(self.style ?? WidgetStyle.info)")
        debugPrint("timestamp : \(self.timestamp ?? Date())")
        debugPrint("progress  : \(self.progress ?? -1)")
        debugPrint("icon      : \(self.icon ?? "")")
        debugPrint("badge     : \(self.badge ?? "")")
        debugPrint("alert     : \(self.alert ?? false)")
        debugPrint()
    }
}

