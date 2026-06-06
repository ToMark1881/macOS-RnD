//
//  main.swift
//  XPCFoundation
//
//  Created by Vladyslav Vdovychenko on 01.06.2026.
//

import Foundation

class ServiceDelegate: NSObject, NSXPCListenerDelegate {
    
    func listener(_ listener: NSXPCListener, shouldAcceptNewConnection newConnection: NSXPCConnection) -> Bool {
        let interface = NSXPCInterface(with: XPCFoundationProtocol.self)
        newConnection.exportedInterface = interface
        newConnection.exportedObject = XPCFoundation()
        newConnection.resume()
        
        return true
    }
}

let delegate = ServiceDelegate()
let listener = NSXPCListener.service()
listener.delegate = delegate
listener.resume()
