package com.example.native_channel_technical_exam

import android.Manifest
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothManager
import android.content.Context
import android.content.pm.PackageManager
import android.nfc.NfcAdapter
import android.os.Build
import android.os.Handler
import android.os.Looper
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlin.random.Random

class MainActivity : FlutterActivity() {
    private val CHANNEL = "scanner_channel"
    private val BLUETOOTH_PERMISSION_REQUEST_CODE = 1001

    private var bluetoothManager: BluetoothManager? = null
    private var bluetoothAdapter: BluetoothAdapter? = null
    private lateinit var nfcAdapter: NfcAdapter

    private var pendingBluetoothResult: MethodChannel.Result? = null
    private var scanningHandler: Handler? = null
    private var scanningRunnable: Runnable? = null
    private var isScanning = false
    private var methodChannel: MethodChannel? = null
    
    // Mock mode flag - set to false to use real Bluetooth scanning
    private var mockMode = true

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Only initialize Bluetooth when not in mock mode
        if (!mockMode) {
            bluetoothManager = getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager
            bluetoothAdapter = bluetoothManager?.adapter
        }

        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "checkBluetoothSupport" -> {
                    result.success(checkBluetoothSupport())
                }
                "requestBluetoothPermissions" -> {
                    // TODO: Implement Bluetooth permission request
                    result.success(true)
                }
                "startBluetoothScan" -> {
                    startBluetoothScan(result)
                }
                "stopBluetoothScan" -> {
                    stopBluetoothScan(result)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun requestBluetoothPermissions(result: MethodChannel.Result) {}

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    private fun checkBluetoothSupport(): Map<String, Any> {
        return if (mockMode) {
            // In mock mode, always return that Bluetooth is supported and enabled
            mapOf(
                "hasBluetoothFeature" to true,
                "hasBleFeature" to true,
                "isBluetoothEnabled" to true,
                "mockMode" to true
            )
        } else {
            val hasBluetoothFeature = packageManager.hasSystemFeature(PackageManager.FEATURE_BLUETOOTH)
            val hasBleFeature = packageManager.hasSystemFeature(PackageManager.FEATURE_BLUETOOTH_LE)
            val isBluetoothEnabled = bluetoothAdapter?.isEnabled == true

            mapOf(
                "hasBluetoothFeature" to hasBluetoothFeature,
                "hasBleFeature" to hasBleFeature,
                "isBluetoothEnabled" to isBluetoothEnabled,
                "mockMode" to false
            )
        }
    }

    private fun startBluetoothScan(result: MethodChannel.Result) {
        if (mockMode) {
            startMockBluetoothScan(result)
        } else {
            startRealBluetoothScan(result)
        }
    }

    private fun stopBluetoothScan(result: MethodChannel.Result?) {
        if (mockMode) {
            stopMockBluetoothScan(result)
        } else {
            stopRealBluetoothScan(result)
        }
    }

    // MOCK IMPLEMENTATION - Current working implementation
    private fun startMockBluetoothScan(result: MethodChannel.Result) {
        if (isScanning) {
            result.success("Bluetooth scan already running")
            return
        }

        try {
            // Randomly throw an exception to simulate scanning problems (20% chance)
            if (Random.nextInt(100) < 20) {
                throw Exception("Mock scanning error: Bluetooth adapter not available")
            }

            isScanning = true
            scanningHandler = Handler(Looper.getMainLooper())
            
            scanningRunnable = object : Runnable {
                override fun run() {
                    if (isScanning) {
                        // Randomly throw exception during scanning (10% chance)
                        if (Random.nextInt(100) < 10) {
                            methodChannel?.invokeMethod("onScanError", mapOf("error" to "Mock scan interrupted"))
                            stopBluetoothScan(null)
                            return
                        }

                        // Generate mock device data
                        val mockDevice = generateMockBluetoothDevice()
                        methodChannel?.invokeMethod("onDeviceFound", mockDevice)
                        
                        // Schedule next scan result in 2 seconds
                        scanningHandler?.postDelayed(this, 2000)
                    }
                }
            }
            
            // Start scanning
            scanningHandler?.post(scanningRunnable!!)
            result.success("Bluetooth scan started")
            
        } catch (e: Exception) {
            isScanning = false
            result.error("SCAN_ERROR", e.message, null)
        }
    }

    private fun stopMockBluetoothScan(result: MethodChannel.Result?) {
        isScanning = false
        scanningRunnable?.let { runnable ->
            scanningHandler?.removeCallbacks(runnable)
        }
        scanningHandler = null
        scanningRunnable = null
        
        result?.success("Bluetooth scan stopped")
    }

    private fun generateMockBluetoothDevice(): Map<String, Any> {
        val deviceNames = listOf(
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
        )
        
        val randomName = deviceNames[Random.nextInt(deviceNames.size)]
        val randomAddress = generateRandomMacAddress()
        val randomRssi = Random.nextInt(-90, -30) // Typical RSSI range
        
        return mapOf(
            "name" to randomName,
            "address" to randomAddress,
            "rssi" to randomRssi,
            "timestamp" to System.currentTimeMillis()
        )
    }

    private fun generateRandomMacAddress(): String {
        val mac = StringBuilder()
        for (i in 0..5) {
            if (i > 0) mac.append(":")
            mac.append(String.format("%02X", Random.nextInt(256)))
        }
        return mac.toString()
    }

    // REAL BLUETOOTH IMPLEMENTATION - Placeholder methods for candidates to implement
    
    /**
     * TODO: Implement real Bluetooth scanning
     * 
     * This method should:
     * 1. Check if Bluetooth is enabled and permissions are granted
     * 2. Start actual BLE scanning using bluetoothAdapter.bluetoothLeScanner
     * 3. Handle scan callbacks and call methodChannel?.invokeMethod("onDeviceFound", deviceData)
     * 4. Handle errors and call methodChannel?.invokeMethod("onScanError", errorData)
     */
    private fun startRealBluetoothScan(result: MethodChannel.Result) {
        // TODO: Implement actual Bluetooth LE scanning
        result.error(
            "NOT_IMPLEMENTED", 
            "Real Bluetooth scanning not implemented. Please implement this method to scan for actual Bluetooth devices.",
            mapOf(
                "suggestion" to "Use bluetoothAdapter.bluetoothLeScanner.startScan() with appropriate ScanCallback",
                "mockMode" to "Set mockMode = true to use mock data for testing"
            )
        )
    }

    /**
     * TODO: Implement stopping real Bluetooth scanning
     * 
     * This method should:
     * 1. Stop the BLE scan using bluetoothAdapter.bluetoothLeScanner.stopScan()
     * 2. Clean up any scan callbacks
     * 3. Update scanning state
     */
    private fun stopRealBluetoothScan(result: MethodChannel.Result?) {
        // TODO: Implement stopping actual Bluetooth LE scanning
        result?.error(
            "NOT_IMPLEMENTED",
            "Real Bluetooth scan stopping not implemented. Please implement this method to stop actual Bluetooth scanning.",
            null
        )
    }

    override fun onDestroy() {
        super.onDestroy()
        stopBluetoothScan(null)
    }
}
