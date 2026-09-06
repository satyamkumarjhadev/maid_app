import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../services/booking_service.dart';

class RescheduleBookingDialog extends StatefulWidget {
  final String bookingId;
  final DateTime currentDate;
  final String currentTime;

  const RescheduleBookingDialog({
    super.key,
    required this.bookingId,
    required this.currentDate,
    required this.currentTime,
  });

  @override
  State<RescheduleBookingDialog> createState() => _RescheduleBookingDialogState();
}

class _RescheduleBookingDialogState extends State<RescheduleBookingDialog> {
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.currentDate;
    // Basic parsing for currentTime (assuming "HH:MM AM/PM" or similar)
    _selectedTime = TimeOfDay.now(); 
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(builder: (context, ref, _) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Reschedule Booking'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Choose a new date and time for your service.', style: TextStyle(color: AppTheme.inkSoft, fontSize: 13)),
            const SizedBox(height: 24),
            ListTile(
              leading: const Icon(Icons.calendar_today, color: AppTheme.primaryTeal),
              title: Text('${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}'),
              onTap: _pickDate,
              tileColor: AppTheme.surfaceFresh,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.access_time, color: AppTheme.primaryTeal),
              title: Text(_selectedTime.format(context)),
              onTap: _pickTime,
              tileColor: AppTheme.surfaceFresh,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: _isSubmitting ? null : () async {
              setState(() => _isSubmitting = true);
              try {
                await ref.read(bookingServiceProvider).rescheduleBooking(
                  widget.bookingId,
                  newDate: _selectedDate,
                  newTime: _selectedTime.format(context),
                );
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Booking rescheduled successfully!')));
                }
              } catch (e) {
                if (mounted) setState(() => _isSubmitting = false);
              }
            },
            child: _isSubmitting 
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Update'),
          ),
        ],
      );
    });
  }
}
