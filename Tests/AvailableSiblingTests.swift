//
//  AvailableSiblingTests.swift
//  XConvertXTests
//
//  Created by Don Bytyqi on 3.12.26.
//

import Foundation
import Testing

struct AvailableSiblingTests {
    @Test func skipsNamesOnDiskAndClaimedNames() throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let source = directory.appending(path: "my.photo.webp")

        let first = source.availableSibling(pathExtension: "png")
        #expect(first.lastPathComponent == "my.photo.png")

        try Data().write(to: first)
        let second = source.availableSibling(pathExtension: "png")
        #expect(second.lastPathComponent == "my.photo 2.png")
        #expect(source.availableSibling(pathExtension: "png", excluding: [second]).lastPathComponent == "my.photo 3.png")
    }
}
