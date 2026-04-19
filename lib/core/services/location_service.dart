import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class LocationService {

  static Future<Position> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('خدمة الموقع غير مفعلة');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw Exception('صلاحية الموقع مرفوضة');
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }


  static Future<List<Map<String, dynamic>>> searchPlace(
      String query,
      ) async {
    if (query.trim().length < 3) return [];

    final url = Uri.parse(
      'https://nominatim.openstreetmap.org/search'
          '?q=$query'
          '&format=json'
          '&addressdetails=1'
          '&limit=5'
          '&countrycodes=sy'
          '&accept-language=ar',
    );

    try {
      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'sales-rep-app',
        },
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      debugPrint('searchPlace error: $e');
      return [];
    }
  }


  static Future<String?> getAddressFromLatLng(
      double lat,
      double lng,
      ) async {
    final url = Uri.parse(
      'https://nominatim.openstreetmap.org/reverse'
          '?lat=$lat'
          '&lon=$lng'
          '&format=json'
          '&accept-language=ar'
          '&addressdetails=1',
    );

    try {
      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'sales-rep-app',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final address = data['address'] ?? {};

        //  اسم الشركة / المكان (أدق واحد موجود)
        final String? placeName =
            data['name'] ??
                address['amenity'] ??
                address['shop'] ??
                address['building'];


        // الشارع
        final road = address['road'] ?? '';

        // الحي الأدق فقط
        final suburb =
            address['neighbourhood'] ??
                address['suburb'] ??
                address['quarter'] ??
                '';

        final Set<String> parts = {};

        if (placeName != null && placeName.isNotEmpty) parts.add(placeName);
        if (road != null && road.isNotEmpty) parts.add(road);
        if (suburb != null && suburb.isNotEmpty) parts.add(suburb);

        //if (road.isNotEmpty) parts.add(road);
       //if (suburb.isNotEmpty) parts.add(suburb);

        return parts.join(', ');
      }
      return null;
    } catch (e) {
      debugPrint('reverse error: $e');
      return null;
    }
  }


  // static String getStreetAndSuburb(Map<String, dynamic> place) {
  //   final address = place['address'] ?? {};
  //   final street = address['road'] ?? '';
  //   final suburb = address['suburb'] ?? '';
  //
  //   // إذا لم يوجد شارع أو حي، نرجع display_name الكامل كاحتياط
  //   if (street.isEmpty && suburb.isEmpty) return place['display_name'] ?? '';
  //
  //   // عرض بصيغة: "الحي – الشارع" أو "الشارع فقط" إذا لم يوجد حي
  //   return (suburb.isNotEmpty ? '$suburb – ' : '') + street;
  // }


  static String getStreetAndSuburb(Map<String, dynamic> place) {
    final address = place['address'] ?? {};
    final String name = (place['name'] ?? '').toString().trim();
    final String road = (place['road'] ?? '').toString().trim();
  final String suburb = (address['neighbourhood'] ?? address['suburb'] ?? address['quarter'] ?? '').toString().trim();

   final Set<String> parts = {};
   if(name.isNotEmpty) parts.add(name);
   if(road.isNotEmpty) parts.add(road);
   if(suburb.isNotEmpty) parts.add(suburb);

   return parts.join(', ');
  }


}
