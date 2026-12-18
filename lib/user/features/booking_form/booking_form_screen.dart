import 'package:cab_booking/user/features/tracking/active_ride_provider.dart';
import 'package:cab_booking/user/features/tracking/booking_tracking_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:cab_booking/core/constants/dio_client.dart'; // adjust path if needed
import 'package:cab_booking/user/features/services/service_provider.dart'; // adjust path if needed
import 'package:cab_booking/user/features/auth/auth_provider.dart';
import 'booking_payload.dart';

class BookingFormScreen extends ConsumerStatefulWidget {
  final String? initialPickup;
  final String? initialDestination;
  final String? selectedService;

  // Carried over from ServiceScreen so the rider never has to re-enter
  // anything they already chose there.
  final BackendVehicle? selectedVehicle;
  final int? fare; // the fare value from the fare stepper
  final LatLng? pickupLatLng;
  final LatLng? destinationLatLng;
  final bool isCourierFlow;

  const BookingFormScreen({
    super.key,
    this.initialPickup,
    this.initialDestination,
    this.selectedService,
    this.selectedVehicle,
    this.fare,
    this.pickupLatLng,
    this.destinationLatLng,
    this.isCourierFlow = false,
  });

  @override
  ConsumerState<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends ConsumerState<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Relative path — dioProvider's baseUrl already includes /api
  static const String _bookingEndpoint = '/bookings';

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _startController;
  late TextEditingController _endController;
  late TextEditingController _serviceController;
  late TextEditingController _fareController;
  late TextEditingController _instructionsController;
  late TextEditingController _senderNameController;
  late TextEditingController _senderPhoneController;
  late TextEditingController _recipientNameController;
  late TextEditingController _recipientPhoneController;

  int _passengerCount = 1;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _isSubmitting = false;
  String _selectedDeliveryType = 'Package';

  // Backend expects an explicit payment_method. The booking mode from
  // settings drives this: city → cash on arrival (auto), courier → the
  // rider picks prepay / cash / cash on delivery.
  String _paymentMethod = 'cash';
  bool _isCourierMode = false;

