//
//  XPCFoundation.swift
//  XPCFoundation
//
//  Created by Vladyslav Vdovychenko on 01.06.2026.
//

import Foundation
import FoundationModels

/// This object implements the protocol which we have defined. It provides the actual behavior for the service. It is 'exported' by the service to make it available to the process hosting the service over an NSXPCConnection.
class XPCFoundation: NSObject, XPCFoundationProtocol {
    
    func ask(with prompt: String, with reply: @escaping (String) -> Void) {
        let model = SystemLanguageModel.default
        switch model.availability {
        case .available:
            break
        case .unavailable(let reason):
            reply("Error: \(reason)")
            return
        }
        
        let session = LanguageModelSession(
            model: model,
            instructions: "You are an ironic assistant who always responds with a joke."
        )
        
        Task {
            let response = try await session.respond(to: prompt)
            let content = response.content
            reply(content)
        }
    }
}
