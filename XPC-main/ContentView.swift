//
//  ContentView.swift
//  XPC-main
//
//  Created by Vladyslav Vdovychenko on 01.06.2026.
//

import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    
    private enum ContentViewState: CaseIterable {
        case ai
        case preview
        case systemInfo
        
        var displayTitle: String {
            switch self {
            case .ai: return "AI buddy"
            case .preview: return "Preview generator"
            case .systemInfo: return "System info"
            }
        }
    }
    
    private var aiService = XPCAIService()
    private var previewService = XPCFilePreviewService()
    private var systemInfoService = XPCSystemInfoService()
    
    @State private var prompt: String = ""
    @State private var response: String?
    @State private var isThinking: Bool = false
    @State private var state: ContentViewState = .preview
    @State private var previewImage: NSImage?
    @State private var fileContent: String?
    @State private var systemInfo: String?
    
    var body: some View {
        ScrollView {
            VStack {
                Text("Please select functionality:")
                Picker("", selection: $state) {
                    ForEach(ContentViewState.allCases, id: \.self) { state in
                        Text(state.displayTitle)
                    }
                }
                .padding(.bottom)
                
                switch state {
                case .ai: aiBody
                case .preview: previewBody
                case .systemInfo: systemInfoBody
                }
                
                Spacer()
            }
            .padding()
        }
    }
    
    var aiBody: some View {
        VStack {
            Text("Ask me anything:")
            
            TextField("Enter your prompt here...", text: $prompt)
            
            if isThinking {
                ProgressView()
                    .progressViewStyle(.automatic)
                    .frame(width: 20, height: 20)
                    .padding(.vertical)
            }
            
            if let response {
                Text(response)
            }
            
            Button("Ask") {
                isThinking = true
                response = nil
                Task {
                    response = await aiService.sendRequest(with: prompt)
                    isThinking = false
                }
            }
        }
        .task {
            aiService.setupConnection()
        }
    }
    
    var previewBody: some View {
        VStack {
            DragNDropView { url in
                previewImage = nil
                
                Task {
                    previewImage = try await previewService.generatePreview(for: url)
                }
            }
            
            Button("Read file") {
                openPanel()
            }
            
            if let previewImage {
                Image(nsImage: previewImage)
                    .resizable()
                    .frame(width: 150, height: 150)
            }
            
            if let fileContent {
                Text(fileContent)
            }
        }
    }
    
    var systemInfoBody: some View {
        VStack {
            Text("System Info:")
            
            Button("Fetch uptime") {
                Task {
                    let uptime = try! await systemInfoService.getUptime()
                    let formatter = DateComponentsFormatter()
                    formatter.allowedUnits = [.hour, .minute, .second]
                    formatter.unitsStyle = .full

                    if let formattedString = formatter.string(from: uptime) {
                        systemInfo = formattedString
                    }
                }
            }
            
            Button("Get CPU and Memory") {
                Task {
                    let info = try! await systemInfoService.getCPUAndMemoryUsage()
                    systemInfo = "ProcessorCount: \(info.0)%\nActiveProcessorCount: \(info.1)%"
                }
            }
            
            if let systemInfo {
                Text(systemInfo)
            }
        }.task {
            systemInfoService.setupConnection()
        }
    }
    
    func openPanel() {
        let openPanel = NSOpenPanel()
        openPanel.allowsMultipleSelection = false
        openPanel.allowedContentTypes = [.text]
        openPanel.canChooseDirectories = false
        openPanel.canChooseFiles = true
        openPanel.begin { response in
            guard response == .OK,
                  let url = openPanel.url else { return }
            do {
                let bookmark = try url.bookmarkData(
                    options: [],
                    includingResourceValuesForKeys: nil,
                    relativeTo: nil
                )
                Task { @MainActor in
                    do {
                        fileContent = try await previewService.readFile(for: bookmark)
                    } catch {
                        print("read error:", error)
                    }
                }
            } catch {
                print("bookmark error:", error)
            }
        }
    }
    
}

#Preview(traits: .fixedLayout(width: 300, height: 400)) {
    ContentView()
}
