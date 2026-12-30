//
//  ProfileRow.swift
//  CameraController
//
//  Created by Itay Brenner on 12/8/23.
//  Copyright © 2023 Itaysoft. All rights reserved.
//

import SwiftUI

enum ProfileType {
    case defaultProfile
    case custom(Profile)
}

struct ProfileRow: View {
    var name: String
    var profile: ProfileType
    @State private var showIcons = false
    @State private var confirmUpdate = false

    var body: some View {
        SectionView {
            HStack {
                Text(name)
                    .fontWeight(.bold)
                Spacer()

                if showIcons {
                    Button {
                        applyProfile()
                    } label: {
                        Image(systemName: "checkmark")
                    }

                    if case .custom = profile {
                        Button {
                            confirmUpdate = true
                        } label: {
                            Image(systemName: "square.and.arrow.down")
                        }
                        .disabled(DevicesManager.shared.selectedDevice?.controller == nil)
                        .help("Update Profile")
                        .accessibilityLabel("Update Profile")

                        Button {
                            deleteProfile()
                        } label: {
                            Image(systemName: "trash")
                        }
                    }
                } else {
                    Button("") {}
                        .hidden()
                }
            }
        }
        .alert("Update Profile", isPresented: $confirmUpdate) {
            Button("Update", action: updateProfile)
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Replace the settings in “\(name)” with the current camera settings?")
        }
        .onHover { isHovering in
            showIcons = isHovering
        }
    }

    private func applyProfile() {
        guard let device = DevicesManager.shared.selectedDevice else {
            return
        }

        switch profile {
        case .defaultProfile:
            device.controller?.resetDefault()
        case .custom(let profile):
            if let settings = ProfileManager.shared.settings(for: profile) {
                device.controller?.set(settings)
            }
        }
    }

    private func updateProfile() {
        guard case let .custom(profile) = profile,
              let controller = DevicesManager.shared.selectedDevice?.controller else {
            return
        }
        ProfileManager.shared.updateProfile(profile, controller.getSettings())
    }

    private func deleteProfile() {
        guard case let .custom(profile) = profile else {
            return
        }
        withAnimation {
            ProfileManager.shared.deleteProfile(profile)
        }
    }
}
