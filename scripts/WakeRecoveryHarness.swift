import AppKit
import CoreBluetooth
import ObjectiveC

/// Drives the real AppDelegate/BLE sleep-wake code with simulated events and a
/// stubbed CBCentralManager, so no Bluetooth access, password or lock is used.
/// Usage: harness <scenario>; exits 0 when the outcome matches expectations.
var scanCalls = 0

func stub(_ cls: AnyClass, _ name: String, _ block: Any) {
    guard let method = class_getInstanceMethod(cls, NSSelectorFromString(name)) else {
        fatalError("missing method \(name)")
    }
    let imp = imp_implementationWithBlock(block)
    if !class_addMethod(cls, NSSelectorFromString(name), imp, method_getTypeEncoding(method)) {
        method_setImplementation(method, imp)
    }
}

func installCentralStubs() {
    let cls: AnyClass = CBCentralManager.self
    let initShort: @convention(block) (AnyObject, AnyObject?, AnyObject?) -> AnyObject = { me, _, _ in me }
    let initLong: @convention(block) (AnyObject, AnyObject?, AnyObject?, AnyObject?) -> AnyObject = { me, _, _, _ in me }
    let state: @convention(block) (AnyObject) -> Int = { _ in CBManagerState.poweredOn.rawValue }
    let scanning: @convention(block) (AnyObject) -> Bool = { _ in false }
    let scan: @convention(block) (AnyObject, AnyObject?, AnyObject?) -> Void = { _, _, _ in scanCalls += 1 }
    let stop: @convention(block) (AnyObject) -> Void = { _ in }
    stub(cls, "initWithDelegate:queue:", initShort)
    stub(cls, "initWithDelegate:queue:options:", initLong)
    stub(cls, "state", state)
    stub(cls, "isScanning", scanning)
    stub(cls, "scanForPeripheralsWithServices:options:", scan)
    stub(cls, "stopScan", stop)
}

func spin(_ seconds: TimeInterval) {
    RunLoop.main.run(until: Date(timeIntervalSinceNow: seconds))
}

@main
struct WakeRecoveryHarness {
    static func main() {
        let scenario = CommandLine.arguments.dropFirst().first ?? ""
        installCentralStubs()
        _ = NSApplication.shared
        let delegate = AppDelegate()
        delegate.ble.startMonitor(uuids: [UUID()])

        delegate.onSystemSleep()
        NSApp.setActivationPolicy(.prohibited)
        precondition(delegate.ble.monitoringSuspended)
        scanCalls = 0
        delegate.onSystemWake()

        var expectResume = true
        switch scenario {
        case "undisturbed":
            break
        case "unlock-after-0.5s":
            spin(0.5)
            delegate.onUnlock()
        case "display-sleep-after-0.5s":
            spin(0.5)
            delegate.onDisplaySleep()
        case "system-sleep-after-0.5s":
            spin(0.5)
            delegate.onSystemSleep()
            NSApp.setActivationPolicy(.prohibited)
            expectResume = false
        default:
            print("unknown scenario \(scenario)")
            exit(2)
        }
        // Stop before onUnlock's 2 s follow-up work (scripts, media, updates).
        spin(1.2)

        let resumed = !delegate.ble.monitoringSuspended && scanCalls > 0
        let strayUnlock = scenario != "undisturbed" && delegate.wakeUnlockTimer != nil
        let pass = resumed == expectResume && !strayUnlock
        print("\(pass ? "PASS" : "FAIL") \(scenario): resumed=\(resumed) expected=\(expectResume) scans=\(scanCalls) strayUnlock=\(strayUnlock)")
        exit(pass ? 0 : 1)
    }
}
