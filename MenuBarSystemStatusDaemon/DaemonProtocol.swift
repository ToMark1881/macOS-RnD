//
//  DaemonProtocol.swift
//  MenuBarSystemStatusDaemon
//
//  Created by Vladyslav Vdovychenko on 07.06.2026.
//

import Foundation

@objc(SystemStatistics)
final class SystemStatistics: NSObject, NSSecureCoding {

    static var supportsSecureCoding: Bool { true }

    let cpu: Double
    let memPercent: Double
    let memUsedBytes: Double
    let memTotalBytes: Double

    init(cpu: Double, memPercent: Double, memUsedBytes: Double, memTotalBytes: Double) {
        self.cpu = cpu
        self.memPercent = memPercent
        self.memUsedBytes = memUsedBytes
        self.memTotalBytes = memTotalBytes
        super.init()
    }

    required init?(coder: NSCoder) {
        cpu = coder.decodeDouble(forKey: "cpu")
        memPercent = coder.decodeDouble(forKey: "memPercent")
        memUsedBytes = coder.decodeDouble(forKey: "memUsedBytes")
        memTotalBytes = coder.decodeDouble(forKey: "memTotalBytes")
        super.init()
    }

    func encode(with coder: NSCoder) {
        coder.encode(cpu, forKey: "cpu")
        coder.encode(memPercent, forKey: "memPercent")
        coder.encode(memUsedBytes, forKey: "memUsedBytes")
        coder.encode(memTotalBytes, forKey: "memTotalBytes")
    }
}

@objc protocol DaemonProtocol {
    @objc func performCalculation(firstNumber: Int, secondNumber: Int, with reply: @escaping (Int) -> Void)
    @objc func getSystemStats(with reply: @escaping (SystemStatistics) -> Void)
}

extension NSXPCInterface {
    
    static func daemonProtocol() -> NSXPCInterface {
        let interface = NSXPCInterface(with: DaemonProtocol.self)
        let allowed = NSSet(array: [SystemStatistics.self]) as! Set<AnyHashable>
        interface.setClasses(
            allowed,
            for: #selector(DaemonProtocol.getSystemStats(with:)),
            argumentIndex: 0,
            ofReply: true
        )
        return interface
    }
}
