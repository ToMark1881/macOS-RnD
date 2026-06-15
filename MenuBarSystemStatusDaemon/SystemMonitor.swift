//
//  SystemMonitor.swift
//  MenuBarSystemStatusDaemon
//
//  Created by Vladyslav Vdovychenko on 06.06.2026.
//

import Foundation
import Darwin

class SystemMonitor {

    private var previousTicks: (used: Double, total: Double)?

    func cpuUsage() -> Double {
        var count = mach_msg_type_number_t(
            MemoryLayout<host_cpu_load_info_data_t>.stride / MemoryLayout<integer_t>.stride
        )
        var load = host_cpu_load_info_data_t()

        let result = withUnsafeMutablePointer(to: &load) { ptr in
            ptr.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { reboundPtr in
                host_statistics(mach_host_self(), HOST_CPU_LOAD_INFO, reboundPtr, &count)
            }
        }
        guard result == KERN_SUCCESS else { return 0 }

        // cpu_ticks: 0=user, 1=system, 2=idle, 3=nice
        let user = Double(load.cpu_ticks.0)
        let system = Double(load.cpu_ticks.1)
        let idle = Double(load.cpu_ticks.2)
        let nice = Double(load.cpu_ticks.3)

        let used = user + system + nice
        let total = used + idle

        defer { previousTicks = (used, total) }

        guard let previous = previousTicks else { return 0 }

        let usedDelta = used - previous.used
        let totalDelta = total - previous.total
        guard totalDelta > 0 else { return 0 }

        return min(max(usedDelta / totalDelta * 100, 0), 100)
    }

    func memoryUsage() -> (used: Double, total: Double) {
        let total = Double(ProcessInfo.processInfo.physicalMemory)

        var pageSize: vm_size_t = 0
        host_page_size(mach_host_self(), &pageSize)

        var stats = vm_statistics64()
        var count = mach_msg_type_number_t(
            MemoryLayout<vm_statistics64_data_t>.stride / MemoryLayout<integer_t>.stride
        )

        let result = withUnsafeMutablePointer(to: &stats) { ptr in
            ptr.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { reboundPtr in
                host_statistics64(mach_host_self(), HOST_VM_INFO64, reboundPtr, &count)
            }
        }
        guard result == KERN_SUCCESS else { return (0, total) }

        let ps = Double(pageSize)
        let active = Double(stats.active_count)
        let wired = Double(stats.wire_count)
        let compressed = Double(stats.compressor_page_count)

        let used = (active + wired + compressed) * ps
        return (min(used, total), total)
    }
}
