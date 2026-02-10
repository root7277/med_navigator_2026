import 'package:flutter/material.dart';
import 'package:med_navogator_2026/services/faribase_service.dart';

import '../models/call_model.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final FirebaseService _firebaseService =
      FirebaseService(); // ishlatiladi → unused yo'q

  List<CallModel> _stats = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);
    final stats = await _firebaseService.getStats();
    if (mounted) {
      setState(() {
        _stats = stats;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Admin – Statistika")),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                onRefresh: _loadStats,
                child:
                    _stats.isEmpty
                        ? const Center(child: Text("Hozircha statistika yo‘q"))
                        : ListView.builder(
                          itemCount: _stats.length,
                          itemBuilder: (context, index) {
                            final call = _stats[index];
                            return ListTile(
                              leading: const Icon(Icons.history),
                              title: Text("Chaqiruv #${call.id}"),
                              subtitle: Text(
                                "${call.patientId} • ${call.status}\n${call.createdAt.toLocal()} • ${call.lat.toStringAsFixed(4)}, ${call.lng.toStringAsFixed(4)}",
                              ),
                            );
                          },
                        ),
              ),
      floatingActionButton: FloatingActionButton(
        onPressed: _loadStats,
        child: const Icon(Icons.refresh),
      ),
    );
  }
}
