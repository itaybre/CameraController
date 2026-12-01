//
//  DeviceController.swift
//  CameraController
//
//  Created by Itay Brenner on 7/23/20.
//  Copyright © 2020 Itaysoft. All rights reserved.
//

import Foundation
import Combine
import UVC

final class DeviceController: ObservableObject {
    // Exposure
    lazy var exposureMode = BitmapCaptureDeviceProperty(properties.exposureMode)
    lazy var exposureTime = NumberCaptureDeviceProperty(properties.exposureTime)
    lazy var gain = NumberCaptureDeviceProperty(properties.gain)

    // Image
    lazy var brightness = NumberCaptureDeviceProperty(properties.brightness)
    lazy var contrast = NumberCaptureDeviceProperty(properties.contrast)
    lazy var saturation = NumberCaptureDeviceProperty(properties.saturation)
    lazy var sharpness = NumberCaptureDeviceProperty(properties.sharpness)
    lazy var hue = NumberCaptureDeviceProperty(properties.hue)
    lazy var hueAuto = BoolCaptureDeviceProperty(properties.hueAuto)

    // WhiteBalance
    lazy var whiteBalanceAuto = BoolCaptureDeviceProperty(properties.whiteBalanceAuto)
    lazy var whiteBalance = NumberCaptureDeviceProperty(properties.whiteBalance)

    // PowerLine
    lazy var powerLineFrequency = NumberCaptureDeviceProperty(properties.powerLineFrequency)

    // Backlight Compensation
    lazy var backlightCompensation = NumberCaptureDeviceProperty(properties.backlightCompensation)

    // Orientation
    lazy var zoomAbsolute = NumberCaptureDeviceProperty(properties.zoomAbsolute)
    lazy var panTiltAbsolute = MultipleCaptureDeviceProperty(properties.panTiltAbsolute)
    lazy var rollAbsolute = NumberCaptureDeviceProperty(properties.rollAbsolute)

    // Focus
    lazy var focusAuto = BoolCaptureDeviceProperty(properties.focusAuto)
    lazy var focusAbsolute = NumberCaptureDeviceProperty(properties.focusAbsolute)

    private let properties: UVCDeviceProperties

    init?(properties: UVCDeviceProperties?) {
        guard let properties = properties else {
            return nil
        }
        self.properties = properties
    }

    func writeValues() {
        exposureMode.write()
        exposureTime.write()
        gain.write()
        brightness.write()
        contrast.write()
        saturation.write()
        sharpness.write()
        whiteBalanceAuto.write()
        whiteBalance.write()
        powerLineFrequency.write()
        backlightCompensation.write()
        zoomAbsolute.write()
        panTiltAbsolute.write()
        focusAuto.write()
        focusAbsolute.write()
    }

    func getSettings() -> DeviceSettings {
        return DeviceSettings(exposureMode: self.exposureMode.selected.rawValue,
                              exposureTime: self.exposureTime.sliderValue,
                              gain: self.gain.sliderValue,
                              brightness: self.brightness.sliderValue,
                              contrast: self.contrast.sliderValue,
                              saturation: self.saturation.sliderValue,
                              sharpness: self.sharpness.sliderValue,
                              whiteBalanceAuto: self.whiteBalanceAuto.isEnabled,
                              whiteBalance: self.whiteBalance.sliderValue,
                              powerline: self.powerLineFrequency.sliderValue,
                              backlightCompensation: self.backlightCompensation.sliderValue,
                              zoom: self.zoomAbsolute.sliderValue,
                              pan: self.panTiltAbsolute.sliderValue1,
                              tilt: self.panTiltAbsolute.sliderValue2,
                              focusAuto: self.focusAuto.isEnabled,
                              focus: self.focusAbsolute.sliderValue)
    }

    /// Applies a profile. Values are written one after another on a single task: each auto mode
    /// is set before the value it controls, and that value is only confirmed when it is manual.
    func set(_ deviceSettings: DeviceSettings) {
        let mode = UVCBitmapControl.BitmapValue(rawValue: deviceSettings.exposureMode) ?? .auto
        let manualExposure = mode == .manual || mode == .shutterPriority

        Task {
            await exposureMode.apply(mode)
            await exposureTime.apply(deviceSettings.exposureTime, confirm: manualExposure)
            await gain.apply(deviceSettings.gain)
            await brightness.apply(deviceSettings.brightness)
            await contrast.apply(deviceSettings.contrast)
            await saturation.apply(deviceSettings.saturation)
            await sharpness.apply(deviceSettings.sharpness)
            await whiteBalanceAuto.apply(deviceSettings.whiteBalanceAuto)
            await whiteBalance.apply(deviceSettings.whiteBalance, confirm: !deviceSettings.whiteBalanceAuto)
            await powerLineFrequency.apply(deviceSettings.powerline)
            await backlightCompensation.apply(deviceSettings.backlightCompensation)
            await zoomAbsolute.apply(deviceSettings.zoom)
            await panTiltAbsolute.apply(deviceSettings.pan, deviceSettings.tilt)
            await focusAuto.apply(deviceSettings.focusAuto)
            await focusAbsolute.apply(deviceSettings.focus, confirm: !deviceSettings.focusAuto)
        }
    }

    func resetDefault() {
        self.exposureMode.reset()
        self.exposureTime.reset()
        self.gain.reset()
        self.brightness.reset()
        self.contrast.reset()
        self.saturation.reset()
        self.sharpness.reset()
        self.whiteBalanceAuto.reset()
        self.whiteBalance.reset()
        self.powerLineFrequency.reset()
        self.backlightCompensation.reset()
        self.zoomAbsolute.reset()
        self.panTiltAbsolute.reset()
        self.panTiltAbsolute.reset()
        self.focusAuto.reset()
        self.focusAbsolute.reset()
    }
}
