//
//  MediaKind.swift
//  XConvertX
//
//  Created by Don Bytyqi on 26.11.26.
//

import Foundation
import UniformTypeIdentifiers

enum MediaKind: String, CaseIterable, Sendable {
    case image, video

    init?(_ file: URL) {
        let pathExtension = file.pathExtension.lowercased()
        let type = UTType(filenameExtension: pathExtension)
        if let type, type.conforms(to: .image), type != .svg {
            self = .image
        } else if type?.conforms(to: .movie) == true || Self.undeclaredVideoExtensions.contains(pathExtension) {
            self = .video
        } else {
            return nil
        }
    }

    // macOS only declares types for these containers once a third-party player is installed.
    private static let undeclaredVideoExtensions: Set = [
        "mkv", "webm", "avi", "flv", "wmv", "ts", "mts", "m2ts", "mpg", "mpeg", "ogv", "3gp"
    ]
}
