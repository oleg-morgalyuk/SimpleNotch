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

/// In-app updates stay off until this fork publishes its own Sparkle feed.
///
/// They turn on once `Info.plist` has both `SUFeedURL` and `SUPublicEDKey`.
/// Those must be this fork's own feed and key: with Atoll's, an update would
/// replace Simple Notch with Atoll.
enum AppUpdates {
    static let isConfigured: Bool = ["SUFeedURL", "SUPublicEDKey"].allSatisfy { key in
        let value = Bundle.main.object(forInfoDictionaryKey: key) as? String
        return !(value ?? "").isEmpty
    }
}
