//
//  WidgetView.swift
//  WidgetFX
//
//  Created by Gerrit Grunwald on 30.03.26.
//

import AppKit
import SwiftUI

// MARK: - WidgetView
// Receives data via @EnvironmentObject WidgetStore.

struct WidgetView: View {
    @EnvironmentObject var store : WidgetStore
    
    private var accentColor: Color {
        if let c = store.current.color { return Color(red: c.red, green: c.green, blue: c.blue, opacity: c.alpha) }
        
        switch store.current.style ?? .info {
            case .info:     return .blue
            case .success:  return .green
            case .warning:  return .orange
            case .error:    return .red
            case .progress: return .purple
            case .metric:   return .teal
        }
    }

    
    var body: some View {
        ZStack {
            VisualEffectBackground()
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                HStack(spacing: 0) {
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(accentColor)
                        .frame(width: 4)
                        .padding(.vertical, 14)
                        .padding(.leading, 10)
                    
                    VStack(alignment: .leading, spacing: 0) {
                        
                        // ******************** Title *************************
                        HStack(alignment: .center, spacing: 8) {
                            if let iconName = store.current.icon {
                                Image(systemName: iconName)
                                    .symbolRenderingMode(.hierarchical)
                                    .foregroundStyle(accentColor)
                                    .font(.system(size: 20, weight: .regular))
                                    .frame(width: 28, height: 28)
                            }
                            
                            Text(store.current.title)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.primary)
                                .lineLimit(1)
                            
                            Spacer()
                            
                            if let badge = store.current.badge, !badge.isEmpty {
                                BadgeView(text: badge, color: accentColor)
                            }
                        }
                        .padding(.top, 14)
                        
                        // ******************** Message ***********************
                        Text(store.current.message)
                            .font(.system(size: 12, weight: .regular))
                            .foregroundStyle(.secondary)
                            .lineLimit(3)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 5)
                        
                        // ******************** Opt. Big Value ****************
                        if let val = store.current.value {
                            let unit = store.current.unit ?? ""
                            let fmt  = val.truncatingRemainder(dividingBy: 1) == 0 ? String(format: "%.0f %@", val, unit) : String(format: "%.2f %@", val, unit)
                            Text(fmt)
                                .font(.system(size: 28, weight: .light).monospacedDigit())
                                .foregroundStyle(.primary)
                                .padding(.top, 4)
                        }
                        
                        // ******************** Opt. ProgressBar **************
                        if let prog = store.current.progress {
                            ProgressView(value: max(0, min(1, prog)))
                                .tint(accentColor)
                                .padding(.top, 8)
                        }
                        
                        Spacer(minLength: 4)
                        
                        // ******************** Timestamp *********************
                        if let ts = store.current.timestamp {
                            Text(ts, format: .relative(presentation: .named))
                                .font(.system(size: 9, weight: .regular))
                                .foregroundStyle(.tertiary)
                                .padding(.bottom, 10)
                        }
                    }
                    .padding(.leading, 12)
                    .padding(.trailing, 14)
                }
        }
        .frame(width: 320)
        .fixedSize(horizontal: false, vertical: true)
        .animation(.easeInOut(duration: 0.25), value: store.current.title)
        .animation(.easeInOut(duration: 0.25), value: store.current.message)
        .onTapGesture {
            if Properties.instance.hideOnClick! {
                WidgetPanelManager.shared.hide() // Hide widget on mouse tap
            }
        }
    }
}
