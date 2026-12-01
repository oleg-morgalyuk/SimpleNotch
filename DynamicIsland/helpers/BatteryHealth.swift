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

/// The battery's maximum capacity, the figure System Settings shows.
///
/// The public power source API only reports `Max Capacity` as 100, because it
/// is relative to the battery's current full charge. How worn the battery is
/// comes from `system_profiler`, which is what Settings reads.
enum BatteryHealth {
    /// Maximum capacity in percent, or `nil` when it cannot be read.
    static func maximumCapacityPercent() async -> Int? {
        await Task.detached(priority: .utility) { () -> Int? in
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/sbin/system_profiler")
            process.arguments = ["SPPowerDataType", "-json"]
            let output = Pipe()
            process.standardOutput = output
            process.standardError = FileHandle.nullDevice
            do { try process.run() } catch { return nil }
            let data = output.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()
            return parse(data)
        }.value
    }

    static func parse(_ data: Data) -> Int? {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let items = root["SPPowerDataType"] as? [[String: Any]]
        else { return nil }
        for item in items {
            guard let health = item["sppower_battery_health_info"] as? [String: Any],
                  let text = health["sppower_battery_health_maximum_capacity"] as? String,
                  let percent = Int(text.filter(\.isNumber)),
                  (1...100).contains(percent)
            else { continue }
            return percent
        }
        return nil
    }
}
