//
//  main.swift
//  MenuBarSystemStatusDaemon
//
//  Created by Vladyslav Vdovychenko on 06.06.2026.
//

import Foundation
import os

let logger = Logger(subsystem: "com.tomark.MenuBarSystemStatus.Daemon", category: "Default")

class ServiceDelegate: NSObject, NSXPCListenerDelegate {

    func listener(_ listener: NSXPCListener, shouldAcceptNewConnection newConnection: NSXPCConnection) -> Bool {
        logger.info("Received new connection request")

        newConnection.interruptionHandler = {
            logger.error("Connection interrupted")
        }

        newConnection.invalidationHandler = {
            logger.error("Connection invalidated")
        }
        newConnection.exportedInterface = NSXPCInterface(with: DaemonProtocol.self)
        let exportedObject = Daemon()
        newConnection.exportedObject = exportedObject
        
        let requirement = "identifier \"com.tomark.MenuBarSystemStatus\""
        newConnection.setCodeSigningRequirement(requirement)
        
        newConnection.resume()
        logger.info("Connection configured and resumed")
        return true
    }
}

let delegate = ServiceDelegate()
logger.info("Delegate created")
let listener = NSXPCListener(machServiceName: "com.tomark.MenuBarSystemStatus.Daemon")
logger.info("Listener created")
listener.delegate = delegate
listener.resume()
logger.info("Listener resumed")
RunLoop.current.run()

