import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:network_info_plus/network_info_plus.dart';

class NetworkService extends ChangeNotifier {
  final NetworkInfo _networkInfo = NetworkInfo();
  String? _localIpAddress;
  String? _wifiName;
  bool _isConnected = false;

  String? get localIpAddress => _localIpAddress;
  String? get wifiName => _wifiName;
  bool get isConnected => _isConnected;

  Future<void> getNetworkInfo() async {
    try {
      _wifiName = await _networkInfo.getWifiName();
      _localIpAddress = await _networkInfo.getWifiIP();
      
      // Fallback method to get IP if network_info_plus fails
      if (_localIpAddress == null) {
        _localIpAddress = await _getLocalIpAddressFallback();
      }
      
      _isConnected = _localIpAddress != null;
      notifyListeners();
    } catch (e) {
      debugPrint('Error getting network info: $e');
      _isConnected = false;
      notifyListeners();
    }
  }

  Future<String?> _getLocalIpAddressFallback() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLinkLocal: false,
      );
      
      // Prefer WiFi or Ethernet interfaces
      for (var interface in interfaces) {
        if (interface.name.toLowerCase().contains('en') ||
            interface.name.toLowerCase().contains('wlan') ||
            interface.name.toLowerCase().contains('eth')) {
          for (var addr in interface.addresses) {
            if (!addr.isLoopback) {
              return addr.address;
            }
          }
        }
      }
      
      // Fallback to any non-loopback address
      for (var interface in interfaces) {
        for (var addr in interface.addresses) {
          if (!addr.isLoopback) {
            return addr.address;
          }
        }
      }
    } catch (e) {
      debugPrint('Error getting IP address: $e');
    }
    return null;
  }

  Future<bool> isValidIpAddress(String ip) async {
    final ipPattern = RegExp(
      r'^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$',
    );
    
    if (!ipPattern.hasMatch(ip)) return false;
    
    final parts = ip.split('.');
    for (var part in parts) {
      final num = int.tryParse(part);
      if (num == null || num < 0 || num > 255) return false;
    }
    
    return true;
  }

  String? getSubnet() {
    if (_localIpAddress == null) return null;
    final parts = _localIpAddress!.split('.');
    if (parts.length != 4) return null;
    return '${parts[0]}.${parts[1]}.${parts[2]}';
  }
}
