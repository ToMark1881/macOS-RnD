//
//  XPC_mainApp.swift
//  XPC-main
//
//  Created by Vladyslav Vdovychenko on 01.06.2026.
//

import SwiftUI

@main
struct XPC_mainApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(width: 300, height: 400)
        }.windowResizability(.contentSize)
    }
}
