//
//  XPCFoundationProtocol.swift
//  XPCFoundation
//
//  Created by Vladyslav Vdovychenko on 01.06.2026.
//

import Foundation

@objc protocol XPCFoundationProtocol {
    func ask(with prompt: String, with reply: @escaping (String) -> Void)
}
