//
//  XPCFilePreviewService.swift
//  XPC-main
//
//  Created by Vladyslav Vdovychenko on 01.06.2026.
//

import Foundation
import XPC
import AppKit

class XPCFilePreviewService {
    
    enum PreviewError: Error {
        case emptyResponse(String?)
        case decodingFailed
    }
    
    private let session: XPCSession
    
    init() {
        session = try! XPCSession(xpcService: XPCConstants.filePreviewXPCServiceName)
    }
    
    func generatePreview(for fileURL: URL) async throws -> NSImage? {
        let filePreviewRequest = FilePreviewRequest(
            fileURL: fileURL,
            size: CGSize(width: 400, height: 400),
            scale: NSScreen.main?.backingScaleFactor ?? 2
        )
        
        let request = XPCFilePreviewRequest.filePreview(filePreviewRequest)
        
        let response: XPCFilePreviewResponse = try await withCheckedThrowingContinuation { continuation in
            do {
                try session.send(request, replyHandler: { (result: Result<XPCFilePreviewResponse, Error>) in
                    switch result {
                    case .success(let value): continuation.resume(returning: value)
                    case .failure(let error): continuation.resume(throwing: error)
                    }
                })
            } catch {
                continuation.resume(throwing: error)
            }
        }
        
        switch response {
        case .filePreview(let filePreviewResponse):
            guard let data = filePreviewResponse.pngData,
                  let image = NSImage(data: data) else {
                throw PreviewError.emptyResponse(filePreviewResponse.errorMessage)
            }
            return image
            
        default:
            break
        }
        
        return nil
    }
    
    func readFile(for bookmark: Data) async throws -> String? {
        let request = XPCFilePreviewRequest.readFile(bookmarkData: bookmark)
        
        let response: XPCFilePreviewResponse = try await withCheckedThrowingContinuation { continuation in
            do {
                try session.send(request, replyHandler: { (result: Result<XPCFilePreviewResponse, Error>) in
                    switch result {
                    case .success(let value): continuation.resume(returning: value)
                    case .failure(let error): continuation.resume(throwing: error)
                    }
                })
            } catch {
                continuation.resume(throwing: error)
            }
        }
        
        switch response {
        case .readFile(let readFileResponse):
            return readFileResponse.content
        default:
            break
        }
        
        return nil
    }
    
}
