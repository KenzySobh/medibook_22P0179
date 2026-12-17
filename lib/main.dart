import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'data/sqflite_appointment_store.dart';
import 'firebase_options.dart';
import 'services/firebase_auth_service.dart';
import 'services/http_doctor_api.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MediBookApp(
      auth: FirebaseAuthService(),
      // Not used by any screen yet, but MediBookApp requires them.
      api: HttpDoctorApi(),
      store: SqfliteAppointmentStore(),
    ),
  );
}
