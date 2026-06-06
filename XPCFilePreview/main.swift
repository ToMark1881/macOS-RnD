//
//  main.swift
//  XPCFilePreview
//
//  Created by Vladyslav Vdovychenko on 01.06.2026.
//

import XPC
import QuickLookThumbnailing
import AppKit

startListener()

func startListener() {
    do {
        _ = try XPCListener(service: XPCConstants.filePreviewXPCServiceName, requirement: .isFromSameTeam()) { request in
            request.accept { message in
                Task {
                    let response = await performTask(with: message)
                    message.reply(response)
                }
                
                return nil
            }
        }
        dispatchMain()
    } catch {
        print("Failed to create listener, error: \(error)")
    }
}

func performTask(with message: XPCReceivedMessage) async -> XPCFilePreviewResponse {
    do {
        let request = try message.decode(as: XPCFilePreviewRequest.self)
        
        switch request {
        case .filePreview(let filePreviewRequest):
            let response = await createPreview(for: filePreviewRequest)
            return .filePreview(response)
        case .readFile(let bookmarkData):
            if let content = await readFile(for: bookmarkData) {
                return .readFile(.init(content: content))
            } else {
                return .error("Failed to read file")
            }
        }
    } catch {
        return .error(error.localizedDescription)
    }
}

func createPreview(for request: FilePreviewRequest) async -> FilePreviewResponse {
    do {
        if request.fileURL.hasDirectoryPath {
            fatalError("Check crashability, this is a directory")
        }
        
        let qlRequest = QLThumbnailGenerator.Request(fileAt: request.fileURL,
                                                     size: request.size,
                                                     scale: request.scale,
                                                     representationTypes: .all)
        
        let rep = try await QLThumbnailGenerator.shared
            .generateBestRepresentation(for: qlRequest)
        
        let png = rep.nsImage.tiffRepresentation
            .flatMap { NSBitmapImageRep(data: $0) }
            .flatMap { $0.representation(using: .png, properties: [:]) }
        
        return FilePreviewResponse(pngData: png,
                                   errorMessage: nil)
    } catch {
        return FilePreviewResponse(pngData: nil,
                                   errorMessage: error.localizedDescription)
    }
}

func readFile(for bookmarkData: Data) async -> String? {
    do {
        var stale = false
        let url = try! URL(
            resolvingBookmarkData: bookmarkData,
            options: [],
            relativeTo: nil,
            bookmarkDataIsStale: &stale
        )
        
        guard url.startAccessingSecurityScopedResource() else {
            return nil
        }
        defer { url.stopAccessingSecurityScopedResource() }
        
        let contents = try String(contentsOf: url, encoding: .utf8)
        return contents
    } catch {
        return nil
    }
}
