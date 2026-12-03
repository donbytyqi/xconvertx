//
//  FFmpegError.swift
//  XConvertX
//
//  Created by Don Bytyqi on 30.11.26.
//

import Foundation

enum FFmpegError: LocalizedError {
    case missing
    case failed(String)

    var errorDescription: String? {
        switch self {
        case .missing: "ffmpeg wasn't found in the app bundle or in Homebrew."
        case .failed(let log): log
        }
    }
}
