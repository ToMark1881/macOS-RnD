//
//  XPCSystemInfoService.swift
//  XPC-main
//
//  Created by Vladyslav Vdovychenko on 03.06.2026.
//

import Foundation

class XPCSystemInfoService: NSObject {
    
    enum SystemInfoError: Error {
        case noConnection
        case wrongProtocol
    }
    
    private var connection: NSXPCConnection?
    
    func setupConnection() {
        connection = NSXPCConnection(serviceName: XPCConstants.systemInfoXPCServiceName)
        connection?.remoteObjectInterface = NSXPCInterface(with: XPCSystemInfoProtocol.self)
        connection?.invalidationHandler = {
            print("Connection invalidated — service crashed or quit")
        }
        connection?.interruptionHandler = {
            print("Connection interrupted — service crashed, will relaunch")
        }
        
        connection?.resume()
    }
    
    func getUptime() async throws -> Double {
        return try await withCheckedThrowingContinuation { continuation in
            guard let proxy = self.connection?.remoteObjectProxyWithErrorHandler({ error in
                continuation.resume(throwing: SystemInfoError.noConnection)
            }) as? XPCSystemInfoProtocol else {
                continuation.resume(throwing: SystemInfoError.wrongProtocol)
                return
            }

            proxy.getUptime { double in
                continuation.resume(returning: double)
            }
        }
    }
    
    func getCPUAndMemoryUsage() async throws -> (cpu: Double, memory: Double) {
        return try await withCheckedThrowingContinuation { continuation in
            guard let proxy = self.connection?.remoteObjectProxyWithErrorHandler({ error in
                continuation.resume(throwing: SystemInfoError.noConnection)
            }) as? XPCSystemInfoProtocol else {
                continuation.resume(throwing: SystemInfoError.wrongProtocol)
                return
            }

            proxy.getCPUInfo(with: { processorCount, activeProcessorCount in
                continuation.resume(returning: (processorCount, activeProcessorCount))
            })
        }
    }
}
