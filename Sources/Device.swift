import Foundation
import IOKit.hid

struct Device {
    let mouse: IOHIDDevice?
    let control: IOHIDDevice?
    let ids: [Int]
    let interval: Int

    init() {
        let manager = IOHIDManagerCreate(nil, 0)
        let match = ["VendorID": 0x30fa, "ProductID": 0x1440]
        IOHIDManagerSetDeviceMatching(manager, match as CFDictionary)
        let devices = IOHIDManagerCopyDevices(manager) as? Set<IOHIDDevice> ?? []
        func value(_ d: IOHIDDevice, _ key: String) -> Int {
            (IOHIDDeviceGetProperty(d, key as CFString) as? NSNumber)?.intValue ?? -1
        }
        let mice = devices.filter { value($0, "PrimaryUsage") == 2 }
        guard mice.count == 1, let pointer = mice.first else {
            mouse = nil; control = nil; ids = []; interval = 0
            return
        }
        mouse = pointer
        interval = value(pointer, "ReportInterval")
        // Reading the descriptor works even when macOS withholds input elements.
        let buttonField = Data([5,9,25,1,41,5,21,0,37,1,149,5,117,1,129,2])
        let descriptor = IOHIDDeviceGetProperty(pointer, "ReportDescriptor" as CFString) as? Data
        let standard = descriptor?.range(of: buttonField) != nil
        ids = standard ? Array(1...5) : []
        let location = value(pointer, "LocationID")
        let matches = devices.filter { d in
            guard standard, location > 0, value(d, "LocationID") == location,
                  value(d, "MaxFeatureReportSize") == 8, value(d, "PrimaryUsage") == 6,
                  let data = IOHIDDeviceGetProperty(d, "ReportDescriptor" as CFString) as? Data else { return false }
            // Vendor usage page FF01, feature report 7, seven payload bytes.
            return data.range(of: Data([6,1,255,9,1,161,1,133,7,21,0,38,255,0,9,32,149,7,117,8,177,2])) != nil
        }
        control = matches.count == 1 ? matches.first : nil
    }

}

func buttons() -> [Int] { Device().ids }

extension Device {
    var controlID: UInt64? {
        guard let control else { return nil }
        var id: UInt64 = 0
        guard IORegistryEntryGetRegistryEntryID(IOHIDDeviceGetService(control), &id) == KERN_SUCCESS,
              id != 0 else { return nil }
        return id
    }

    // Open the same control interface used for writes. Never send a report here.
    func checkAccess(target: UInt64) -> IOReturn {
        guard let control, controlID == target else { return kIOReturnNoDevice }
        let code = IOHIDDeviceOpen(control, 0)
        if code == kIOReturnSuccess { IOHIDDeviceClose(control, 0) }
        return code
    }

    func sendConfirmed(_ request: HardwareRequest) -> String {
        guard let control else { return "No matching control interface. Nothing sent." }
        return request.transmit(current: controlID) { data in
            let opened = IOHIDDeviceOpen(control, 0)
            guard opened == 0 else { return String(format:"Access denied (0x%08x). Nothing sent.",opened) }
            defer { IOHIDDeviceClose(control, 0) }
            let result = data.withUnsafeBufferPointer {
                IOHIDDeviceSetReport(control, kIOHIDReportTypeFeature, 7, $0.baseAddress!, $0.count)
            }
            return result == 0 ? "USB accepted the report. Check the mouse." :
                String(format:"Transfer failed (0x%08x). No retry.",result)
        }
    }
}