  @override
  void initState() {
    super.initState();
    final authState = ref.read(authProvider);

    _nameController = TextEditingController(text: authState.userName ?? '');
    _phoneController = TextEditingController(text: authState.userPhone ?? '');
    _startController = TextEditingController(text: widget.initialPickup);
    _endController = TextEditingController(text: widget.initialDestination);

    _serviceController = TextEditingController(
      text: widget.isCourierFlow
          ? 'DELIVERY'
          : (widget.selectedVehicle?.serviceType ??
                widget.selectedService ??
                'STANDARD'),
    );

    _fareController = TextEditingController(
      text: widget.fare != null ? "AUD ${widget.fare}" : "",
    );
    _instructionsController = TextEditingController();
    _senderNameController = TextEditingController(
      text: authState.userName ?? '',
    );
    _senderPhoneController = TextEditingController(
      text: authState.userPhone ?? '',
    );
    _recipientNameController = TextEditingController();
    _recipientPhoneController = TextEditingController();

    // The flow is driven by which service screen launched this form:
    // city ride → cash on arrival automatically; courier → rider picks
    // between prepay and cash on delivery (defaults to prepay).
    _isCourierMode = widget.isCourierFlow;
    _paymentMethod = _isCourierMode ? 'prepay' : 'cash';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _startController.dispose();
    _endController.dispose();
    _serviceController.dispose();
    _fareController.dispose();
    _instructionsController.dispose();
    _senderNameController.dispose();
    _senderPhoneController.dispose();
    _recipientNameController.dispose();
    _recipientPhoneController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFBEFA1B),
              onPrimary: Colors.black,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFBEFA1B),
              onPrimary: Colors.black,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  /// Combines the picked date + time into a single ISO-8601 string for
  /// `scheduled_time`, or null if the rider wants an immediate/ASAP ride
  /// and hasn't picked anything (backend accepts null for that case).
  String? _buildScheduledTimeIso() {
    if (_selectedDate == null || _selectedTime == null) return null;
    final combined = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );
    return combined.toIso8601String();
  }

  /// Matches the backend's exact POST /api/bookings contract.
  Map<String, dynamic> _buildBookingPayload() {
    final serviceType = widget.isCourierFlow
        ? 'DELIVERY'
        : (widget.selectedVehicle?.serviceType ??
              _serviceController.text.trim());

    final deliveryMetadata = widget.isCourierFlow
        ? {
            'delivery_type': _selectedDeliveryType,
            'instructions': _instructionsController.text.trim(),
            'sender_name': _senderNameController.text.trim(),
            'sender_phone': _senderPhoneController.text.trim(),
            'recipient_name': _recipientNameController.text.trim(),
            'recipient_phone': _recipientPhoneController.text.trim(),
          }
        : null;

    return buildBookingPayload(
      serviceType: serviceType,
      pickupAddress: _startController.text.trim(),
      dropoffAddress: _endController.text.trim(),
      pickupLat: widget.pickupLatLng?.latitude ?? 0,
      pickupLng: widget.pickupLatLng?.longitude ?? 0,
      dropoffLat: widget.destinationLatLng?.latitude ?? 0,
      dropoffLng: widget.destinationLatLng?.longitude ?? 0,
      fareEstimate: widget.fare != null ? widget.fare!.toDouble() : 0,
      paymentMethod: _paymentMethod,
      scheduledTime: _buildScheduledTimeIso(),
      deliveryMetadata: deliveryMetadata,
    );
  }

  Future<void> _handleBookNow() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final payload = _buildBookingPayload();
    debugPrint('📤 [booking] payload: $payload');

    try {
      // Shared, auto-refreshing Dio client — Authorization header is
      // attached automatically, and a 401/403 mid-booking transparently
      // refreshes the token and retries.
      final dio = ref.read(dioProvider);

      final response = await dio.post(_bookingEndpoint, data: payload);

      debugPrint(
        '📥 [booking] status=${response.statusCode} body=${response.data}',
      );

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        final bookingId = (data is Map ? (data['id'] ?? data['_id']) : null)
            ?.toString();

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isCourierFlow
                  ? 'Courier booking created successfully!'
                  : 'Ride Booked Successfully!',
            ),
            backgroundColor: const Color(0xFFFD8A37),
          ),
        );

        if (bookingId != null) {
          await ref.read(activeRideProvider.notifier).setActiveRide(bookingId);

          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => BookingTrackingScreen(bookingId: bookingId),
            ),
          );
        } else {
          debugPrint('⚠️ Booking succeeded but no id found in response: $data');
          Navigator.pop(context);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Booking failed (${response.statusCode}). Please try again.',
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } on DioException catch (e) {
      if (!mounted) return;
      debugPrint(
        '❌ [booking] failed: ${e.response?.statusCode} — ${e.response?.data}',
      );

      String message = 'Could not process your booking. Please try again.';
      final data = e.response?.data;
      if (data is Map) {
        if (data['message'] != null) {
          message = data['message'].toString();
        } else if (data['error'] != null) {
          message = data['error'].toString();
        } else {
          final details = data['details'];
          if (details is List && details.isNotEmpty && details[0] is Map) {
            message = details[0]['message']?.toString() ?? message;
          }
        }
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not reach the server. Check your connection.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Colors.grey.shade800,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  InputDecoration _buildProfessionalDecoration({
    required String hintText,
    required IconData prefixIcon,
    bool readOnly = false,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        color: Colors.grey.shade400,
        fontSize: 15,
        fontWeight: FontWeight.normal,
      ),
      prefixIcon: Icon(prefixIcon, color: Colors.black87, size: 20),
      filled: true,
      fillColor: readOnly ? Colors.grey.shade100 : Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.black87, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  Widget _buildPaymentMethodSelector() {
    // City mode: payment is auto-set to cash on arrival — show a read-only
    // badge instead of a selector. Courier mode: let the rider pick between
    // prepay, cash, and cash on delivery.
    if (!_isCourierMode) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFFD8A37).withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFD8A37), width: 1.5),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.money_outlined, size: 18, color: Color(0xFFFD8A37)),
            SizedBox(width: 8),
            Text(
              "Cash on Arrival",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Color(0xFFFD8A37),
              ),
            ),
          ],
        ),
      );
    }

    final options = const [
      {'value': 'prepay', 'label': 'Prepay', 'icon': Icons.payment},
      {
        'value': 'cod',
        'label': 'Cash on Delivery',
        'icon': Icons.payments_outlined,
      },
    ];

    return Row(
      children: options.map((option) {
        final isSelected = _paymentMethod == option['value'];
        return Expanded(
          child: GestureDetector(
            onTap: () =>
                setState(() => _paymentMethod = option['value'] as String),
            child: Container(
              margin: EdgeInsets.only(
                right:
                    options.length > 1 &&
                        option['value'] == options.first['value']
                    ? 8
                    : 0,
                left:
                    options.length > 1 &&
                        option['value'] == options.last['value']
                    ? 8
                    : 0,
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFFD8A37).withOpacity(0.1)
                    : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFFFD8A37)
                      : Colors.grey.shade200,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    option['icon'] as IconData,
                    size: 18,
                    color: isSelected
                        ? const Color(0xFFFD8A37)
                        : Colors.black54,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    option['label'] as String,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: isSelected
                          ? const Color(0xFFFD8A37)
                          : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black87,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Complete Your Booking",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(24.0),
            children: [
              _buildFieldLabel("SELECTED SERVICE"),
              TextFormField(
                controller: _serviceController,
                readOnly: true,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.black54,
                  fontSize: 15,
                ),
                decoration: _buildProfessionalDecoration(
                  hintText: "",
                  prefixIcon: Icons.local_taxi_outlined,
                  readOnly: true,
                ),
              ),
              const SizedBox(height: 20),

              if (widget.fare != null) ...[
                _buildFieldLabel("ESTIMATED FARE"),
                TextFormField(
                  controller: _fareController,
                  readOnly: true,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFFD8A37),
                    fontSize: 15,
                  ),
                  decoration: _buildProfessionalDecoration(
                    hintText: "",
                    prefixIcon: Icons.payments_outlined,
                    readOnly: true,
                  ),
                ),
                const SizedBox(height: 20),
              ],

              if (!widget.isCourierFlow) ...[
                _buildFieldLabel("YOUR NAME"),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                  ),
                  decoration: _buildProfessionalDecoration(
                    hintText: "e.g. John Doe",
                    prefixIcon: Icons.person_outline,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                _buildFieldLabel("PHONE NUMBER"),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                  ),
                  decoration: _buildProfessionalDecoration(
                    hintText: "e.g. +92 300 1234567",
                    prefixIcon: Icons.phone_android_outlined,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your phone number';
                    }
                    if (value.trim().length < 7) {
                      return 'Please enter a valid phone number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
              ],

              _buildFieldLabel("PICKUP LOCATION"),
              TextFormField(
                controller: _startController,
                readOnly: true,
                enableInteractiveSelection: false,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                ),
                decoration: _buildProfessionalDecoration(
                  hintText: "Enter pickup point",
                  prefixIcon: Icons.trip_origin,
                  readOnly: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter pickup location';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              _buildFieldLabel("DROP-OFF LOCATION"),
              TextFormField(
                controller: _endController,
                readOnly: true,
                enableInteractiveSelection: false,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                ),
                decoration: _buildProfessionalDecoration(
                  hintText: "Enter destination address",
                  prefixIcon: Icons.flag_outlined,
                  readOnly: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter drop-off location';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              _buildFieldLabel("PAYMENT METHOD"),
              _buildPaymentMethodSelector(),
              const SizedBox(height: 20),

              if (widget.isCourierFlow) ...[
                _buildFieldLabel("DELIVERY TYPE"),
                DropdownButtonFormField<String>(
                  initialValue: _selectedDeliveryType,
                  decoration: _buildProfessionalDecoration(
                    hintText: "Select delivery type",
                    prefixIcon: Icons.inventory_2_outlined,
                  ),
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                    color: Colors.black87,
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Package', child: Text('Package')),
                    DropdownMenuItem(value: 'Food', child: Text('Food')),
                    DropdownMenuItem(
                      value: 'Documents',
                      child: Text('Documents'),
                    ),
                    DropdownMenuItem(
                      value: 'Large Item',
                      child: Text('Large Item'),
                    ),
                    DropdownMenuItem(value: 'Other', child: Text('Other')),
                  ],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please select a delivery type';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedDeliveryType = value);
                    }
                  },
                ),
                const SizedBox(height: 20),

                _buildFieldLabel("DELIVERY INSTRUCTIONS"),
                TextFormField(
                  controller: _instructionsController,
                  maxLines: 3,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                  ),
                  decoration: _buildProfessionalDecoration(
                    hintText: "Leave at the front desk, ring bell",
                    prefixIcon: Icons.note_alt_outlined,
                  ),
                  validator: (value) {
                    // Delivery instructions are optional
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                _buildFieldLabel("SENDER NAME"),
                TextFormField(
                  controller: _senderNameController,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                  ),
                  decoration: _buildProfessionalDecoration(
                    hintText: "John Doe",
                    prefixIcon: Icons.person_outline,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter sender name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                _buildFieldLabel("SENDER PHONE"),
                TextFormField(
                  controller: _senderPhoneController,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                  ),
                  decoration: _buildProfessionalDecoration(
                    hintText: "+61400000000",
                    prefixIcon: Icons.phone_android_outlined,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter sender phone';
                    }
                    if (value.trim().length < 7) {
                      return 'Please enter a valid sender phone';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                _buildFieldLabel("RECIPIENT NAME"),
                TextFormField(
                  controller: _recipientNameController,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                  ),
                  decoration: _buildProfessionalDecoration(
                    hintText: "Jane Smith",
                    prefixIcon: Icons.person_outline,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter recipient name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                _buildFieldLabel("RECIPIENT PHONE"),
                TextFormField(
                  controller: _recipientPhoneController,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                  ),
                  decoration: _buildProfessionalDecoration(
                    hintText: "+61411111111",
                    prefixIcon: Icons.phone_android_outlined,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter recipient phone';
                    }
                    if (value.trim().length < 7) {
                      return 'Please enter a valid recipient phone';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
              ],

              if (!widget.isCourierFlow) ...[
                _buildFieldLabel("NUMBER OF PASSENGERS"),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200, width: 1),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: const [
                          Icon(
                            Icons.people_outline,
                            color: Colors.black87,
                            size: 20,
                          ),
                          SizedBox(width: 12),
                          Text(
                            "Total Passengers",
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: _passengerCount > 1
                                ? () => setState(() => _passengerCount--)
                                : null,
                            icon: Icon(
                              Icons.remove_circle_outline,
                              color: _passengerCount > 1
                                  ? Colors.black87
                                  : Colors.grey.shade300,
                            ),
                          ),
                          SizedBox(
                            width: 24,
                            child: Text(
                              "$_passengerCount",
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => setState(() => _passengerCount++),
                            icon: const Icon(
                              Icons.add_circle_outline,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldLabel("DATE (OPTIONAL)"),
                        GestureDetector(
                          onTap: () => _selectDate(context),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 16,
                              horizontal: 16,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.grey.shade200,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 18,
                                  color: Colors.black87,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _selectedDate == null
                                        ? "ASAP"
                                        : DateFormat(
                                            'MMM dd, yyyy',
                                          ).format(_selectedDate!),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: _selectedDate == null
                                          ? FontWeight.normal
                                          : FontWeight.w500,
                                      color: _selectedDate == null
                                          ? Colors.grey.shade400
                                          : Colors.black87,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldLabel("SCHEDULE TIME"),
                        GestureDetector(
                          onTap: () => _selectTime(context),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 16,
                              horizontal: 16,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.grey.shade200,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.access_time,
                                  size: 18,
                                  color: Colors.black87,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _selectedTime == null
                                        ? "Now"
                                        : _selectedTime!.format(context),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: _selectedTime == null
                                          ? FontWeight.normal
                                          : FontWeight.w500,
                                      color: _selectedTime == null
                                          ? Colors.grey.shade400
                                          : Colors.black87,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _handleBookNow,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFD8A37),
                    disabledBackgroundColor: const Color(
                      0xFFFD8A37,
                    ).withOpacity(0.6),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          widget.isCourierFlow ? "Book Courier" : "Book Now",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
