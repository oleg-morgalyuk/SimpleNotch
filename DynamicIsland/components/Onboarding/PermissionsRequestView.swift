/*
 * Atoll (DynamicIsland)
 * Copyright (C) 2024-2026 Atoll Contributors
 *
 * Originally from boring.notch project
 * Modified and adapted for Atoll (DynamicIsland)
 * See NOTICE for details.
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

import SwiftUI
import EventKit

/// Explains each permission before asking for it. Every row is optional.
struct OnboardingPermissionsView: View {
    let requestCalendar: () async -> Void

    @ObservedObject private var accessibility = AccessibilityPermissionStore.shared
    @ObservedObject private var fullDiskAccess = FullDiskAccessPermissionStore.shared
    @State private var calendarStatus = EKEventStore.authorizationStatus(for: .event)

    var body: some View {
        VStack(spacing: 24) {

            OnboardingHeader(
                title: "Permissions",
                subtitle: "Each permission turns on one feature. Skip any you don't need and allow them later in System Settings."
            ) {
                OnboardingHeaderSymbol(systemName: "hand.raised.fill")
            }

            VStack(spacing: 0) {
                PermissionRow(
                    systemName: "accessibility",
                    tint: .blue,
                    title: "Accessibility",
                    detail: "Replaces the system volume, brightness, and keyboard HUDs with Simple Notch's own.",
                    state: accessibility.isAuthorized ? .allowed : .notDetermined,
                    onAllow: { accessibility.requestAuthorizationPrompt() },
                    onOpenSettings: { accessibility.openSystemSettings() }
                )
                Divider().padding(.leading, 58)
                PermissionRow(
                    systemName: "calendar",
                    tint: .red,
                    title: "Calendar",
                    detail: "Shows your upcoming events and reminders. Your data is never shared.",
                    state: calendarState,
                    onAllow: {
                        Task {
                            await requestCalendar()
                            refreshStatuses()
                        }
                    },
                    onOpenSettings: { openPrivacySettings("Privacy_Calendars") }
                )
                Divider().padding(.leading, 58)
                PermissionRow(
                    systemName: "internaldrive.fill",
                    tint: .gray,
                    title: "Full Disk Access",
                    detail: "Lets the notch show your Focus modes with the icons, colors and names you chose.",
                    state: fullDiskAccess.isAuthorized ? .allowed : .notDetermined,
                    onAllow: { fullDiskAccess.requestAccessPrompt() },
                    onOpenSettings: { fullDiskAccess.openSystemSettings() }
                )
            }
            .onboardingCardBackground()
            .frame(maxWidth: 480)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 40)
        .padding(.top, 28)
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            refreshStatuses()
        }
        // The system's permission sheet does not hand focus back to the app, so
        // an answer given there would not show until something else did.
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in
            refreshStatuses()
        }
    }

    private var calendarState: PermissionRow.State {
        if CalendarAccess.canRead(calendarStatus) { return .allowed }
        return CalendarAccess.canRequest(calendarStatus) ? .notDetermined : .denied
    }

    private func refreshStatuses() {
        calendarStatus = EKEventStore.authorizationStatus(for: .event)
        accessibility.refreshStatus()
        fullDiskAccess.refreshStatus()
    }

    private func openPrivacySettings(_ anchor: String) {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?\(anchor)") {
            NSWorkspace.shared.open(url)
        }
    }
}

private struct PermissionRow: View {
    enum State {
        case notDetermined
        case allowed
        case denied
    }

    let systemName: String
    let tint: Color
    let title: LocalizedStringKey
    let detail: LocalizedStringKey
    let state: State
    let onAllow: () -> Void
    let onOpenSettings: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            OnboardingSymbolTile(systemName: systemName, tint: tint, size: 32)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)

            Group {
                switch state {
                case .allowed:
                    Label("Allowed", systemImage: "checkmark.circle.fill")
                        .labelStyle(.titleAndIcon)
                        .foregroundStyle(.green)
                        .font(.subheadline.weight(.medium))
                case .notDetermined:
                    Button("Allow\u{2026}", action: onAllow)
                case .denied:
                    Button("Open Settings", action: onOpenSettings)
                }
            }
            .fixedSize()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
    }
}
