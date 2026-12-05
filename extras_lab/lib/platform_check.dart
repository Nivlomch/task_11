import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

Future<Position?> getPosition() async {
  if (!kIsWeb && Platform.isAndroid) return Geolocator.getCurrentPosition();
  return null;
}
