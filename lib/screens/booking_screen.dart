import 'package:flutter/material.dart';

import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../models/appointment.dart';
import '../theme.dart';
import '../utils/validators.dart';
import '../variant.dart';
import '../screens/appointments_screen.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({
    super.key,
    required this.doctorId,
    required this.doctorName,
    required this.city,
  });

  final int doctorId;
  final String doctorName;
  final String city;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dateController = TextEditingController(); // yyyy-MM-dd
  final _timeController = TextEditingController(); // HH:mm
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: today, // no past dates
      lastDate: DateTime(now.year + 2, 12, 31),
    );
    if (picked != null) {
      setState(() {
        _dateController.text =
            '${picked.year}-${_two(picked.month)}-${_two(picked.day)}';
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _timeController.text = '${_two(picked.hour)}:${_two(picked.minute)}';
      });
    }
  }

  Future<void> _confirm() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final services = ServiceScope.of(context);
    setState(() => _saving = true);

    await services.store.insert(
      Appointment(
        doctorId: widget.doctorId,
        doctorName: widget.doctorName,
        patientName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        date: _dateController.text,
        time: _timeController.text,
        userEmail: services.auth.currentEmail ?? '',
      ),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Booking saved')));
    // TEMPORARY until Screen 4 exists: go back to Doctors.
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const AppointmentsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(kPagePadding),
          children: [
            Card(
              key: K.bookingDoctorCard,
              color: kTint,
              surfaceTintColor: kTint,
              shape: kCardShape,
              margin: const EdgeInsets.only(bottom: kPagePadding),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: kPrimary,
                      foregroundColor: Colors.white,
                      child: Icon(Icons.medical_services),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.doctorName, style: kNameStyle),
                          const SizedBox(height: 2),
                          Text(widget.city, style: kSecondaryStyle),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            TextFormField(
              key: K.patientName,
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Patient name *'),
              validator: validatePatientName,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: K.phone,
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone *',
                hintText: '11 digits, starts $phonePrefix',
              ),
              validator: validatePhone,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: K.date,
              controller: _dateController,
              readOnly: true,
              onTap: _pickDate,
              decoration: const InputDecoration(
                labelText: 'Date *',
                hintText: 'Tap to pick a date',
                suffixIcon: Icon(Icons.calendar_today),
              ),

              validator: validateDate,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: K.time,
              controller: _timeController,
              readOnly: true,
              onTap: _pickTime,
              decoration: const InputDecoration(
                labelText: 'Time *',
                hintText: 'Tap to pick a time',
                suffixIcon: Icon(Icons.access_time),
              ),

              validator: validateTime,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              key: K.confirm,
              onPressed: _saving ? null : _confirm,
              child: const Text('Confirm booking'),
            ),
          ],
        ),
      ),
    );
  }
}
