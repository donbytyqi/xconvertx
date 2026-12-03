//
//  ConversionRequestTests.swift
//  XConvertXTests
//
//  Created by Don Bytyqi on 2.12.26.
//

import Foundation
import Testing

struct ConversionRequestTests {
    private func format(_ fileExtension: String, _ kind: MediaKind) throws -> OutputFormat {
        try #require(OutputFormat.all.first { $0.fileExtension == fileExtension && $0.kind == kind })
    }

    @Test func survivesTheURLRoundTrip() throws {
        let files = [URL(filePath: "/tmp/héllo wörld & co.gif"), URL(filePath: "/tmp/b=1?.png")]
        let request = try #require(ConversionRequest(files: files, format: try format("gif", .image)))
        #expect(request.files == files)
        #expect(ConversionRequest(url: try #require(request.url)) == request)
    }

    @Test(arguments: [(MediaKind.image, ["a.png", "c.jpg"]), (.video, ["b.mov", "d.mkv"])])
    func mixedSelectionKeepsOnlyFilesOfTheFormatKind(kind: MediaKind, expected: [String]) throws {
        let selection = ["a.png", "b.mov", "c.jpg", "d.mkv", "notes.txt"].map { URL(filePath: "/tmp/\($0)") }
        let request = try #require(ConversionRequest(files: selection, format: try format("gif", kind)))
        #expect(request.files.map(\.lastPathComponent) == expected)
        #expect(ConversionRequest(url: try #require(request.url))?.format.kind == kind)
    }

    @Test func selectionWithoutMatchingFilesMakesNoRequest() throws {
        #expect(ConversionRequest(files: [URL(filePath: "/tmp/a.png")], format: try format("mp4", .video)) == nil)
    }

    @Test(arguments: [
        "other://convert?kind=image&to=png&file=/tmp/a.jpg",
        "xconvertx://convert?kind=image&to=mp4&file=/tmp/a.jpg",
        "xconvertx://convert?kind=video&to=mp4&file=/tmp/a.jpg",
        "xconvertx://convert?kind=image&to=png",
        "xconvertx://convert?to=png&file=/tmp/a.jpg",
        "xconvertx://convert?kind=image&file=/tmp/a.jpg",
    ])
    func rejectsInvalidURLs(string: String) throws {
        #expect(ConversionRequest(url: try #require(URL(string: string))) == nil)
    }
}
