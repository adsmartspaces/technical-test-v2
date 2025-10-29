import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bluetooth Scanner',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue), useMaterial3: true),
      home: const ScannerHomePage(),
    );
  }
}

enum PermissionState { notRequested, requesting, granted, denied, permanentlyDenied }

enum ScanState { idle, scanning, stopped }

class ScannerHomePage extends StatefulWidget {
  const ScannerHomePage({super.key});

  @override
  State<ScannerHomePage> createState() => _ScannerHomePageState();
}

class _ScannerHomePageState extends State<ScannerHomePage> {
  static const platform = MethodChannel('scanner_channel');

  ScanState _scanState = ScanState.idle;
  final List<Map<String, dynamic>> _discoveredDevices = [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _checkAndRequestPermissions();
    _setupMethodChannelHandler();
  }

  void _setupMethodChannelHandler() {
    platform.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'onDeviceFound':
          _handleDeviceFound(call.arguments);
          break;
        case 'onScanError':
          _handleScanError(call.arguments);
          break;
        default:
          print('Unknown method: ${call.method}');
      }
    });
  }

  void _handleDeviceFound(dynamic arguments) {
    // TODO: Implement device handling and update state
  }

  void _handleScanError(dynamic arguments) {
    // TODO: Implement error handling and update state
  }

  Future<void> _checkAndRequestPermissions() async {
    // TODO: Implement permission checks
  }

  Future<void> _startScanning() async {
    // TODO: Implement scanning start logic
  }

  Future<void> _stopScanning() async {
    // TODO: Implement scanning stop logic
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Bluetooth Scanner'),
      ),
      body: Column(
        children: [
          if (_errorMessage != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error, color: Colors.red),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text("Bluetooth Devices", style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                if (_scanState == ScanState.scanning)
                  const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                const SizedBox(width: 8),
                Text(_scanState == ScanState.scanning ? 'Scanning...' : 'Ready'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // TODO: Placeholder - create UI for displaying list of discovered devices
          Expanded(child: SizedBox()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _scanState == ScanState.scanning ? _stopScanning : _startScanning,
        icon: Icon(_scanState == ScanState.scanning ? Icons.stop : Icons.search),
        label: Text(_scanState == ScanState.scanning ? 'Stop' : 'Scan'),
      ),
    );
  }
}
