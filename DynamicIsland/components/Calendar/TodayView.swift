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

import Defaults
import SwiftUI

/// What the open notch shows when nothing is playing: today's events, then
/// today's reminders as a to-do list, in one column.
struct TodayView: View {
    @EnvironmentObject private var vm: DynamicIslandViewModel
    @ObservedObject private var calendarManager = CalendarManager.shared
    @Default(.hideCompletedReminders) private var hideCompletedReminders
    @Default(.hideAllDayEvents) private var hideAllDayEvents
    @Environment(\.openURL) private var openURL
    @State private var scrollToken = UUID()

    /// All-day entries first, then by start time.
    private var items: [EventModel] {
        calendarManager.events
            .filter { Calendar.current.isDateInToday($0.start) || ($0.start < Date() && $0.end > Date()) }
            .sorted { ($0.isAllDay ? 0 : 1, $0.start) < ($1.isAllDay ? 0 : 1, $1.start) }
    }

    private var events: [EventModel] {
        items.filter { !$0.type.isReminder && !($0.isAllDay && hideAllDayEvents) }
    }

    private var reminders: [EventModel] {
        items.filter { item in
            guard case .reminder(let completed) = item.type else { return false }
            return !(completed && hideCompletedReminders)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(Date(), format: .dateTime.weekday(.wide).day().month(.wide))
                .font(.headline)

            if !calendarManager.hasCalendarAccess && !calendarManager.hasReminderAccess {
                accessButton("Allow access to Calendar and Reminders")
            } else if events.isEmpty && reminders.isEmpty {
                Text("Nothing planned for today")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                missingAccessButton
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 5) {
                        ForEach(events) { eventRow($0) }
                        ForEach(reminders) { reminderRow($0) }
                        missingAccessButton
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .scrollIndicators(.never)
            }
        }
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        // Scrolling the list must not count as the swipe that closes the notch.
        .onHover { vm.setScrollGestureSuppression($0, token: scrollToken) }
        .onDisappear { vm.setScrollGestureSuppression(false, token: scrollToken) }
        .task {
            await calendarManager.refreshAuthorizationIfChanged()
            await calendarManager.updateCurrentDate(Date())
        }
        // The notch can stay in memory over midnight, so reselect today on each open.
        .onChange(of: vm.notchState) { _, state in
            guard state == .open else { return }
            Task { await calendarManager.updateCurrentDate(Date()) }
        }
    }

    private func eventRow(_ event: EventModel) -> some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 1.5)
                .fill(Color(event.calendar.color))
                .frame(width: 3, height: 14)
                .frame(width: 14)
            title(of: event)
        }
        .opacity(event.isAllDay || event.eventStatus != .ended ? 1 : 0.45)
    }

    private func reminderRow(_ reminder: EventModel) -> some View {
        let completed = reminder.type == .reminder(completed: true)
        return HStack(spacing: 8) {
            Button {
                Task {
                    await calendarManager.setReminderCompleted(reminderID: reminder.id, completed: !completed)
                }
            } label: {
                Image(systemName: completed ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(Color(reminder.calendar.color))
                    .frame(width: 14, height: 14)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(completed ? "Mark as incomplete" : "Mark as complete")

            title(of: reminder)
        }
        .opacity(completed ? 0.45 : 1)
    }

    /// Title and time. Clicking opens the item in Calendar or Reminders.
    private func title(of item: EventModel) -> some View {
        Button {
            if let url = item.calendarAppURL() { openURL(url) }
        } label: {
            HStack(spacing: 8) {
                Text(item.title)
                    .font(.callout)
                    .lineLimit(1)
                Spacer(minLength: 8)
                if !item.isAllDay {
                    Text(item.start, style: .time)
                        .font(.caption)
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Offers whichever of the two permissions is still missing.
    @ViewBuilder
    private var missingAccessButton: some View {
        if !calendarManager.hasReminderAccess {
            accessButton("Allow access to Reminders")
        } else if !calendarManager.hasCalendarAccess {
            accessButton("Allow access to Calendar")
        }
    }

    private func accessButton(_ label: LocalizedStringKey) -> some View {
        Button(label) {
            Task { await requestMissingAccess() }
        }
        .controlSize(.small)
    }

    /// Asks macOS where it still can; otherwise opens the matching privacy pane.
    private func requestMissingAccess() async {
        if !calendarManager.hasCalendarAccess {
            await calendarManager.checkCalendarAuthorization()
        }
        if !calendarManager.hasReminderAccess {
            await calendarManager.checkReminderAuthorization()
        }
        let pane: String? = !calendarManager.hasReminderAccess ? "Privacy_Reminders"
            : !calendarManager.hasCalendarAccess ? "Privacy_Calendars"
            : nil
        if let pane, let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?\(pane)") {
            openURL(url)
        }
    }
}
