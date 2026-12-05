import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

void registerLicenses() {
  LicenseRegistry.addLicense(() => Stream.value(
        const LicenseEntryWithLineBreaks(['Roboto Font'], 'Apache License 2.0')));
}

class LicenseDemo extends StatelessWidget {
  const LicenseDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => showLicensePage(context: context),
      child: const Text('Лицензии'),
    );
  }
}
