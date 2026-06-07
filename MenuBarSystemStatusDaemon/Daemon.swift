//
//  Daemon.swift
//  MenuBarSystemStatusDaemon
//
//  Created by Vladyslav Vdovychenko on 07.06.2026.
//

import Foundation

class Daemon: NSObject, DaemonProtocol {

    @objc func performCalculation(firstNumber: Int, secondNumber: Int, with reply: @escaping (Int) -> Void) {
        let response = firstNumber + secondNumber
        reply(response)
    }
}
