//
//  ConversionProgressView.swift
//  XConvertX
//
//  Created by Don Bytyqi on 2.12.26.
//

import SwiftUI

struct ConversionProgressView: View {
    let queue: ConversionQueue

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(queue.title)
                    Spacer()
                    Text(queue.fraction, format: .percent.precision(.fractionLength(0)))
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
                ProgressView(value: queue.fraction)
                HStack {
                    Text(queue.currentFile)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Spacer()
                    if queue.total > 1 {
                        Text("\(queue.position) of \(queue.total)")
                            .monospacedDigit()
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            Button("Cancel", systemImage: "xmark.circle.fill", action: queue.cancel)
                .labelStyle(.iconOnly)
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .frame(width: 300)
    }
}
