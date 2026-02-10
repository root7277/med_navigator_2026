import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../services/faribase_service.dart';
import '../models/call_model.dart';

class DoctorScreen extends StatefulWidget {
  const DoctorScreen({super.key});

  @override
  State<DoctorScreen> createState() => _DoctorScreenState();
}

class _DoctorScreenState extends State<DoctorScreen> {
  final FirebaseService _firebaseService =
      FirebaseService(); // endi ishlatiladi → unused yo'qoladi

  List<CallModel> _activeCalls = [];
  CallModel? _selectedCall;

  @override
  void initState() {
    super.initState();
    _firebaseService.getActiveCalls().listen((calls) {
      if (mounted) {
        setState(() {
          _activeCalls = calls;
        });
      }
    });
  }

  Future<void> _acceptCall(CallModel call) async {
    await _firebaseService.updateCall(
      call.id,
      "accepted",
      doctorId: "doctor_1",
    ); // real update
    if (mounted) {
      setState(() {
        _selectedCall = call;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Chaqiruv #${call.id} qabul qilindi")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Shifokor – Chaqiruvlar")),
      body: Column(
        children: [
          Expanded(
            child:
                _activeCalls.isEmpty
                    ? const Center(child: Text("Hozircha yangi chaqiruv yo‘q"))
                    : ListView.builder(
                      itemCount: _activeCalls.length,
                      itemBuilder: (context, index) {
                        final call = _activeCalls[index];
                        return ListTile(
                          leading: const Icon(
                            Icons.location_on,
                            color: Colors.red,
                          ),
                          title: Text("Chaqiruv #${call.id}"),
                          subtitle: Text(
                            "Status: ${call.status} | ${call.createdAt.toLocal()}",
                          ),
                          trailing:
                              call.status == "new"
                                  ? ElevatedButton(
                                    onPressed: () => _acceptCall(call),
                                    child: const Text("Qabul qilish"),
                                  )
                                  : Text(
                                    call.status == "accepted"
                                        ? "Qabul qilingan"
                                        : call.status,
                                  ),
                          onTap: () {
                            setState(() {
                              _selectedCall = call;
                            });
                          },
                        );
                      },
                    ),
          ),
          if (_selectedCall != null)
            SizedBox(
              height: 250,
              child: GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: LatLng(_selectedCall!.lat, _selectedCall!.lng),
                  zoom: 15,
                ),
                markers: {
                  Marker(
                    markerId: MarkerId(_selectedCall!.id),
                    position: LatLng(_selectedCall!.lat, _selectedCall!.lng),
                    infoWindow: InfoWindow(
                      title: "Bemor joyi #${_selectedCall!.id}",
                    ),
                  ),
                },
              ),
            ),
        ],
      ),
    );
  }
}
