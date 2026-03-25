import Foundation
import SwiftUI
import IOKit.hid
import Combine

class HingeMonitor: ObservableObject {
    @Published var currentAngle: Int = 0
    @Published var currentVolume: Int = 0
    @Published var isRunning: Bool = false
    
    private var hidManager: IOHIDManager?
    
    // Starts listening to the sensor
    func start() {
        if isRunning { return }
        
        // 1. Create the HID Manager
        hidManager = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(kIOHIDOptionsTypeNone))
        guard let manager = hidManager else {
            print("Failed to create HID Manager. Did you disable the App Sandbox?")
            return
        }
        
        // 2. Tell it to look for the Lid Angle Sensor
        let deviceMatch = [
            kIOHIDDeviceUsagePageKey as String: 0x0020, // Sensor Page
            kIOHIDDeviceUsageKey as String: 0x008A      // Orientation Usage
        ] as CFDictionary
        
        IOHIDManagerSetDeviceMatching(manager, deviceMatch)
        
        // 3. Set up the callback (This connects the hardware event to our Swift function)
        let context = Unmanaged.passUnretained(self).toOpaque()
        
        let callback: IOHIDValueCallback = { context, result, sender, value in
            guard let context = context else { return }
            let mySelf = Unmanaged<HingeMonitor>.fromOpaque(context).takeUnretainedValue()
            
            // Get the raw integer from the sensor
            let rawValue = IOHIDValueGetIntegerValue(value)
            
            // Push updates to the main thread so the UI can update safely
            DispatchQueue.main.async {
                mySelf.processSensorData(rawValue: rawValue)
            }
        }
        
        IOHIDManagerRegisterInputValueCallback(manager, callback, context)
        IOHIDManagerScheduleWithRunLoop(manager, CFRunLoopGetMain(), CFRunLoopMode.defaultMode.rawValue)
        
        // 4. Open the connection
        let result = IOHIDManagerOpen(manager, IOOptionBits(kIOHIDOptionsTypeNone))
        if result == kIOReturnSuccess {
            isRunning = true
            print("Successfully connected to the hinge sensor!")
        } else {
            print("Failed to open HID Manager. Error code: \(result)")
        }
    }
    
    // Stops listening to the sensor
    func stop() {
        guard let manager = hidManager, isRunning else { return }
        IOHIDManagerUnscheduleFromRunLoop(manager, CFRunLoopGetMain(), CFRunLoopMode.defaultMode.rawValue)
        IOHIDManagerClose(manager, IOOptionBits(kIOHIDOptionsTypeNone))
        isRunning = false
    }
    
    // Calculates the volume based on the angle
        private func processSensorData(rawValue: Int) {
            let angle = rawValue
            self.currentAngle = angle
            
            // Map the angle (0 to 126 degrees) to volume (0 to 100%)
            var newVolume = 0
            
            if angle <= 0 {
                newVolume = 0
            } else if angle >= 126 {
                newVolume = 100
            } else {
                // Calculate the percentage: (current angle / max angle) * 100
                newVolume = Int((Double(angle) / 126.0) * 100.0)
            }
            
            // Only change system volume if it actually changed to save processing power
            if newVolume != self.currentVolume {
                self.currentVolume = newVolume
                setSystemVolume(to: newVolume)
            }
        }
    
    // Changes the actual Mac system volume
    private func setSystemVolume(to percentage: Int) {
            let safeVolume = max(0, min(percentage, 100))
            let script = "set volume output volume \(safeVolume)"
            
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
            process.arguments = ["-e", script]
            
            do {
                try process.run()
            } catch {
                print("Process Error: Failed to change volume - \(error)")
            }
        }
}
