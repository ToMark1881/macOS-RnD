//
//  XPCSystemInfo.swift
//  XPCSystemInfo
//
//  Created by Vladyslav Vdovychenko on 03.06.2026.
//

import Foundation

class XPCSystemInfo: NSObject, XPCSystemInfoProtocol {
    
    func getUptime(with reply: @escaping (Double) -> Void) {
        reply(ProcessInfo.processInfo.systemUptime)
    }
    
    func getCPUInfo(with reply: @escaping (Double, Double) -> Void) {
        let processorCount = ProcessInfo.processInfo.processorCount
        let activeProcessorCount = ProcessInfo.processInfo.activeProcessorCount
        reply(Double(processorCount), Double(activeProcessorCount))
    }
}
