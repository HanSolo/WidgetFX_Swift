//
//  BadgeView.swift
//  WidgetFX
//
//  Created by Gerrit Grunwald on 31.03.26.
//

import Foundation
import SwiftUI


struct BadgeView: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.system(size: 10, weight: .bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 6)
            .frame(minWidth: 20, minHeight: 16)
            .background(color, in: Capsule())
    }
}
