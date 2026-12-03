//
//  ImageConverter.swift
//  XConvertX
//
//  Created by Don Bytyqi on 28.11.26.
//

import Foundation
import ImageIO
import UniformTypeIdentifiers

enum ImageConverter {
    static func canWrite(_ type: UTType) -> Bool {
        writableTypes.contains(type.identifier)
    }

    static func convert(_ source: URL, to destination: URL, as type: UTType) throws {
        guard let image = CGImageSourceCreateWithURL(source as CFURL, nil), CGImageSourceGetCount(image) > 0 else {
            throw ImageConversionError.unreadable
        }
        guard let output = CGImageDestinationCreateWithURL(destination as CFURL, type.identifier as CFString, 1, nil) else {
            throw ImageConversionError.unwritable
        }
        let properties = [kCGImageDestinationLossyCompressionQuality: 0.9] as CFDictionary
        CGImageDestinationAddImageFromSource(output, image, 0, properties)
        guard CGImageDestinationFinalize(output) else { throw ImageConversionError.unwritable }
    }

    private static let writableTypes = Set(CGImageDestinationCopyTypeIdentifiers() as? [String] ?? [])
}
