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

/// A picture of the notch for reporting how it looks.
///
/// The app draws its own window into an image, which needs no Screen Recording
/// permission. The camera housing and anything behind the notch are not in it.
@MainActor
enum NotchSnapshot {
    static let directory = AppDataDirectory.url.appendingPathComponent("Screenshots", isDirectory: true)
    private static let keptFiles = 20

    /// Saves the notch as a PNG, copies it to the clipboard and returns the file.
    @discardableResult
    static func capture(for viewModel: DynamicIslandViewModel) -> URL? {
        let window = NSApp.windows
            .compactMap { $0 as? DynamicIslandWindow }
            .first { $0.notchViewModel === viewModel }
        guard let view = window?.contentView,
              let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds)
        else { return nil }
        view.cacheDisplay(in: view.bounds, to: rep)

        guard let image = rep.cgImage, let framed = framed(image),
              let png = NSBitmapImageRep(cgImage: framed).representation(using: .png, properties: [:])
        else { return nil }

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd-HHmmss"
        let url = directory.appendingPathComponent("notch-\(formatter.string(from: Date())).png")
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try png.write(to: url)
        } catch {
            Logger.log("Could not save the notch screenshot: \(error)", category: .error)
            return nil
        }
        prune()

        NSPasteboard.general.clearContents()
        NSPasteboard.general.setData(png, forType: .png)
        return url
    }

    /// Crops to what is drawn and puts it on gray, so the black shape has an edge.
    private static func framed(_ image: CGImage) -> CGImage? {
        let width = image.width, height = image.height
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        let space = CGColorSpaceCreateDeviceRGB()
        let info = CGImageAlphaInfo.premultipliedLast.rawValue
        let drawn: Bool = pixels.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(data: buffer.baseAddress, width: width, height: height,
                                          bitsPerComponent: 8, bytesPerRow: width * 4,
                                          space: space, bitmapInfo: info)
            else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard drawn else { return nil }

        var minX = width, minY = height, maxX = -1, maxY = -1
        for y in 0..<height {
            for x in 0..<width where pixels[(y * width + x) * 4 + 3] > 200 {
                minX = min(minX, x); maxX = max(maxX, x)
                minY = min(minY, y); maxY = max(maxY, y)
            }
        }
        guard maxX >= minX,
              let cropped = image.cropping(to: CGRect(x: minX, y: minY, width: maxX - minX + 1, height: maxY - minY + 1))
        else { return nil }

        let margin = 16
        let size = (width: cropped.width + margin * 2, height: cropped.height + margin)
        guard let canvas = CGContext(data: nil, width: size.width, height: size.height,
                                     bitsPerComponent: 8, bytesPerRow: 0, space: space, bitmapInfo: info)
        else { return nil }
        canvas.setFillColor(CGColor(gray: 0.55, alpha: 1))
        canvas.fill(CGRect(x: 0, y: 0, width: size.width, height: size.height))
        // The notch hangs from the top edge, so there is no margin above it.
        canvas.draw(cropped, in: CGRect(x: margin, y: margin, width: cropped.width, height: cropped.height))
        return canvas.makeImage()
    }

    private static func prune() {
        let files = (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? []
        for old in files.filter({ $0.pathExtension == "png" })
            .sorted(by: { $0.lastPathComponent > $1.lastPathComponent })
            .dropFirst(keptFiles) {
            try? FileManager.default.removeItem(at: old)
        }
    }
}
