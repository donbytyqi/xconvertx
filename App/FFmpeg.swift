//
//  FFmpeg.swift
//  XConvertX
//
//  Created by Don Bytyqi on 30.11.26.
//

import Foundation

enum FFmpeg {
    static func convert(
        _ source: URL,
        to destination: URL,
        options: [String],
        progress: @escaping @Sendable (Double) -> Void
    ) async throws {
        guard let executable else { throw FFmpegError.missing }
        let stderr = Pipe()
        let process = Process()
        process.executableURL = executable
        process.arguments = ["-nostdin", "-hide_banner", "-nostats", "-progress", "pipe:2", "-y", "-i", source.path(percentEncoded: false)]
            + options + [destination.path(percentEncoded: false)]
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = FileHandle.nullDevice
        process.standardError = stderr
        // waitUntilExit() spins the calling thread's run loop and can hang on the cooperative pool.
        let exit = AsyncStream.makeStream(of: Never.self)
        process.terminationHandler = { _ in exit.continuation.finish() }
        try process.run()

        var parser = FFmpegProgress()
        try await withTaskCancellationHandler {
            for try await line in stderr.fileHandleForReading.bytes.lines {
                if let fraction = parser.consume(line) { progress(fraction) }
            }
            for await _ in exit.stream {}
        } onCancel: {
            process.terminate()
        }
        try Task.checkCancellation()
        guard process.terminationStatus == 0 else { throw FFmpegError.failed(parser.logTail.joined(separator: "\n")) }
    }

    private static let executable: URL? = {
        let candidates = [Bundle.main.url(forAuxiliaryExecutable: "ffmpeg")]
            + ["/opt/homebrew/bin/ffmpeg", "/usr/local/bin/ffmpeg"].map { URL(filePath: $0) }
        return candidates.compactMap(\.self).first { FileManager.default.isExecutableFile(atPath: $0.path(percentEncoded: false)) }
    }()
}
