//
//  MenuBarSystemStatusApp.swift
//  MenuBarSystemStatus
//
//  Created by Vladyslav Vdovychenko on 06.06.2026.
//

import SwiftUI
import ServiceManagement

@main
struct MenuBarSystemStatusApp: App {
    
    @State private var startupLaunch: Bool = false
    
    var body: some Scene {
        MenuBarExtra("System Status", systemImage: "graph.2d") {
            VStack {
                LaunchAtLoginToggle()
                Button("Exit") { NSApp.terminate(nil) }
            }
            .padding()
            .frame(width: 220)
        }
        .menuBarExtraStyle(.window)
    }
    
}
