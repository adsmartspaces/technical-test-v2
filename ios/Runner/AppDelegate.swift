import Flutter
import UIKit
import CoreBluetooth

@main
@objc class AppDelegate: FlutterAppDelegate {
    private var centralManager: CBCentralManager?
    private var pendingBluetoothResult: FlutterResult?
    private var scanningTimer: Timer?
    private var isScanning = false
    private var scannerChannel: FlutterMethodChannel?
    
    // Mock mode flag - set to false to use real Bluetooth scanning
    private var mockMode = true
    
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {

    let controller: FlutterViewController = window?.rootViewController as! FlutterViewController
    scannerChannel = FlutterMethodChannel(name: "scanner_channel", binaryMessenger: controller.binaryMessenger)

    scannerChannel?.setMethodCallHandler({ (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
      switch call.method {
      case "checkBluetoothSupport":
        result(self.checkBluetoothSupport())
      case "requestBluetoothPermissions":
        result(true)
      case "startBluetoothScan":
        self.startBluetoothScan(result: result)
      case "stopBluetoothScan":
        self.stopBluetoothScan(result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    })

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func checkBluetoothSupport() -> [String: Any] {
    if mockMode {
      // In mock mode, always return that Bluetooth is supported and enabled
      return [
        "hasBluetoothFeature": true,
        "hasBleFeature": true,
        "isBluetoothEnabled": true,
        "mockMode": true
      ]
    } else {
      // Only access CBCentralManager when not in mock mode
      let tempManager = CBCentralManager()
      let isBluetoothAvailable = tempManager.state != .unsupported
      let isBluetoothEnabled = tempManager.state == .poweredOn
      
      return [
        "hasBluetoothFeature": isBluetoothAvailable,
        "hasBleFeature": isBluetoothAvailable,
        "isBluetoothEnabled": isBluetoothEnabled,
        "mockMode": false
      ]
    }
  }
  
  private func startBluetoothScan(result: @escaping FlutterResult) {
    if mockMode {
      startMockBluetoothScan(result: result)
    } else {
      startRealBluetoothScan(result: result)
    }
  }
  
  private func stopBluetoothScan(result: FlutterResult?) {
    if mockMode {
      stopMockBluetoothScan(result: result)
    } else {
      stopRealBluetoothScan(result: result)
    }
  }
  
  // MARK: - Mock Implementation
  private func startMockBluetoothScan(result: @escaping FlutterResult) {
    if isScanning {
      result("Bluetooth scan already running")
      return
    }
    
    // Randomly throw an exception to simulate scanning problems (10% chance)
    if Int.random(in: 0..<100) < 10 {
      result(FlutterError(code: "SCAN_ERROR", 
                         message: "Mock scanning error: Bluetooth adapter not available", 
                         details: nil))
      return
    }
    
    isScanning = true
    
    // Create a timer that fires every 2 seconds
    scanningTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] timer in
      guard let self = self, self.isScanning else {
        timer.invalidate()
        return
      }
      
      // Randomly throw exception during scanning (10% chance)
      if Int.random(in: 0..<100) < 10 {
        self.scannerChannel?.invokeMethod("onScanError", arguments: ["error": "Mock scan interrupted"])
        self.stopBluetoothScan(result: nil)
        return
      }
      
      // Generate mock device data
      let mockDevice = self.generateMockBluetoothDevice()
      self.scannerChannel?.invokeMethod("onDeviceFound", arguments: mockDevice)
    }
    
    result("Bluetooth scan started")
  }
  
  private func stopMockBluetoothScan(result: FlutterResult?) {
    isScanning = false
    scanningTimer?.invalidate()
    scanningTimer = nil
    
    result?("Bluetooth scan stopped")
  }
  
  private func generateMockBluetoothDevice() -> [String: Any] {
    let deviceNames = [
      "Sample Bluetooth Device",
      "Another BT Device",
      "Smart Watch Pro",
      "Wireless Headphones",
      "Fitness Tracker",
      "Smart Speaker",
      "Gaming Controller",
      "IoT Sensor Hub",
      "Medical Device",
      "Beacon Device"
    ]
    
    let randomName = deviceNames.randomElement() ?? "Unknown Device"
    let randomAddress = generateRandomMacAddress()
    let randomRssi = Int.random(in: -90...(-30)) // Typical RSSI range
    
    return [
      "name": randomName,
      "address": randomAddress,
      "rssi": randomRssi,
      "timestamp": Int64(Date().timeIntervalSince1970 * 1000) // Milliseconds
    ]
  }
  
  private func generateRandomMacAddress() -> String {
    let hexChars = "0123456789ABCDEF"
    var macAddress = ""
    
    for i in 0..<6 {
      if i > 0 {
        macAddress += ":"
      }
      let firstHex = hexChars.randomElement()!
      let secondHex = hexChars.randomElement()!
      macAddress += "\(firstHex)\(secondHex)"
    }
    
    return macAddress
  }
  
  // MARK: - Real Bluetooth Implementation (Placeholder)
  
  /**
   * TODO: Implement real Bluetooth scanning
   *
   * This method should:
   * 1. Check if Bluetooth is enabled and permissions are granted
   * 2. Initialize CBCentralManager and start scanning
   * 3. Handle centralManager delegate callbacks
   * 4. Call scannerChannel?.invokeMethod("onDeviceFound", arguments: deviceData)
   * 5. Handle errors and call scannerChannel?.invokeMethod("onScanError", arguments: errorData)
   *
   * Required Info.plist entries:
   * - NSBluetoothAlwaysUsageDescription
   * - NSBluetoothPeripheralUsageDescription (iOS 12 and earlier)
   */
  private func startRealBluetoothScan(result: @escaping FlutterResult) {
    // TODO: Implement actual Core Bluetooth scanning
    result(FlutterError(
      code: "NOT_IMPLEMENTED",
      message: "Real Bluetooth scanning not implemented. Please implement this method to scan for actual Bluetooth devices.",
      details: [
        "suggestion": "Use CBCentralManager with appropriate delegate methods",
        "mockMode": "Set mockMode = true to use mock data for testing"
      ]
    ))
  }
  
  /**
   * TODO: Implement stopping real Bluetooth scanning
   *
   * This method should:
   * 1. Stop scanning using centralManager.stopScan()
   * 2. Clean up any delegates or callbacks
   * 3. Update scanning state
   */
  private func stopRealBluetoothScan(result: FlutterResult?) {
    // TODO: Implement stopping actual Core Bluetooth scanning
    result?(FlutterError(
      code: "NOT_IMPLEMENTED",
      message: "Real Bluetooth scan stopping not implemented. Please implement this method to stop actual Bluetooth scanning.",
      details: nil
    ))
  }
  
  deinit {
    stopBluetoothScan(result: nil)
  }
}
