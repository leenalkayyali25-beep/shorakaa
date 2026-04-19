import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:sales_rep2/core/constants/theme.dart';

import '../../../data/models/filter_company_model.dart';

class CompanyMapPage extends StatelessWidget {
  final CompanyVisit company;

  const CompanyMapPage({super.key, required this.company});

  @override
  Widget build(BuildContext context) {
    final double? lat = double.tryParse(company.lat ?? '');
    final double? lng = double.tryParse(company.lng ?? '');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Text(
          company.name,
          style: AppTheme.title.copyWith(fontSize: 18, color: Colors.black),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: (lat != null && lng != null)
          ? FlutterMap(
        options: MapOptions(
          initialCenter: LatLng(lat, lng),
          initialZoom: 16,
        ),
        children: [
          TileLayer(
            // ✅ التعديل: تغيير السيرفر لتجنب 403 + إضافة UserAgent
            urlTemplate: "https://{s}.tile.openstreetmap.fr/hot/{z}/{x}/{y}.png",
            subdomains: const ['a', 'b', 'c'],
            userAgentPackageName: 'com.yourcompany.yourapp',
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: LatLng(lat, lng),
                width: 40,
                height: 40,
                child: const Icon(
                  Icons.location_on_sharp,
                  color: Colors.red,
                  size: 40,
                ),
              ),
            ],
          ),
        ],
      )
          : Center(
        child: Text(
          "لا يوجد موقع متاح حالياً",
          style: AppTheme.body.copyWith(fontSize: 16, color: Colors.grey),
        ),
      ),
    );
  }
}