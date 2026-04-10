//
//  WidgetFXModel.swift
//  WidgetFX
//
//  Created by Gerrit Grunwald on 09.04.26.
//

import Foundation
import SwiftUI
import Observation


@available(macOSApplicationExtension 15.0, *)
@Observable
public class WidgetFXModel {
    
    static let shared : WidgetFXModel = {
        let instance = WidgetFXModel()
        return instance
    }()
    
    var hideOnClick                      : Bool          = Properties.instance.hideOnClick! {
        didSet {
            Properties.instance.hideOnClick = self.hideOnClick
        }
    }
    var hideOnClickBinding               : Binding<Bool> {
        Binding(get: { self.hideOnClick }, set: { self.hideOnClick = $0 })
    }
}
