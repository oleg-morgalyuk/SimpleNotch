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

/// The icon and color of a Focus as its owner set them in System Settings. Without
/// Full Disk Access those cannot be read, so Apple's defaults stand in.
struct FocusLook {
    let icon: Image
    let color: Color

    init(identifier: String, name: String) {
        let mode = FocusModeType.resolve(identifier: identifier, name: name)
        if let chosen = FocusMetadataReader.shared.appearance(for: name, identifier: identifier) {
            // Some of Apple's symbols are private; fall back to the default icon for those.
            let isPublic = NSImage(systemSymbolName: chosen.symbolName, accessibilityDescription: nil) != nil
            icon = isPublic
                ? Image(systemName: chosen.symbolName)
                : (Image(internalSystemName: chosen.symbolName) ?? mode.resolvedActiveIcon(usePrivateSymbol: true))
            color = chosen.color
        } else {
            icon = mode.resolvedActiveIcon(usePrivateSymbol: true)
            color = mode.accentColor
        }
    }
}

/// The icon of the Focus that is on, drawn at a fixed size.
struct FocusGlyph: View {
    @ObservedObject private var manager = DoNotDisturbManager.shared
    var size: CGFloat = 16

    var body: some View {
        let look = FocusLook(identifier: manager.currentFocusModeIdentifier, name: manager.currentFocusModeName)
        look.icon
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .foregroundStyle(look.color)
            .accessibilityLabel(Text(manager.currentFocusModeName))
    }
}

/// Focus in the closed notch, as on iPhone. Right after a change it widens to
/// show the icon, the name and On or Off. Otherwise it is just the icon.
struct FocusActivity: View {
    @EnvironmentObject private var vm: DynamicIslandViewModel
    @ObservedObject private var manager = DoNotDisturbManager.shared

    private static let iconSize: CGFloat = 16
    /// Just the icon, set well away from the camera housing. Its corners curve
    /// into the menu bar and the real notch can be a few points wider than the
    /// size macOS reports, so the icon keeps a gap of about 23 points.
    private static let idleSideWidth: CGFloat = 44
    private static let idleIconInset: CGFloat = 5
    private static let nameFont = NSFont.systemFont(ofSize: 13, weight: .semibold)

    private var alert: FocusAlert? { manager.focusAlert }

    private var look: FocusLook {
        FocusLook(
            identifier: alert?.identifier ?? manager.currentFocusModeIdentifier,
            name: alert?.name ?? manager.currentFocusModeName
        )
    }

    private var height: CGFloat { vm.effectiveClosedNotchHeight }

    /// Both sides are equally wide, so the middle stays on the camera housing.
    private var sideWidth: CGFloat {
        guard let alert else { return Self.idleSideWidth }
        let nameWidth = (alert.name as NSString).size(withAttributes: [.font: Self.nameFont]).width
        return min(max(ceil(nameWidth) + Self.iconSize + 30, 84), 190)
    }

    var body: some View {
        HStack(spacing: 0) {
            HStack(spacing: 6) {
                look.icon
                    .resizable()
                    .scaledToFit()
                    .frame(width: Self.iconSize, height: Self.iconSize)
                    .foregroundStyle(look.color)
                if let alert {
                    Text(alert.name)
                        .font(Font(Self.nameFont))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                }
            }
            .padding(.leading, alert == nil ? Self.idleIconInset : 8)
            .frame(width: sideWidth, alignment: .leading)

            Color.black
                .frame(width: vm.closedNotchSize.width)

            Group {
                if let alert {
                    Text(alert.isOn ? "On" : "Off")
                        .font(Font(Self.nameFont))
                        .foregroundStyle(alert.isOn ? look.color : .secondary)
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
