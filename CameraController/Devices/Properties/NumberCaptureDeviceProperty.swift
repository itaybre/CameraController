//
//  IntCaptureDeviceProperty.swift
//  CameraController
//
//  Created by Itay Brenner on 7/24/20.
//  Copyright © 2020 Itaysoft. All rights reserved.
//

import Foundation
import Combine
import UVC

protocol SliderCapableProperty {
    var sliderValue: Float { get set }
    var isCapable: Bool { get }
    var minimum: Float { get }
    var maximum: Float { get }
    var resolution: Float { get }
    var defaultValue: Float { get }
}

final class NumberCaptureDeviceProperty: SliderCapableProperty, ObservableObject {
    private let control: UVCIntControl

    @Published private var internalValue: Float

    var sliderValue: Float {
        get {
            return Float(control.current)
        }
        set {
            if sliderValue != newValue {
                internalValue = newValue
                Task {
                    control.current = Int(newValue)
                }
            }
        }
    }

    let isCapable: Bool
    let minimum: Float
    var maximum: Float
    let resolution: Float
    let defaultValue: Float

    init(_ control: UVCIntControl) {
        self.control = control
        isCapable = control.isCapable
        internalValue = Float(control.defaultValue)
        minimum = Float(control.minimum)
        maximum = Float(control.maximum)
        resolution = Float(control.resolution)
        defaultValue = Float(control.defaultValue)
        sliderValue = Float(control.current)
    }

    func reset() {
        control.current = control.defaultValue
    }

    /// Writes the value even if it matches the cached one, which can be stale after the camera
    /// was in auto mode. With `confirm`, reads the value back and retries for a short time,
    /// because a camera can ignore a write that arrives right after auto mode is turned off.
    func apply(_ value: Float, confirm: Bool = true) async {
        let target = Int(value)
        for attempt in 0..<(confirm ? 6 : 1) {
            if attempt > 0 {
                try? await Task.sleep(nanoseconds: 150_000_000)
            }
            control.current = target
            if control.getCurrent() == target {
                break
            }
        }
        await MainActor.run {
            internalValue = value
        }
    }

    func update() {
        let newValue = control.getCurrent()
        sliderValue = Float(newValue)
    }

    func write() {
        sliderValue = Float(control.current)
    }
}
