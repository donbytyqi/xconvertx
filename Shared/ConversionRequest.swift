//
//  ConversionRequest.swift
//  XConvertX
//
//  Created by Don Bytyqi on 27.11.26.
//

import Foundation

/// What the Finder extension hands to the app, carried as an `xconvertx://` URL.
struct ConversionRequest: Sendable, Equatable {
    let files: [URL]
    let format: OutputFormat

    private static let scheme = "xconvertx"
    private static let host = "convert"

    /// Keeps only the files of the format's kind, so a mixed selection converts just its images or just its videos.
    init?(files: [URL], format: OutputFormat) {
        let files = files.filter { MediaKind($0) == format.kind }
        guard !files.isEmpty else { return nil }
        self.files = files
        self.format = format
    }

    init?(url: URL) {
        guard url.scheme == Self.scheme, url.host() == Self.host,
              let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems
        else { return nil }
        func values(_ name: String) -> [String] { items.filter { $0.name == name }.compactMap(\.value) }
        guard let kind = values("kind").first.flatMap(MediaKind.init(rawValue:)),
              let format = OutputFormat.all.first(where: { $0.kind == kind && $0.fileExtension == values("to").first })
        else { return nil }
        self.init(files: values("file").map { URL(filePath: $0) }, format: format)
    }

    var url: URL? {
        var components = URLComponents()
        components.scheme = Self.scheme
        components.host = Self.host
        components.queryItems = [
            URLQueryItem(name: "kind", value: format.kind.rawValue),
            URLQueryItem(name: "to", value: format.fileExtension),
        ] + files.map { URLQueryItem(name: "file", value: $0.path(percentEncoded: false)) }
        return components.url
    }
}
