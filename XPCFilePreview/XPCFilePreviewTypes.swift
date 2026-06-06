//
//  XPCFilePreviewTypes.swift
//  XPCFilePreview
//
//  Created by Vladyslav Vdovychenko on 01.06.2026.
//

import Foundation

enum XPCFilePreviewRequest: Codable {
    case filePreview(FilePreviewRequest)
    case readFile(bookmarkData: Data)
}

struct FilePreviewRequest: Codable {
    let fileURL: URL
    let size: CGSize
    let scale: CGFloat
}

enum XPCFilePreviewResponse: Codable {
    case filePreview(FilePreviewResponse)
    case readFile(ReadFileResponse)
    case error(String)
}

struct FilePreviewResponse: Codable {
    let pngData: Data?
    let errorMessage: String?
}

struct ReadFileResponse: Codable {
    let content: String
}
