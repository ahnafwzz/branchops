import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

class StatusKoneksi extends StatefulWidget {
  const StatusKoneksi({super.key});

  @override
  State<StatusKoneksi> createState() => _StatusKoneksiState();
}

class _StatusKoneksiState extends State<StatusKoneksi> {
  bool offline = false;
  StreamSubscription<List<ConnectivityResult>>? _langganan;

  @override
  void initState() {
    super.initState();
    Connectivity().checkConnectivity().then(_perbarui);
    _langganan = Connectivity().onConnectivityChanged.listen(_perbarui);
  }

  void _perbarui(List<ConnectivityResult> hasil) {
    if (!mounted) return;
    setState(() {
      offline = hasil.every((r) => r == ConnectivityResult.none);
    });
  }

  @override
  void dispose() {
    _langganan?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black87),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.circle,
            size: 10,
            color: offline ? Colors.red : Colors.green,
          ),
          const SizedBox(width: 6),
          Text(
            offline ? 'Offline' : 'Online',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
