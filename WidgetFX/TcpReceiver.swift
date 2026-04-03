//
//  TcpReceiver.swift
//  WidgetFX
//
//  Created by Gerrit Grunwald on 01.04.26.
//

import Foundation

// ─────────────────────────────────────────────────────────────────────────────
// Check if WidgetFX is listening on port 9000 in the shell
// > lsof -i : 9000
//
// Send a test command via the shell
// echo '{"title":"TCP Info","message":"Info send via TCP socket","style":"info","icon":"info.circle.fill","timestamp":1775042971,"alert":true}' | nc 127.0.0.1 9000
// ─────────────────────────────────────────────────────────────────────────────

final class TcpReceiver {

    let host: String
    let port: UInt16

    /// Called on `callbackQueue` every time a complete JSON message arrives.
    var onWidgetDataReceived: ((WidgetData) -> Void)?

    /// Called on `callbackQueue` when any error occurs.
    var onError: ((String) -> Void)?

    /// Queue on which callbacks are delivered (defaults to main).
    var callbackQueue: DispatchQueue = .main

    private var serverFd      : Int32         = -1
    private var isRunning     : Bool          = false
    private let listenerQueue : DispatchQueue = DispatchQueue(label: "TcpReceiver.listener", qos: .utility)


    init(host: String = "0.0.0.0", port: UInt16 = Constants.TCP_PORT) {
        self.host = host
        self.port = port
    }
    

    func start() {
        guard !isRunning else { return }
        isRunning = true
        debugPrint("TCP Receiver started")
        listenerQueue.async { [weak self] in
            self?.runAcceptLoop()
        }
    }

    func stop() {
        isRunning = false
        if serverFd >= 0 {
            close(serverFd)
            serverFd = -1
        }
        print("[TcpReceiver] Stopped.")
    }

    
    private func runAcceptLoop() {
        guard let fd = bindAndListen() else { return }
        serverFd = fd
        print("[TcpReceiver] Listening on \(host):\(port) …")

        while isRunning {
            // accept() blocks until a client connects
            let clientFd = accept(fd, nil, nil)
            guard clientFd >= 0 else {
                if isRunning {
                    emit(error: "accept() failed: \(String(cString: strerror(errno)))")
                }
                continue
            }

            // Handle each connection on a short-lived thread so the accept
            // loop is free to take the next connection immediately.
            let clientQueue = DispatchQueue(label: "TcpReceiver.client.\(clientFd)",
                                            qos: .utility)
            clientQueue.async { [weak self] in
                self?.handleClient(fd: clientFd)
            }
        }
    }

    private func handleClient(fd: Int32) {
        defer { close(fd) }

        guard let jsonString = readLine(fd: fd), !jsonString.isEmpty else {
            emit(error: "Received empty or unreadable data from client.")
            return
        }

        //print("[TcpReceiver] Raw JSON: \(jsonString)")

        guard let data = jsonString.data(using: .utf8) else {
            emit(error: "Could not convert received string to Data.")
            return
        }

        do {
            let widgetData = try JSONDecoder().decode(WidgetData.self, from: data)
            callbackQueue.async { [weak self] in
                self?.onWidgetDataReceived?(widgetData)
            }
        } catch {
            emit(error: "JSON decode error: \(error)")
        }
    }


    /// Creates, binds, and starts listening on a TCP server socket.
    private func bindAndListen() -> Int32? {
        let fd = socket(AF_INET, Int32(SOCK_STREAM), 0)
        guard fd >= 0 else {
            emit(error: "socket() failed: \(String(cString: strerror(errno)))")
            return nil
        }

        // Allow the port to be reused immediately after a restart
        var yes: Int32  = 1
        setsockopt(fd, SOL_SOCKET, SO_REUSEADDR, &yes, socklen_t(MemoryLayout<Int32>.size))

        var addr        = sockaddr_in()
        addr.sin_family = sa_family_t(AF_INET)
        addr.sin_port   = port.bigEndian
        addr.sin_addr   = in_addr(s_addr: INADDR_ANY)

        let bindResult = withUnsafePointer(to: &addr) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                bind(fd, $0, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }

        guard bindResult == 0 else {
            emit(error: "bind() failed: \(String(cString: strerror(errno)))")
            close(fd)
            return nil
        }

        guard listen(fd, 5) == 0 else {
            emit(error: "listen() failed: \(String(cString: strerror(errno)))")
            close(fd)
            return nil
        }

        return fd
    }

    /// Reads bytes from `fd` until a newline or EOF; returns the line without the terminator.
    private func readLine(fd: Int32) -> String? {
        var buffer = [UInt8]()
        var byte   = UInt8(0)

        while true {
            let n = read(fd, &byte, 1)
            if n <= 0 { break }
            if byte == UInt8(ascii: "\n") { break }
            buffer.append(byte)
        }

        if buffer.last == UInt8(ascii: "\r") { buffer.removeLast() }
        return buffer.isEmpty ? nil : String(bytes: buffer, encoding: .utf8)
    }

    private func emit(error message: String) {
        print("[TcpReceiver] Error: \(message)")
        callbackQueue.async { [weak self] in
            self?.onError?(message)
        }
    }
}
