import 'package:flutter/material.dart';

import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../models/appointment.dart';
import '../theme.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  bool _loading = true;
  List<Appointment> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await ServiceScope.of(context).store
        .getAll(); // already sorted
    if (!mounted) return;
    setState(() {
      _items = items;
      _loading = false;
    });
  }

  Future<void> _confirmDelete(Appointment a) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete booking?'),
        content: Text(
          'Delete the booking for ${a.patientName} with ${a.doctorName}?',
        ),
        actions: [
          TextButton(
            key: K.cancelDelete,
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: K.confirmDelete,
            style: TextButton.styleFrom(foregroundColor: kError),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || a.id == null || !mounted) return;
    await ServiceScope.of(context).store.delete(a.id!);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My appointments')),
      body: Padding(
        padding: const EdgeInsets.all(kPagePadding),
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_items.isEmpty) {
      return const Center(
        child: Text(
          'No bookings yet.',
          key: K.emptyAppointments,
          style: kSecondaryStyle,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Total: ${_items.length}', style: kSecondaryStyle),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.builder(
            itemCount: _items.length,
            itemBuilder: (context, i) => _AppointmentCard(
              appointment: _items[i],
              onDelete: () => _confirmDelete(_items[i]),
            ),
          ),
        ),
      ],
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({required this.appointment, required this.onDelete});

  final Appointment appointment;
  final VoidCallback onDelete;
  @override
  Widget build(BuildContext context) {
    final a = appointment;
    return Card(
      key: K.appointmentCard(a.id ?? -1),
      color: Colors.white,
      surfaceTintColor: Colors.white,
      shape: kCardShape,
      margin: const EdgeInsets.only(bottom: kCardGap),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a.patientName, style: kNameStyle),
                  const SizedBox(height: 2),
                  Text(a.doctorName, style: kSecondaryStyle),
                  Text('${a.date} · ${a.time}', style: kSecondaryStyle),
                ],
              ),
            ),
            IconButton(
              key: K.appointmentDelete(a.id ?? -1),
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline, color: kError),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
