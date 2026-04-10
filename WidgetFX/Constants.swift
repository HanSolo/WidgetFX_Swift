//
//  Constants.swift
//  WidgetFX
//
//  Created by Gerrit Grunwald on 30.03.26.
//

import Foundation
import CoreGraphics


public struct Constants {
    public static let APP_GROUP_ID  : String  = "group.eu.hansolo.WidgetFX"
    public static let TCP_PORT      : UInt16  = 9000
    public static let UDP_PORT      : Int     = 9999
    public static let WIDTH         : CGFloat = 320
    public static let HEIGHT        : CGFloat = 172
    public static let HOME_FOLDER   : String  = String(FileManager.default.homeDirectoryForCurrentUser.path())
    public static let JSON_FILENAME : String  = "widget_data.json"
    public static let ORIGIN_X_UD   : String  = "originX"
    public static let ORIGIN_Y_UD   : String  = "originY"
    
}
