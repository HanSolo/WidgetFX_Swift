import Foundation
import Network
import Combine


class UdpReceiver: ObservableObject {

    @Published private(set) public var isReady   : Bool = false
    @Published public              var listening : Bool = true
    
    var onWidgetDataReceived : ((WidgetData) -> Void)?
    var callbackQueue        : DispatchQueue = .main
    
    var listener             : NWListener?
    var connection           : NWConnection?
    var queue                : DispatchQueue = DispatchQueue.global(qos: .userInitiated)
    
    
    convenience init(on port: Int) {
        self.init(on: NWEndpoint.Port(integerLiteral: NWEndpoint.Port.IntegerLiteralType(port)))
    }
    init(on port: NWEndpoint.Port) {
        let params = NWParameters.udp
        params.allowFastOpen = true
        
        self.listener = try? NWListener(using: params, on: port)
        self.listener?.stateUpdateHandler = { update in
            switch update {
                case .ready:
                    self.isReady = true
                    debugPrint("UdpReceiver connected to port \(port)")
                case .failed, .cancelled:
                    self.listening = false
                    self.isReady   = false
                    debugPrint("UdpReceiver disconnected from port \(port)")
                default:
                    debugPrint("UdpReceiver connecting to port \(port)...")
            }
        }
        self.listener?.newConnectionHandler = { connection in
            debugPrint("UdpReceiver receiving new message")
            self.createConnection(connection: connection)
        }
        self.listener?.start(queue: self.queue)
    }
    
    func createConnection(connection: NWConnection) {
        self.connection = connection
        self.connection?.stateUpdateHandler = { (newState) in
            switch (newState) {
            case .ready:
                debugPrint("UdpReceiver ready to receive message - \(connection)")
                self.receive()
            case .cancelled, .failed:
                debugPrint("UdpReceiver failed to receive message - \(connection)")
                self.listener?.cancel()
                self.listening = false
            default:
                debugPrint("UdpReceiver waiting to receive message - \(connection)")
            }
        }
        self.connection?.start(queue: .global())
    }
    
    func receive() {
        self.connection?.receiveMessage { data, context, isComplete, error in
            if let unwrappedError = error {
                debugPrint("Error: NWError received in \(#function) - \(unwrappedError)")
                return
            }
            guard isComplete, let data = data else {
                debugPrint("Error: Received nil Data with context - \(String(describing: context))")
                return
            }
            if self.listening { self.receive() }
            
            DispatchQueue.main.async {
                if let jsonString = String(data: data, encoding: .utf8) {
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
    
    func cancel() {
        self.listening = false
        self.connection?.cancel()
    }
}
