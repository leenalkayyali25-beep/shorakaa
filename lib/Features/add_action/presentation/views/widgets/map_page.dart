import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../../core/services/location_service.dart';

class MapSelectionPage extends StatefulWidget {
  final double? initialLat;
  final double? initialLng;

  const MapSelectionPage({
    super.key,
    this.initialLat,
    this.initialLng,
  });

  @override
  State<MapSelectionPage> createState() => _MapSelectionPageState();
}

class _MapSelectionPageState extends State<MapSelectionPage> {
  late LatLng selectedLatLng;
  String? address;
  bool isLoadingAddress = false;

  final MapController mapController = MapController();

  @override
  void initState() {
    super.initState();
    selectedLatLng = LatLng(
      widget.initialLat ?? 33.5138,
      widget.initialLng ?? 36.2765,
    );
    _updateAddress(selectedLatLng);
  }

  Future<void> _showLocationErrorDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('تنبيه'),
        content: const Text('تعذر تحديد الموقع'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context, null);
            },
            child: const Text('تم'),
          ),
        ],
      ),
    );
  }

  Future<void> _updateAddress(LatLng latLng) async {
    setState(() {
      isLoadingAddress = true;
      address = null;
    });

    final result = await LocationService.getAddressFromLatLng(
      latLng.latitude,
      latLng.longitude,
    );

    if (!mounted) return;

    if (result == null || result.isEmpty) {
      setState(() => isLoadingAddress = false);
      await _showLocationErrorDialog();
      return;
    }

    setState(() {
      address = result;
      isLoadingAddress = false;
    });
  }

  Future<void> _onMapTap(TapPosition tapPosition, LatLng latLng) async {
    setState(() => selectedLatLng = latLng);
    await _updateAddress(latLng);
  }

  void _returnResult() {
    if (address == null || address!.isEmpty) {
      _showLocationErrorDialog();
      return;
    }

    Navigator.pop(context, {
      'lat': selectedLatLng.latitude,
      'lng': selectedLatLng.longitude,
      'address': address,
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        _returnResult();
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('حدد موقع العميل'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _returnResult,
          ),
          actions: [
            TextButton(
              onPressed: _returnResult,
              child: const Text(
                'تأكيد',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: FlutterMap(
                mapController: mapController,
                options: MapOptions(
                  initialCenter: selectedLatLng,
                  initialZoom: 15,
                  onTap: _onMapTap,
                ),
                children: [
                  TileLayer(
                    // ✅✅✅ التعديل هنا: استبدال StadiaMaps (اللي يعطي 401)
                    // بسيرفر OpenStreetMap موزّع (بدون API وبدون حظر)
                    urlTemplate:
                    "https://{s}.tile.openstreetmap.fr/hot/{z}/{x}/{y}.png",
                    subdomains: const ['a', 'b', 'c'],

                    // ✅ مهم لتفادي الحظر
                    userAgentPackageName: 'com.yourcompany.yourapp',


                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: selectedLatLng,
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.location_on,
                          color: Colors.red,
                          size: 40,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              color: Colors.grey.shade200,
              child: Row(
                children: [
                  const Icon(Icons.location_on, color: Colors.red),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isLoadingAddress
                          ? 'جارٍ تحديد العنوان...'
                          : address ?? 'لم يتم تحديد الموقع',
                      style: const TextStyle(fontSize: 16),
                      overflow: TextOverflow.ellipsis,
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