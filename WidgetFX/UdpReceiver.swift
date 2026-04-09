//
//  UDPServer.swift
//  WidgetFX
//
//  Created by Gerrit Grunwald on 09.04.26.
//

import Foundation
import Network


final class UdpReceiver: Sendable {
    private let connectionListener: NWListener
    
    var onWidgetDataReceived : ((WidgetData) -> Void)?
    var callbackQueue        : DispatchQueue = .main
    
    
    init(port: UInt16) throws {
        
        connectionListener = try NWListener(using: .udp, on: NWEndpoint.Port(integerLiteral: port))
        connectionListener.newConnectionHandler = { [weak self] connection in
            connection.start(queue: .global())
            self?.receive(on: connection)
        }

        connectionListener.stateUpdateHandler = { state in
            debugPrint("Server state: \(state)")
        }
    }
    
    
    func start() {
        connectionListener.start(queue: .global())
        debugPrint("Server started")
    }
    
    func stop() {
        connectionListener.cancel()
        debugPrint("Server stopped")
    }
    
    func receive(on connection: NWConnection) {
        connection.receiveMessage { data, _, _, error in
            if let error = error {
                debugPrint("New message error: \(error)")
            }
            
            if let data = data, let jsonString = String(data: data, encoding: .utf8) {
                guard let jsonData = jsonString.data(using: .utf8) else {
                    debugPrint("Could not convert received string to Data. ")
                    return
                }

                do {
                    let widgetData = try JSONDecoder().decode(WidgetData.self, from: jsonData)
                    self.callbackQueue.async { [weak self] in
                        self?.onWidgetDataReceived?(widgetData)
                    }
                } catch {
                    debugPrint("JSON decode error: \(error)")
                }
            }
        }
    }
}
