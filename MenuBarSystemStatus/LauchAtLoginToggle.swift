//
//  LauchAtLoginToggle.swift
//  MenuBarSystemStatus
//
//  Created by Vladyslav Vdovychenko on 06.06.2026.
//

import ServiceManagement
import SwiftUI

struct LaunchAtLoginToggle: View {
    @AppStorage("launchAtLogin") private var launchAtLogin = false
    
    var body: some View {
        Toggle("Launch on login", isOn: Binding(
            get: {
                launchAtLogin || (SMAppService.mainApp.status == .enabled)
            },
            set: { newValue in
                do {
                    if newValue {
                        try SMAppService.mainApp.register()
                    } else {
                        try SMAppService.mainApp.unregister()
                    }
                    
                    launchAtLogin = newValue
                } catch {
                    print("Failed to set login item: \(error)")
                }
            }
        ))
    }
}
