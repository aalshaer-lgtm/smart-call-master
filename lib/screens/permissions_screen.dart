import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../providers/app_provider.dart';
import '../services/call_service.dart';

class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
  final Map<String, bool> _granted = {
    'phone': false,
    'contacts': false,
    'callLog': false,
    'overlay': false,
    'battery': false,
    'defaultDialer': false,
  };

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final phone = await Permission.phone.isGranted;
    final contacts = await Permission.contacts.isGranted;
    // ignore: deprecated_member_use
    final callLog = await Permission.phone.isGranted;
    final overlay = await CallService.checkOverlayPermission();
    final defaultDialer = await CallService.checkDefaultDialer();

    setState(() {
      _granted['phone'] = phone;
      _granted['contacts'] = contacts;
      _granted['callLog'] = callLog;
      _granted['overlay'] = overlay;
      _granted['battery'] = false;
      _granted['defaultDialer'] = defaultDialer;
    });
  }

  bool get _allCriticalGranted =>
      _granted['phone']! && _granted['contacts']! && _granted['overlay']!;

  Future<void> _requestPermission(String key) async {
    switch (key) {
      case 'phone':
        final status = await Permission.phone.request();
        setState(() => _granted['phone'] = status.isGranted);
        break;
      case 'contacts':
        final status = await Permission.contacts.request();
        setState(() => _granted['contacts'] = status.isGranted);
        break;
      case 'callLog':
        final status = await Permission.phone.request();
        setState(() => _granted['callLog'] = status.isGranted);
        break;
      case 'overlay':
        await CallService.requestOverlayPermission();
        await Future.delayed(const Duration(seconds: 1));
        final result = await CallService.checkOverlayPermission();
        setState(() => _granted['overlay'] = result);
        break;
      case 'battery':
        await CallService.requestBatteryOptimization();
        setState(() => _granted['battery'] = true);
        break;
      case 'defaultDialer':
        final result = await CallService.requestDefaultDialer();
        setState(() => _granted['defaultDialer'] = result);
        if (result) {
          // ignore: use_build_context_synchronously
          final provider = Provider.of<AppProvider>(context, listen: false);
          await provider.refreshDefaultDialerStatus();
        }
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    final items = [
      // Default Dialer — most important, show first
      _PermItem(
        key: 'defaultDialer',
        icon: Icons.dialer_sip,
        title: provider.t('defaultDialerPermission'),
        desc: provider.t('defaultDialerPermissionDesc'),
        isRecommended: true,
      ),
      _PermItem(
        key: 'phone',
        icon: Icons.phone_android,
        title: provider.t('phonePermission'),
        desc: provider.t('phonePermissionDesc'),
      ),
      _PermItem(
        key: 'contacts',
        icon: Icons.contacts,
        title: provider.t('contactsPermission'),
        desc: provider.t('contactsPermissionDesc'),
      ),
      _PermItem(
        key: 'callLog',
        icon: Icons.history,
        title: provider.t('callLogPermission'),
        desc: provider.t('callLogPermissionDesc'),
      ),
      _PermItem(
        key: 'overlay',
        icon: Icons.layers,
        title: provider.t('overlayPermission'),
        desc: provider.t('overlayPermissionDesc'),
      ),
      _PermItem(
        key: 'battery',
        icon: Icons.battery_saver,
        title: provider.t('batteryPermission'),
        desc: provider.t('batteryPermissionDesc'),
      ),
    ];

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.blue.shade50, Colors.indigo.shade100],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Header icon
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.blue.shade500, Colors.indigo.shade600],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.shield, color: Colors.white, size: 36),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    provider.t('permissionRequired'),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    provider.t('permissionRequiredDesc'),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 20),

                  // Permission cards
                  ...items.map((item) => _buildPermCard(item, provider)),

                  const SizedBox(height: 16),

                  // Continue button
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: _allCriticalGranted
                            ? Colors.green.shade400
                            : Colors.blue.shade400,
                        width: 2,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _allCriticalGranted
                                  ? () {
                                      provider.setPermissionsGranted(true);
                                      Navigator.pop(context);
                                    }
                                  : null,
                              style: ElevatedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                _allCriticalGranted
                                    ? provider.t('continueToApp')
                                    : provider.t('grantAllToContinue'),
                                style: const TextStyle(fontSize: 15),
                              ),
                            ),
                          ),
                          if (!_allCriticalGranted) ...[
                            const SizedBox(height: 8),
                            Text(
                              provider.t('allPermissionsRequired'),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPermCard(_PermItem item, AppProvider provider) {
    final granted = _granted[item.key] ?? false;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: granted
              ? Colors.green.shade400
              : item.isRecommended
                  ? Colors.blue.shade400
                  : Colors.grey.shade200,
          width: 2,
        ),
      ),
      color: granted ? Colors.green.shade50 : null,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: granted
                        ? Colors.green.shade500
                        : item.isRecommended
                            ? Colors.blue.shade500
                            : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    item.icon,
                    color: granted || item.isRecommended
                        ? Colors.white
                        : Colors.grey.shade600,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (item.isRecommended && !granted)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade100,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                provider.t('recommended'),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.blue.shade700,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.desc,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (granted)
                  Icon(Icons.check_circle, color: Colors.green.shade500, size: 24),
              ],
            ),
            if (!granted) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _requestPermission(item.key),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    backgroundColor: item.isRecommended ? Colors.blue.shade600 : null,
                    foregroundColor: item.isRecommended ? Colors.white : null,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    item.key == 'defaultDialer'
                        ? provider.t('setAsDefaultDialer')
                        : provider.t('grantPermission'),
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ),
            ],
            if (granted)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Icon(Icons.check, color: Colors.green.shade700, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      provider.t('permissionGranted'),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.green.shade700,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PermItem {
  final String key;
  final IconData icon;
  final String title;
  final String desc;
  final bool isRecommended;

  const _PermItem({
    required this.key,
    required this.icon,
    required this.title,
    required this.desc,
    this.isRecommended = false,
  });
}
