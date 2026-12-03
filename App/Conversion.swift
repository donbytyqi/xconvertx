//
//  Conversion.swift
//  XConvertX
//
//  Created by Don Bytyqi on 29.11.26.
//

import Foundation
import UniformTypeIdentifiers

struct Conversion: Sendable {
    let source: URL
    let destination: URL
    let format: OutputFormat

    @concurrent
    func run(progress: @escaping @Sendable (Double) -> Void) async throws {
        do {
            if format.kind == .image, let type = UTType(filenameExtension: format.fileExtension), ImageConverter.canWrite(type) {
                try ImageConverter.convert(source, to: destination, as: type)
            } else {
                try await FFmpeg.convert(source, to: destination, options: ffmpegOptions, progress: progress)
            }
        } catch {
            try? FileManager.default.removeItem(at: destination)
            throw error
        }
    }

    private var ffmpegOptions: [String] {
        guard format.kind == .video else { return [] }
        return switch format.fileExtension {
        case "webm":
            ["-c:v", "libvpx-vp9", "-crf", "32", "-b:v", "0", "-row-mt", "1", "-cpu-used", "4", "-c:a", "libopus"]
        case "avi":
            ["-c:v", "mpeg4", "-q:v", "4", "-c:a", "libmp3lame", "-q:a", "3"]
        case "gif":
            // Per-frame palettes keep ffmpeg streaming, so progress advances instead of jumping at the end.
            ["-an", "-vf", "fps=12,scale='min(640,iw)':-1:flags=lanczos,split[a][b];[a]palettegen=stats_mode=single[p];[b][p]paletteuse=new=1"]
        default:
            ["-c:v", "h264_videotoolbox", "-q:v", "65", "-c:a", "aac"]
        }
    }
}
