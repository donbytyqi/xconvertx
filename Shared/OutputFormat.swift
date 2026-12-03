//
//  OutputFormat.swift
//  XConvertX
//
//  Created by Don Bytyqi on 26.11.26.
//

import Foundation

struct OutputFormat: Sendable, Equatable {
    let fileExtension: String
    let title: String
    let kind: MediaKind

    static let all = [
        OutputFormat(fileExtension: "png", title: "PNG", kind: .image),
        OutputFormat(fileExtension: "jpg", title: "JPEG", kind: .image),
        OutputFormat(fileExtension: "heic", title: "HEIC", kind: .image),
        OutputFormat(fileExtension: "webp", title: "WebP", kind: .image),
        OutputFormat(fileExtension: "avif", title: "AVIF", kind: .image),
        OutputFormat(fileExtension: "tiff", title: "TIFF", kind: .image),
        OutputFormat(fileExtension: "gif", title: "GIF", kind: .image),
        OutputFormat(fileExtension: "bmp", title: "BMP", kind: .image),
        OutputFormat(fileExtension: "mp4", title: "MP4", kind: .video),
        OutputFormat(fileExtension: "mov", title: "MOV", kind: .video),
        OutputFormat(fileExtension: "mkv", title: "MKV", kind: .video),
        OutputFormat(fileExtension: "webm", title: "WebM", kind: .video),
        OutputFormat(fileExtension: "avi", title: "AVI", kind: .video),
        OutputFormat(fileExtension: "gif", title: "GIF", kind: .video),
    ]

    /// Formats the files of `kind` can be converted to; files of any other kind are ignored.
    static func options(for files: [URL], of kind: MediaKind) -> [OutputFormat] {
        let sources = Set(files.filter { MediaKind($0) == kind }.map(canonicalExtension))
        guard !sources.isEmpty else { return [] }
        return all.filter { $0.kind == kind && sources != [$0.fileExtension] }
    }

    private static func canonicalExtension(of file: URL) -> String {
        let pathExtension = file.pathExtension.lowercased()
        return aliases[pathExtension] ?? pathExtension
    }

    private static let aliases = ["jpeg": "jpg", "tif": "tiff"]
}
