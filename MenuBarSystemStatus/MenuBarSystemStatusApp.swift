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
                MenuBarContentView()
                Button("Exit") { NSApp.terminate(nil) }
            }
            .padding()
            .frame(width: 300)
        }
        .menuBarExtraStyle(.window)
    }
    
}

struct MenuBarContentView: View {
    
    let daemonServiceName = "com.tomark.MenuBarSystemStatus.Daemon"
    var daemonServicePlist: String {
        daemonServiceName + ".plist"
    }
    
    @State private var daemonRegistered: Bool = false
    @State private var daemonApproved: Bool = false
    @State private var launchAtLogin: Bool = false
    
    @State private var testResult: Int?
    @State private var systemStatistic: SystemStatistics?
    
    var body: some View {
        VStack {
            LaunchAtLoginToggle()
            
            HStack {
                Text("Daemon Is Registered:")
                Image(systemName: daemonRegistered ? "checkmark.square.fill" : "x.square.fill")
                    .foregroundColor(daemonRegistered ? Color.green : Color.red)
            }
            
            HStack {
                Text("Daemon Is Approved:")
                Image(systemName: daemonApproved ? "checkmark.square.fill" : "x.square.fill")
                    .foregroundColor(daemonApproved ? Color.green : Color.red)
            }
            
            Button("Register Daemon Service") {
                print("Registering \(daemonServicePlist)")
                let service = SMAppService.daemon(plistName: daemonServicePlist)
                
                do {
                    try service.register()
                    print("Successfully registered \(service)")
                    checkStatus()
                } catch {
                    print("Unable to register \(error)")
                }
            }
            
            Button("Unregister Daemon Service") {
                print("Unregistering \(daemonServicePlist)")
                let service = SMAppService.daemon(plistName: daemonServicePlist)
                
                do {
                    try service.unregister()
                    print("Successfully unregistered \(service)")
                    daemonRegistered = false
                    daemonApproved = false
                    testResult = nil
                } catch {
                    print("Unable to unregister \(error)")
                }
            }
            
            Button("Check Daemon Status") {
                checkStatus()
            }
            
            if daemonRegistered && daemonApproved {
                Button("Test Daemon") {
                    print("TEST: Sending Daemon Request")
                    
                    let connection = NSXPCConnection(machServiceName: daemonServiceName)
                    print("TEST: Connection: \(connection)")
                    
                    connection.remoteObjectInterface = .daemonProtocol()
                    connection.interruptionHandler = {
                        print("TEST: XPC connection interrupted")
                    }
                    connection.invalidationHandler = {
                        print("TEST: XPC connection invalidated")
                    }
                    connection.resume()
                    print("TEST: Connection resumed")

                    let proxy = connection.remoteObjectProxyWithErrorHandler { error in
                        print("TEST: XPC error: \(error)")
                    } as? DaemonProtocol

                    if let proxy {
                        print("TEST: Proxy: \(proxy)")
                        proxy.performCalculation(firstNumber: 23, secondNumber: 19) { result in
                            print("Result of calculation is: \(result)")
                            DispatchQueue.main.async {
                                testResult = result
                            }
                        }
                        print("TEST: Done")
                    } else {
                        print("TEST: Failed to create proxy")
                    }
                    
                    // connection.invalidate()
                }
                
                Button("Get system info") {
                    print("TEST: Sending Daemon Request")
                    
                    let connection = NSXPCConnection(machServiceName: daemonServiceName)
                    print("TEST: Connection: \(connection)")
                    
                    connection.remoteObjectInterface = .daemonProtocol()
                    connection.interruptionHandler = {
                        print("TEST: XPC connection interrupted")
                    }
                    connection.invalidationHandler = {
                        print("TEST: XPC connection invalidated")
                    }
                    connection.resume()
                    print("TEST: Connection resumed")

                    let proxy = connection.remoteObjectProxyWithErrorHandler { error in
                        print("TEST: XPC error: \(error)")
                    } as? DaemonProtocol

                    if let proxy {
                        print("TEST: Proxy: \(proxy)")
                        proxy.getSystemStats { stats in
                            DispatchQueue.main.async {
                                systemStatistic = stats
                            }
                        }
                        print("TEST: Done")
                    } else {
                        print("TEST: Failed to create proxy")
                    }
                    
                    // connection.invalidate()
                }
            }
            
            if testResult != nil {
                Text("Test Result: \(testResult!)")
                
                Button("Clear result") {
                    testResult = nil
                }
            }
            
            if let systemStatistic {
                VStack {
                    Text("CPU: \(systemStatistic.cpu)%")
                    Text("Memory: \(systemStatistic.memPercent)%")
                    Text("Load: \(systemStatistic.memUsedBytes)")
                    Text("Free: \(systemStatistic.memTotalBytes - systemStatistic.memUsedBytes)")
                    Text("All: \(systemStatistic.memTotalBytes)")
                }
            }
        }
        .padding()
        .navigationTitle("LaunchDaemon Testing")
        .onAppear() {
            checkStatus()
        }
    }
    
    func checkStatus() {
        print("Checking Daemon Service Status")
        let service = SMAppService.daemon(plistName: daemonServicePlist)
        print("Daemon Service Status: \(service.status)")

        switch service.status {
        case .enabled:
            print("Daemon Service is enabled and approved")
            daemonRegistered = true
            daemonApproved = true
        case .requiresApproval:
            print("Daemon Service requires approval")
            daemonRegistered = true
            daemonApproved = false
            SMAppService.openSystemSettingsLoginItems()
        case .notRegistered, .notFound:
            print("Daemon Service is not registered")
            daemonRegistered = false
            daemonApproved = false
        @unknown default:
            print("Daemon Service has unknown status")
            daemonRegistered = false
            daemonApproved = false
        }
    }
}
