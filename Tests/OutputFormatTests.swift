//
//  OutputFormatTests.swift
//  XConvertXTests
//
//  Created by Don Bytyqi on 2.12.26.
//

import Foundation
import Testing

struct OutputFormatTests {
    private func files(_ paths: String...) -> [URL] {
        paths.map { URL(filePath: $0) }
    }

    @Test func imagesOfferImageFormatsExceptTheirOwn() {
        let titles = OutputFormat.options(for: files("/a/photo.webp"), of: .image).map(\.title)
        #expect(titles == ["PNG", "JPEG", "HEIC", "AVIF", "TIFF", "GIF", "BMP"])
    }

    @Test func extensionAliasesCountAsTheSameFormat() {
        let options = OutputFormat.options(for: files("/a/photo.JPEG"), of: .image)
        #expect(!options.contains { $0.fileExtension == "jpg" })
    }

    @Test func mixedSourceFormatsKeepEveryTarget() {
        let options = OutputFormat.options(for: files("/a/1.png", "/a/2.jpg"), of: .image)
        #expect(options.count == OutputFormat.all.count { $0.kind == .image })
    }

    @Test(arguments: ["mov", "mp4", "mkv", "webm", "avi"])
    func videosOfferVideoFormats(pathExtension: String) {
        let options = OutputFormat.options(for: files("/a/clip.\(pathExtension)"), of: .video)
        #expect(!options.isEmpty)
        #expect(options.allSatisfy { $0.kind == .video && $0.fileExtension != pathExtension })
    }

    @Test func mixedSelectionOffersEachKindFromItsOwnFiles() {
        let selection = files("/a/photo.png", "/a/clip.mov", "/a/notes.txt", "/a/folder")
        let images = OutputFormat.options(for: selection, of: .image)
        let videos = OutputFormat.options(for: selection, of: .video)
        #expect(images.allSatisfy { $0.kind == .image } && !images.contains { $0.fileExtension == "png" })
        #expect(videos.allSatisfy { $0.kind == .video } && !videos.contains { $0.fileExtension == "mov" })
        #expect(!images.isEmpty && !videos.isEmpty)
    }

    @Test(arguments: MediaKind.allCases)
    func selectionsWithoutMediaOfferNothing(kind: MediaKind) {
        #expect(OutputFormat.options(for: files("/a/notes.txt", "/a/folder", "/a/drawing.svg"), of: kind).isEmpty)
        #expect(OutputFormat.options(for: [], of: kind).isEmpty)
    }
}
