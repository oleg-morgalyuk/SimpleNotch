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

/// Where Simple Notch keeps its own files.
///
/// Atoll stores some of these in `~/Documents` and in a `DynamicIsland` folder.
/// The fork must not use either, so it never touches an installed Atoll's data.
enum AppDataDirectory {
    static let url: URL = FileManager.default
        .urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        .appendingPathComponent("SimpleNotch", isDirectory: true)
}
