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

/// Focus in the closed notch, as on iPhone. Right after a change it widens to
/// show the icon, the name and On or Off. Otherwise it is just the icon.
struct FocusActivity: View {
    @EnvironmentObject private var vm: DynamicIslandViewModel
    @ObservedObject private var manager = DoNotDisturbManager.shared

    private static let iconSize: CGFloat = 16
    private static let nameFont = NSFont.systemFont(ofSize: 13, weight: .semibold)

    private var alert: FocusAlert? { manager.focusAlert }

    private var mode: FocusModeType {
        FocusModeType.resolve(
            identifier: alert?.identifier ?? manager.currentFocusModeIdentifier,
            name: alert?.name ?? manager.currentFocusModeName
        )
    }

    private var height: CGFloat { vm.effectiveClosedNotchHeight }

    /// Both sides are equally wide, so the middle stays on the camera housing.
    private var sideWidth: CGFloat {
        guard let alert else { return max(height - 4, 28) }
        let nameWidth = (alert.name as NSString).size(withAttributes: [.font: Self.nameFont]).width
        return min(max(ceil(nameWidth) + Self.iconSize + 30, 84), 190)
    }

    var body: some View {
        HStack(spacing: 0) {
            HStack(spacing: 6) {
                mode.resolvedActiveIcon(usePrivateSymbol: true)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Self.iconSize, height: Self.iconSize)
                    .foregroundStyle(mode.accentColor)
                if let alert {
                    Text(alert.name)
                        .font(Font(Self.nameFont))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, alert == nil ? 0 : 8)
            .frame(width: sideWidth, alignment: alert == nil ? .center : .leading)

            Color.black
                .frame(width: vm.closedNotchSize.width)

            Group {
                if let alert {
                    Text(alert.isOn ? "On" : "Off")
                        .font(Font(Self.nameFont))
                        .foregroundStyle(alert.isOn ? mode.accentColor : .secondary)
                        .padding(.horizontal, 10)
                }
            }
            .frame(width: sideWidth, alignment: .trailing)
        }
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(alert.map { "\($0.name) \($0.isOn ? "on" : "off")" } ?? manager.currentFocusModeName))
    }
}
