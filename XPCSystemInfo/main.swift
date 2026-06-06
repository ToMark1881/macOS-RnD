//
//  main.swift
//  XPCSystemInfo
//
//  Created by Vladyslav Vdovychenko on 03.06.2026.
//

import Foundation

class ServiceDelegate: NSObject, NSXPCListenerDelegate {
    
    func listener(_ listener: NSXPCListener, shouldAcceptNewConnection newConnection: NSXPCConnection) -> Bool {
        let interface = NSXPCInterface(with: (any XPCSystemInfoProtocol).self)
        newConnection.exportedInterface = interface
        newConnection.exportedObject = XPCSystemInfo()
        newConnection.resume()
        return true
    }
}

let delegate = ServiceDelegate()

let listener = NSXPCListener.service()
listener.delegate = delegate
listener.resume()
