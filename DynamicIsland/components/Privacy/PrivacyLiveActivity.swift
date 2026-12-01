/*
 * Atoll (DynamicIsland)
 * Copyright (C) 2024-2026 Atoll Contributors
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
import Defaults

struct PrivacyLiveActivity: View {
    @EnvironmentObject var vm: DynamicIslandViewModel
    @ObservedObject var privacyManager = PrivacyIndicatorManager.shared
    @ObservedObject var recordingManager = ScreenRecordingManager.shared
    @ObservedObject var focusManager = DoNotDisturbManager.shared
    @Default(.enableDoNotDisturbDetection) private var enableFocusDetection
    @Default(.showDoNotDisturbIndicator) private var showFocusIndicator
    @State private var isHovering: Bool = false
    @State private var gestureProgress: CGFloat = 0
    @State private var isExpanded: Bool = false
    
    // Calculate if both camera and mic are active
    private var bothIndicatorsActive: Bool {
        privacyManager.indicatorLayout.showsCameraIndicator && 
        privacyManager.indicatorLayout.showsMicrophoneIndicator
    }
    
    /// The Focus icon stays visible while the camera or microphone is in use.
    private var showsFocus: Bool {
        enableFocusDetection && showFocusIndicator && focusManager.isDoNotDisturbActive
    }

    private var leftItemCount: Int {
        (showsFocus ? 1 : 0) + ((recordingManager.isRecording || bothIndicatorsActive) ? 1 : 0)
    }

    private var rightItemCount: Int {
        bothIndicatorsActive && recordingManager.isRecording ? 2 : 1
    }

    /// Both wings share one width so the middle stays on the camera housing.
    private var wingWidth: CGFloat {
        guard isExpanded else { return 0 }
        let one = max(0, vm.effectiveClosedNotchHeight - (isHovering ? 0 : 12) + gestureProgress / 2 + 20)
        // Extra room on the left keeps the Focus icon off the camera housing.
        return one + CGFloat(max(leftItemCount, rightItemCount) - 1) * 26 + (showsFocus ? 6 : 0)
    }

    var body: some View {
        HStack(spacing: 0) {
            // Left side - Recording pulsator OR microphone (if both indicators active without recording)
            Color.clear
                .background {
                    if isExpanded {
                        HStack(spacing: 6) {
                            if showsFocus {
                                FocusGlyph(size: 16)
                                    .frame(width: 24, height: 24)
                            }
                            if recordingManager.isRecording {
                                // Recording pulsator
                                ZStack {
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(Color.red.opacity(0.15))
                                    
                                    Circle()
                                        .fill(Color.red)
                                        .frame(width: 10, height: 10)
                                        .modifier(PulsingModifier())
                                }
                                .frame(width: vm.effectiveClosedNotchHeight - 12, height: vm.effectiveClosedNotchHeight - 12)
                            } else if bothIndicatorsActive {
                                // Microphone on left when both active and no recording
                                PrivacyIcon(type: .microphone)
                            }
                        }
                        .padding(.leading, 2)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                    }
                }
                .frame(width: wingWidth, height: vm.effectiveClosedNotchHeight - (isHovering ? 0 : 12))
            
            // Center - Black fill
            Rectangle()
                .fill(.black)
                .frame(width: vm.closedNotchSize.width + (isHovering ? 8 : 0))
            
            // Right side - Privacy indicators
            Color.clear
                .background {
                    if isExpanded {
                        HStack(spacing: 4) {
                            // When both active without recording: only camera on right (mic is on left)
                            // When recording + both: show both on right
                            // When only one active: show that one
                            
                            if bothIndicatorsActive && recordingManager.isRecording {
                                // Both indicators on right when recording
                                PrivacyIcon(type: .microphone)
                                PrivacyIcon(type: .camera)
                            } else if bothIndicatorsActive {
                                // Only camera on right when both active (mic is on left)
                                PrivacyIcon(type: .camera)
                            } else {
                                // Single indicator
                                if privacyManager.indicatorLayout.showsMicrophoneIndicator {
                                    PrivacyIcon(type: .microphone)
                                }
                                if privacyManager.indicatorLayout.showsCameraIndicator {
                                    PrivacyIcon(type: .camera)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
                    }
                }
                .frame(width: wingWidth, height: vm.effectiveClosedNotchHeight - (isHovering ? 0 : 12))
        }
        .frame(height: vm.effectiveClosedNotchHeight + (isHovering ? 8 : 0))
        .onAppear {
            withAnimation(.smooth(duration: 0.4)) {
                isExpanded = true
            }
        }
        .onChange(of: privacyManager.hasAnyIndicator) { _, newValue in
            if !newValue {
                withAnimation(.smooth(duration: 0.4)) {
                    isExpanded = false
                }
            } else {
                withAnimation(.smooth(duration: 0.4)) {
                    isExpanded = true
                }
            }
        }
    }
}

// Individual privacy icon component
struct PrivacyIcon: View {
    let type: PrivacyIndicatorType

    // Color based on type: camera = #26CC41, mic = #FF9402
    private var iconColor: Color {
        type == .camera ? Color(red: 0.152, green: 0.804, blue: 0.256) : Color(red: 1.000, green: 0.584, blue: 0.010)
    }
    
    var body: some View {
        // Simple icon without blur/glow effects
        Image(systemName: type.icon)
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(iconColor)
            .frame(width: 24, height: 24)
            .scaleEffect(1.0)
            .opacity(1.0)
    }
}
