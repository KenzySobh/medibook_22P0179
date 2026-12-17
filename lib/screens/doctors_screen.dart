import 'package:flutter/material.dart';

import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../models/doctor.dart';
import '../theme.dart';
import 'appointments_screen.dart';
import 'booking_screen.dart';
import 'login_screen.dart';

class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  bool _loading = true;
  String? _error;
  List<Doctor> _doctors = const [];

  @override
  void initState() {
    super.initState();
    _loadDoctors();
  }

  Future<void> _loadDoctors() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final doctors = await ServiceScope.of(context).api.fetchDoctors();
      if (!mounted) return;
      setState(() {
        _doctors = doctors;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load doctors: $e';
        _loading = false;
      });
    }
  }

  Future<void> _logout() async {
    await ServiceScope.of(context).auth.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _openAppointments() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const AppointmentsScreen()));
  }

  void _openBooking(Doctor d) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            BookingScreen(doctorId: d.id, doctorName: d.name, city: d.city),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final email = ServiceScope.of(context).auth.currentEmail ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctors'),
        actions: [
          IconButton(
            key: K.openAppointments,
            tooltip: 'My appointments',
            icon: const Icon(Icons.calendar_month),
            onPressed: _openAppointments,
          ),
          IconButton(
            key: K.logout,
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(kPagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Hello, $email', key: K.greeting, style: kSecondaryStyle),
            const SizedBox(height: 12),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(key: K.doctorsLoading),
      );
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _error!,
              key: K.doctorsError,
              textAlign: TextAlign.center,
              style: kErrorStyle,
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _loadDoctors, child: const Text('Retry')),
          ],
        ),
      );
    }
    return ListView.builder(
      itemCount: _doctors.length,
      itemBuilder: (context, i) => _DoctorCard(
        doctor: _doctors[i],
        onTap: () => _openBooking(_doctors[i]),
      ),
    );
  }
}

class _DoctorCard extends StatelessWidget {
  const _DoctorCard({required this.doctor, required this.onTap});

  final Doctor doctor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: K.doctorCard(doctor.id),
      color: Colors.white,
      surfaceTintColor: Colors.white,
      shape: kCardShape,
      margin: const EdgeInsets.only(bottom: kCardGap),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: kPrimary,
                foregroundColor: Colors.white,
                child: Text(doctor.name.isNotEmpty ? doctor.name[0] : '?'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(doctor.name, style: kNameStyle),
                    const SizedBox(height: 2),
                    Text(doctor.city, style: kSecondaryStyle),
                    Text(doctor.phone, style: kSecondaryStyle),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: kSecondaryText),
            ],
          ),
        ),
      ),
    );
  }
}
