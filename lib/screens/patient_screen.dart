import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:med_navogator_2026/services/faribase_service.dart';
import 'package:uuid/uuid.dart';

import '../services/location_service.dart';
import '../models/call_model.dart';

class PatientScreen extends StatefulWidget {
  const PatientScreen({super.key});

  @override
  State<PatientScreen> createState() => _PatientScreenState();
}

class _PatientScreenState extends State<PatientScreen> {
  final LocationService _locationService = LocationService();
  final FirebaseService _firebaseService = FirebaseService();

  LatLng? _currentPosition;
  GoogleMapController? _mapController;
  bool _isLoading = true;
  bool _callSent = false;
  String _statusMessage = "Joylashuvingiz aniqlanmoqda...";
  String? _currentCallId; // endi ishlatiladi

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    final pos = await _locationService.getCurrentPosition();
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (pos != null) {
        _currentPosition = pos;
        _statusMessage = "Joylashuv aniqlandi";
        _mapController?.animateCamera(CameraUpdate.newLatLngZoom(pos, 15));
      } else {
        _statusMessage = "Joylashuvga ruxsat berilmagan yoki xato yuz berdi";
      }
    });
  }

  Future<void> _sendEmergencyCall() async {
    if (_currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Joylashuv hali aniqlanmadi")),
      );
      return;
    }

    final callId = const Uuid().v4().substring(0, 8);

    final call = CallModel(
      id: callId,
      patientId: "patient_${DateTime.now().millisecondsSinceEpoch}",
      lat: _currentPosition!.latitude,
      lng: _currentPosition!.longitude,
      status: "new",
      createdAt: DateTime.now(),
    );

    try {
      print("Chaqiruv yuborilmoqda: $callId"); // log
      await _firebaseService.createCall(call);
      print("Muvaffaqiyatli yuborildi: $callId"); // log

      if (!mounted) return;

      setState(() {
        _callSent = true;
        _currentCallId = callId;
        _statusMessage =
            "Chaqiruv #$callId muvaffaqiyatli yuborildi! Shifokor izlanmoqda...";
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Chaqiruv #$callId muvaffaqiyatli yuborildi!"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e, stackTrace) {
      print("Chaqiruv yuborishda xato: $e");
      print("Stack trace: $stackTrace"); // batafsil xato

      if (mounted) {
        setState(() {
          _statusMessage = "Chaqiruv yuborishda xato: $e";
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Xato: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _cancelCall() async {
    if (_currentCallId == null) return;

    try {
      // Firebase'dan o'chirish yoki statusni "cancelled" ga o'zgartirish
      await _firebaseService.updateCall(_currentCallId!, "cancelled");
      if (!mounted) return;

      setState(() {
        _callSent = false;
        _currentCallId = null;
        _statusMessage = "Chaqiruv bekor qilindi";
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Bekor qilishda xato: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Bemor – Tibbiy Chaqiruv")),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    color: _callSent ? Colors.green[50] : Colors.orange[50],
                    child: Text(
                      _statusMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color:
                            _callSent ? Colors.green[900] : Colors.orange[900],
                      ),
                    ),
                  ),
                  Expanded(
                    child:
                        _currentPosition == null
                            ? const Center(child: Text("Xarita yuklanmadi"))
                            : GoogleMap(
                              initialCameraPosition: CameraPosition(
                                target: _currentPosition!,
                                zoom: 15,
                              ),
                              onMapCreated:
                                  (controller) => _mapController = controller,
                              myLocationEnabled: true,
                              markers: {
                                if (_currentPosition != null)
                                  Marker(
                                    markerId: const MarkerId("me"),
                                    position: _currentPosition!,
                                    infoWindow: const InfoWindow(
                                      title: "Sizning joyingiz",
                                    ),
                                  ),
                              },
                            ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.emergency_share, size: 28),
                            label: const Text(
                              "Tibbiy yordam chaqirish",
                              style: TextStyle(fontSize: 18),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red[700],
                              foregroundColor: Colors.white,
                            ),
                            onPressed: _callSent ? null : _sendEmergencyCall,
                          ),
                        ),
                        if (_callSent) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.cancel),
                              label: const Text(
                                "Chaqiruvni bekor qilish",
                                style: TextStyle(fontSize: 18),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red,
                                side: const BorderSide(color: Colors.red),
                              ),
                              onPressed: _cancelCall,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
    );
  }
}
