import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class BookingFormScreen extends StatefulWidget {
  final String? initialPickup;
  final String? initialDestination;
  final String? selectedService;

  const BookingFormScreen({
    super.key,
    this.initialPickup,
    this.initialDestination,
    this.selectedService,
  });

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _startController;
  late TextEditingController _endController;
  late TextEditingController _serviceController;

  int _passengerCount = 1;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _startController = TextEditingController(text: widget.initialPickup);
    _endController = TextEditingController(text: widget.initialDestination);
    _serviceController = TextEditingController(
      text: widget.selectedService ?? "Moto",
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _startController.dispose();
    _endController.dispose();
    _serviceController.dispose();
    super.dispose();
  }

  // Native Platform Date Picker Engine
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

  // Native Platform Time Picker Engine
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

  // FIXED: Style parameter is now correctly inside the Text widget child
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
              // 1. Service Type Field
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

              // 2. User Name Field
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
                validator: (value) =>
                    value!.trim().isEmpty ? 'Please enter your name' : null,
              ),
              const SizedBox(height: 20),

              // 3. Phone Number Field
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
                validator: (value) => value!.trim().isEmpty
                    ? 'Please enter your phone number'
                    : null,
              ),
              const SizedBox(height: 20),

              // 4. Start Destination Field
              _buildFieldLabel("PICKUP LOCATION"),
              TextFormField(
                controller: _startController,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                ),
                decoration: _buildProfessionalDecoration(
                  hintText: "Enter pickup point",
                  prefixIcon: Icons.trip_origin,
                ),
                validator: (value) => value!.trim().isEmpty
                    ? 'Please enter pickup destination'
                    : null,
              ),
              const SizedBox(height: 20),

              // 5. End Destination Field
              _buildFieldLabel("DROP-OFF LOCATION"),
              TextFormField(
                controller: _endController,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                ),
                decoration: _buildProfessionalDecoration(
                  hintText: "Enter destination address",
                  prefixIcon: Icons.flag_outlined,
                ),
                validator: (value) => value!.trim().isEmpty
                    ? 'Please enter dropoff destination'
                    : null,
              ),
              const SizedBox(height: 20),

              // 6. Passengers Selector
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
                          "Total Riders",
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

              // 7. Date & Time Row Layout
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldLabel("DATE"),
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
                                        ? "Select Date"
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
                                        ? "Select Time"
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

              // 8. Book Now Button Strip
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      if (_selectedDate == null || _selectedTime == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please select both Date and Time'),
                          ),
                        );
                        return;
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Ride Booked Successfully!'),
                          backgroundColor: Color(0xFFFD8A37),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFD8A37),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "Book Now",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
