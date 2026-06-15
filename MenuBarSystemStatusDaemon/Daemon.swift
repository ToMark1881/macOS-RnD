//
//  Daemon.swift
//  MenuBarSystemStatusDaemon
//
//  Created by Vladyslav Vdovychenko on 07.06.2026.
//

import Foundation

class Daemon: NSObject, DaemonProtocol {

    private let monitor = SystemMonitor()

    @objc func performCalculation(firstNumber: Int, secondNumber: Int, with reply: @escaping (Int) -> Void) {
        let response = firstNumber + secondNumber
        reply(response)
    }

    @objc func getSystemStats(with reply: @escaping (SystemStatistics) -> Void) {
        let cpu = monitor.cpuUsage()
        let mem = monitor.memoryUsage()
        let memPercent = mem.total > 0 ? mem.used / mem.total * 100 : 0
        
        let stats = SystemStatistics(
            cpu: cpu,
            memPercent: memPercent,
            memUsedBytes: mem.used,
            memTotalBytes: mem.total
        )
        
        reply(stats)
    }
}
