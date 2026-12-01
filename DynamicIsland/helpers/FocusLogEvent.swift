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

import Foundation

/// A Focus turning on or off, read from a `duetexpertd` log line such as
/// `BMUserFocusModeComputed with mode: <UUID>, starting: 1, …,
/// semanticModeIdentifier: com.apple.focus.work`.
///
/// This is undocumented macOS logging, so it can change with a system update.
struct FocusLogEvent: Equatable {
    let identifier: String
    let isStarting: Bool

    static func parse(_ line: String) -> FocusLogEvent? {
        guard let flag = value(after: "starting: ", in: line), flag == "0" || flag == "1",
              let identifier = value(after: "semanticModeIdentifier: ", in: line),
              identifier.hasPrefix("com.apple.")
        else { return nil }
        return FocusLogEvent(identifier: identifier, isStarting: flag == "1")
    }

    private static func value(after key: String, in line: String) -> String? {
        guard let range = line.range(of: key) else { return nil }
        let value = line[range.upperBound...].prefix { $0 != "," && !$0.isWhitespace }
        return value.isEmpty ? nil : String(value)
    }
}
