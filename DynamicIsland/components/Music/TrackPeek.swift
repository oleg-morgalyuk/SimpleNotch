/*
 * Simple Notch, a fork of Atoll (DynamicIsland)
 * Copyright (C) 2026 Simple Notch Contributors
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program. If not, see <https://www.gnu.org/licenses/>.
 */

import AppKit
import SwiftUI

/// Geometry and motion of the closed notch expanding on a track change.
///
/// The compact music activity itself grows: its artwork moves below the camera
/// housing and enlarges, and the title and artist appear beside it.
enum TrackPeek {
    static let artworkSize: CGFloat = 62
    static let artworkCornerRadius: CGFloat = 14
    /// Distance of the artwork from the leading edge of the activity.
    static let sideInset: CGFloat = 18
    static let topGap: CGFloat = 2
    static let bottomGap: CGFloat = 12
    static let textSpacing: CGFloat = 14
    static let minimumWidth: CGFloat = 360
    static let widthGrowth: CGFloat = 80
    /// Room the waveform takes at the trailing edge, level with the artwork.
    static let waveformSlotWidth: CGFloat = 34
    static let waveformScale: CGFloat = 1.5
    static let topCornerRadius: CGFloat = 10
    static let bottomCornerRadius: CGFloat = 26
    /// Choices, in seconds, for how long the notch stays expanded.
    static let durationOptions = [1, 2, 3, 4]

    static let extraHeight = topGap + artworkSize + bottomGap

    /// One animation for size, shape and artwork, so they move as one surface.
    static var animation: Animation {
        NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
            ? .easeOut(duration: 0.15)
            : .spring(response: 0.48, dampingFraction: 0.8)
    }
}

/// Title and artist shown beside the enlarged artwork.
struct TrackPeekTitles: View {
    @ObservedObject private var musicManager = MusicManager.shared
    let width: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            MarqueeText(
                .constant(musicManager.songTitle),
                font: .headline,
                nsFont: .headline,
                textColor: .white,
                minDuration: 1,
                frameWidth: width
            )
            Text(musicManager.artistName)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .frame(width: width, height: TrackPeek.artworkSize, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("\(musicManager.songTitle), \(musicManager.artistName)"))
    }
}
