//
//  DaemonProtocol.swift
//  MenuBarSystemStatusDaemon
//
//  Created by Vladyslav Vdovychenko on 07.06.2026.
//

import Foundation

@objc protocol DaemonProtocol {
    @objc func performCalculation(firstNumber: Int, secondNumber: Int, with reply: @escaping (Int) -> Void)
}
