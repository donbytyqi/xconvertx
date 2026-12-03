//
//  ImageConversionError.swift
//  XConvertX
//
//  Created by Don Bytyqi on 28.11.26.
//

import Foundation

enum ImageConversionError: LocalizedError {
    case unreadable, unwritable

    var errorDescription: String? {
        switch self {
        case .unreadable: "The image couldn't be read."
        case .unwritable: "The converted image couldn't be written."
        }
    }
}
