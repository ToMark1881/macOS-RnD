//
//  XPCAIService.swift
//  XPC-main
//
//  Created by Vladyslav Vdovychenko on 01.06.2026.
//

import Foundation

class XPCAIService: NSObject {
    
    private var connection: NSXPCConnection?
    
    func setupConnection() {
        connection = NSXPCConnection(serviceName: XPCConstants.aiXPCServiceName)
        connection?.remoteObjectInterface = NSXPCInterface(with: XPCFoundationProtocol.self)
        connection?.invalidationHandler = {
            print("Connection invalidated — service crashed or quit")
        }
        connection?.interruptionHandler = {
            print("Connection interrupted — service crashed, will relaunch")
        }
        
        connection?.resume()
    }
    
    func sendRequest(with prompt: String) async -> String? {
        return await withCheckedContinuation { continuation in
            guard let proxy = self.connection?.remoteObjectProxyWithErrorHandler({ error in
                print("XPC call failed: \(error)")
                continuation.resume(returning: nil)
            }) as? XPCFoundationProtocol else {
                continuation.resume(returning: nil)
                return
            }

            proxy.ask(with: prompt) { response in
                continuation.resume(returning: response)
            }
        }
    }
}
