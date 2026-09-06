import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../models/booking.dart';
import '../../services/booking_service.dart';
import '../../services/coupon_service.dart';
import '../../providers/auth_provider.dart';
import '../../models/coupon.dart';
import '../../widgets/coupon_selection_bottom_sheet.dart';
import 'booking_confirmation_screen.dart';

class BookingScreen extends ConsumerStatefulWidget {
  final String maidId;
  final String maidName;
  final String serviceCategory;

  const BookingScreen({
    super.key,
    required this.maidId,
    required this.maidName,
    required this.serviceCategory,
  });

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 9, minute: 0);
  String _frequency = 'Daily';
  String? _selectedSubService;
  int _durationHours = 1;
  String _paymentMethod = 'Online';
  final _addressController = TextEditingController();
  final _requirementsController = TextEditingController();
  final _couponController = TextEditingController();
  bool _isBooking = false;
  Coupon? _appliedCoupon;
  double _discountAmount = 0.0;

  final double _baseRatePerHour = 100.0;
  final double _platformFee = 50.0;

  double get _serviceCharge => _baseRatePerHour * _durationHours;
  double get _totalAmount => (_serviceCharge + _platformFee) - _discountAmount;

  @override
  void dispose() {
    _addressController.dispose();
    _requirementsController.dispose();
    _couponController.dispose();
    super.dispose();
  }

  void _applyCoupon(Coupon coupon) {
    setState(() {
      _appliedCoupon = coupon;
      _couponController.text = coupon.code;
      _discountAmount = coupon.calculateDiscount(_serviceCharge + _platformFee);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Coupon "${coupon.code}" applied! You saved ₹${_discountAmount.toInt()}')),
    );
  }

  Future<void> _validateAndApplyManualCoupon() async {
    if (_couponController.text.isEmpty) return;
    
    try {
      final coupon = await ref.read(couponServiceProvider).validateCoupon(
        _couponController.text.trim(),
        _serviceCharge + _platformFee,
      );
      if (coupon != null) {
        _applyCoupon(coupon);
      }
    } catch (e) {
      setState(() {
        _appliedCoupon = null;
        _discountAmount = 0.0;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _confirmBooking() async {
    if (_addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter an address')));
      return;
    }

    setState(() => _isBooking = true);
    try {
      final user = ref.read(authStateProvider).value;
      if (user == null) return;

      final booking = Booking(
        id: '', 
        customerId: user.uid,
        maidId: widget.maidId,
        serviceCategory: widget.serviceCategory,
        requiredService: _selectedSubService ?? widget.serviceCategory,
        date: _selectedDate,
        startTime: _selectedTime.format(context),
        durationHours: _durationHours,
        frequency: _frequency,
        address: _addressController.text,
        specialRequirements: _requirementsController.text,
        paymentMethod: _paymentMethod.toLowerCase(),
        status: BookingStatus.requested,
        totalAmount: _totalAmount,
        paymentStatus: _paymentMethod == 'Online' ? 'paid' : 'unpaid',
        appliedCouponCode: _appliedCoupon?.code,
        discountAmount: _discountAmount,
      );

      final bookingId = await ref.read(bookingServiceProvider).createBooking(booking);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => BookingConfirmationScreen(
              maidName: widget.maidName,
              bookingId: bookingId,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Booking Failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _isBooking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Schedule Booking')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Booking for ${widget.maidName}', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('Category: ${widget.serviceCategory}', style: const TextStyle(color: AppTheme.inkSoft)),
            const SizedBox(height: 32),

            // Required Service (Sub-Service)
            Text('Required Service', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedSubService,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              hint: const Text('Select specific task'),
              items: ['Regular Cleaning', 'Deep Cleaning', 'Vessel Washing', 'Laundry']
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (val) => setState(() => _selectedSubService = val),
            ),
            const SizedBox(height: 24),
            
            // Date Picker
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Select Date', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}'),
              trailing: const Icon(Icons.calendar_month, color: AppTheme.primaryClay),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 30)),
                );
                if (date != null) setState(() => _selectedDate = date);
              },
            ),
            const Divider(),
            
            // Time Picker
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Start Time', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(_selectedTime.format(context)),
              trailing: const Icon(Icons.access_time, color: AppTheme.primaryClay),
              onTap: () async {
                final time = await showTimePicker(context: context, initialTime: _selectedTime);
                if (time != null) setState(() => _selectedTime = time);
              },
            ),
            const Divider(),

            const SizedBox(height: 24),

            // Duration (Number of Hours)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Duration (Hours)', style: Theme.of(context).textTheme.titleMedium),
                Row(
                  children: [
                    IconButton(
                      onPressed: _durationHours > 1 ? () => setState(() => _durationHours--) : null,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text('$_durationHours', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    IconButton(
                      onPressed: _durationHours < 12 ? () => setState(() => _durationHours++) : null,
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            Text('Frequency', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(
              children: ['Daily', 'Alternate', 'One-time'].map((f) {
                final isSelected = _frequency == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(f),
                    selected: isSelected,
                    onSelected: (val) => setState(() => _frequency = f),
                  ),
                );
              }).toList(),
            ),
            
            const SizedBox(height: 24),
            Text('Address', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            TextField(
              controller: _addressController,
              decoration: const InputDecoration(
                hintText: 'House No, Building, Street details...',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),

            const SizedBox(height: 24),
            Text('Special Requirements', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            TextField(
              controller: _requirementsController,
              decoration: const InputDecoration(
                hintText: 'Any specific instructions for the sakhi?',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),

            const SizedBox(height: 32),
            Text('Offers & Coupons', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _appliedCoupon != null ? AppTheme.primaryTeal : AppTheme.borderDivider),
                boxShadow: [if (_appliedCoupon != null) BoxShadow(color: AppTheme.primaryTeal.withAlpha(20), blurRadius: 10)],
              ),
              child: Row(
                children: [
                  const Icon(Icons.local_offer_outlined, color: AppTheme.primaryTeal),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _couponController,
                      decoration: const InputDecoration(
                        hintText: 'Enter coupon code',
                        border: InputBorder.none,
                        hintStyle: TextStyle(fontSize: 14),
                      ),
                      textCapitalization: TextCapitalization.characters,
                    ),
                  ),
                  if (_appliedCoupon == null)
                    TextButton(
                      onPressed: _validateAndApplyManualCoupon,
                      child: const Text('Apply', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryTeal)),
                    )
                  else
                    IconButton(
                      onPressed: () => setState(() {
                        _appliedCoupon = null;
                        _discountAmount = 0.0;
                        _couponController.clear();
                      }),
                      icon: const Icon(Icons.cancel, color: Colors.red, size: 20),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => CouponSelectionBottomSheet(onCouponSelected: _applyCoupon),
                );
              },
              icon: const Icon(Icons.redeem, size: 16, color: AppTheme.primaryTeal),
              label: const Text('View Available Offers', style: TextStyle(color: AppTheme.primaryTeal, fontSize: 13, fontWeight: FontWeight.bold)),
            ),

            const SizedBox(height: 32),
            Text('Payment Method', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.borderDivider),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  RadioListTile<String>(
                    title: const Text('Online Payment'),
                    subtitle: const Text('Pay securely via UPI, Card or Net Banking'),
                    secondary: const Icon(Icons.payment, color: AppTheme.primaryClay),
                    value: 'Online',
                    groupValue: _paymentMethod,
                    onChanged: (val) => setState(() => _paymentMethod = val!),
                  ),
                  const Divider(height: 0),
                  RadioListTile<String>(
                    title: const Text('Cash on Service'),
                    subtitle: const Text('Pay directly to the sakhi after work'),
                    secondary: const Icon(Icons.money, color: AppTheme.primaryClay),
                    value: 'Cash',
                    groupValue: _paymentMethod,
                    onChanged: (val) => setState(() => _paymentMethod = val!),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 48),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.primaryTint,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Service Charge'), Text('₹${_serviceCharge.toInt()}')]),
                  const SizedBox(height: 8),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Platform Fee'), Text('₹${_platformFee.toInt()}')]),
                  if (_discountAmount > 0) ...[
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween, 
                      children: [
                        Text('Discount (${_appliedCoupon?.code})', style: const TextStyle(color: Colors.green)), 
                        Text('- ₹${_discountAmount.toInt()}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold))
                      ]
                    ),
                  ],
                  const Divider(height: 24),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Total Amount', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), Text('₹${_totalAmount.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))]),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _isBooking
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _confirmBooking,
                    child: const Text('Confirm and Pay'),
                  ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
