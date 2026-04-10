//
//  Properties.swift
//  JavaUpdater
//
//  Created by Gerrit Grunwald on 01.08.20.
//  Copyright © 2020 Gerrit Grunwald. All rights reserved.
//

import Foundation
import SwiftUI


extension Key {
    static let hideOnClick : Key = "hideOnClick"
}


// Define storage
public struct Properties {
    
    static var instance = Properties()
    
    @UserDefault(key: .hideOnClick, defaultValue: false)
    var hideOnClick: Bool?
        
    private init() {}
}
