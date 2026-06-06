//
//  XPCSystemInfoProtocol.swift
//  XPCSystemInfo
//
//  Created by Vladyslav Vdovychenko on 03.06.2026.
//

import Foundation

@objc protocol XPCSystemInfoProtocol {
    func getUptime(with reply: @escaping (Double) -> Void)
    func getCPUInfo(with reply: @escaping (Double, Double) -> Void)
}
