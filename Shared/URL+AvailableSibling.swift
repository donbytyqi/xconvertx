//
//  URL+AvailableSibling.swift
//  XConvertX
//
//  Created by Don Bytyqi on 27.11.26.
//

import Foundation

extension URL {
    /// "photo.webp" -> "photo.png", or "photo 2.png" when that name is on disk or already claimed.
    func availableSibling(pathExtension: String, excluding claimed: Set<URL> = []) -> URL {
        let directory = deletingLastPathComponent()
        let stem = deletingPathExtension().lastPathComponent
        var candidate = directory.appending(path: "\(stem).\(pathExtension)")
        var suffix = 2
        while claimed.contains(candidate) || FileManager.default.fileExists(atPath: candidate.path(percentEncoded: false)) {
            candidate = directory.appending(path: "\(stem) \(suffix).\(pathExtension)")
            suffix += 1
        }
        return candidate
    }
}
