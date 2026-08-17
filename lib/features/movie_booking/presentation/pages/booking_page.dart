import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movie_ticket_booking/core/theme/app_colors.dart';
import 'package:movie_ticket_booking/features/movie_booking/data/models/movie.dart';
import 'package:movie_ticket_booking/features/movie_booking/data/models/ticket.dart';
import 'package:movie_ticket_booking/features/movie_booking/presentation/controllers/tickets_controller.dart';
import 'package:movie_ticket_booking/features/auth/presentation/controllers/auth_controller.dart';

class BookingPage extends ConsumerStatefulWidget {
  final Movie movie;

  const BookingPage({super.key, required this.movie});

  @override
  ConsumerState<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends ConsumerState<BookingPage> {
  final List<String> _selectedSeats = [];
  final double _ticketPrice = 150.0; // Fixed price for simplicity
  String _selectedDate = 'Today';
  String _selectedTime = '19:00';
  String? _selectedPaymentMethod;
  bool _isProcessingPayment = false;
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  final _momoFormKey = GlobalKey<FormState>();
  final _cardFormKey = GlobalKey<FormState>();

  final DraggableScrollableController _sheetController =
      DraggableScrollableController();

  @override
  void dispose() {
    _sheetController.dispose();
    _phoneController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  final List<String> _dates = ['Today', 'Tomorrow', 'Day After'];
  final List<String> _times = ['14:00', '16:30', '19:00', '21:30'];

  void _toggleSeat(String seat) {
    setState(() {
      if (_selectedSeats.contains(seat)) {
        _selectedSeats.remove(seat);
        if (_selectedSeats.isEmpty && _sheetController.isAttached) {
          _sheetController.animateTo(
            0.18,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      } else {
        _selectedSeats.add(seat);
      }
    });
  }

  Future<void> _bookTickets() async {
    if (_selectedSeats.isEmpty) return;

    final user = ref.read(authControllerProvider);
    if (user == null) return; // Should not happen if logged in

    final ticket = Ticket(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: user.id,
      movieId: widget.movie.id,
      movieTitle: widget.movie.title,
      showDate: _selectedDate,
      showTime: _selectedTime,
      quantity: _selectedSeats.length,
      seatNumbers: List.from(_selectedSeats),
      totalAmount: _selectedSeats.length * _ticketPrice,
    );

    await ref.read(ticketsProvider.notifier).bookTicket(ticket);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tickets booked successfully!')),
      );
      Navigator.popUntil(context, (route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.movie.title)),
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildDateSelector(),
                  const SizedBox(height: 24),
                  _buildTimeSelector(),
                  const SizedBox(height: 32),
                  const Text(
                    'Screen',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.accent, letterSpacing: 4),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 40),
                    decoration: BoxDecoration(
                      color: AppColors.lightAsh.withOpacity(0.5),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  _buildSeatGrid(),
                  const SizedBox(height: 32),
                  _buildLegend(),
                  const SizedBox(
                    height: 120,
                  ), // Padding so content isn't hidden behind the bottom bar
                ],
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _sheetController,
            builder: (context, child) {
              final extent = _sheetController.isAttached
                  ? _sheetController.size
                  : 0.18;
              if (extent <= 0.18) return const SizedBox.shrink();

              final opacity = ((extent - 0.18) / 0.37 * 0.6).clamp(0.0, 0.6);

              return Positioned.fill(
                child: GestureDetector(
                  onTap: () {
                    if (_sheetController.isAttached) {
                      _sheetController.animateTo(
                        0.18,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      );
                    }
                  },
                  child: Container(color: Colors.black.withOpacity(opacity)),
                ),
              );
            },
          ),
          _buildDraggableSheet(),
        ],
      ),
    );
  }

  Widget _buildDateSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Date',
          style: TextStyle(color: AppColors.white, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _dates.map((date) {
              final isSelected = _selectedDate == date;
              return GestureDetector(
                onTap: () => setState(() => _selectedDate = date),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.only(right: 12.0),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.red : AppColors.darkAsh,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? AppColors.red : AppColors.accent,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.red.withOpacity(0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : [],
                  ),
                  child: Text(
                    date,
                    style: TextStyle(
                      color: isSelected ? AppColors.white : AppColors.lightAsh,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w500,
                      fontSize: 16,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Time',
          style: TextStyle(color: AppColors.white, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _times.map((time) {
              final isSelected = _selectedTime == time;
              return GestureDetector(
                onTap: () => setState(() => _selectedTime = time),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.only(right: 12.0),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.red : AppColors.darkAsh,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? AppColors.red : AppColors.accent,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.red.withOpacity(0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : [],
                  ),
                  child: Text(
                    time,
                    style: TextStyle(
                      color: isSelected ? AppColors.white : AppColors.lightAsh,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w500,
                      fontSize: 16,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSeatGrid() {
    return Center(
      child: Column(
        children: List.generate(6, (row) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(6, (col) {
              // Creating a gap in the middle
              if (col == 3) return const SizedBox(width: 24);

              final seatCol = col > 3 ? col - 1 : col;
              final seatId = '${String.fromCharCode(65 + row)}${seatCol + 1}';
              final isSelected = _selectedSeats.contains(seatId);

              // Randomly simulate some booked seats (pseudo-random based on id to remain consistent during rebuild)
              final isBooked = (seatId.hashCode % 5 == 0);

              return GestureDetector(
                onTap: isBooked ? null : () => _toggleSeat(seatId),
                child: Container(
                  margin: const EdgeInsets.all(4),
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isBooked
                        ? AppColors.darkAsh
                        : isSelected
                        ? AppColors.lightAsh
                        : Colors.transparent,
                    border: Border.all(
                      color: isBooked ? AppColors.darkAsh : AppColors.lightAsh,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Center(
                    child: Text(
                      seatId,
                      style: TextStyle(
                        fontSize: 10,
                        color: isBooked
                            ? AppColors.accent
                            : isSelected
                            ? AppColors.black
                            : AppColors.lightAsh,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              );
            }),
          );
        }),
      ),
    );
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _legendItem(Colors.transparent, AppColors.lightAsh, 'Available'),
        const SizedBox(width: 16),
        _legendItem(AppColors.lightAsh, AppColors.lightAsh, 'Selected'),
        const SizedBox(width: 16),
        _legendItem(AppColors.darkAsh, AppColors.darkAsh, 'Booked'),
      ],
    );
  }

  Widget _legendItem(Color color, Color borderColor, String label) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.accent),
        ),
      ],
    );
  }

  Widget _buildDraggableSheet() {
    final total = _selectedSeats.length * _ticketPrice;
    return DraggableScrollableSheet(
      controller: _sheetController,
      initialChildSize: 0.18,
      minChildSize: 0.18,
      maxChildSize: _selectedSeats.isEmpty ? 0.18 : 0.55,
      snap: true,
      snapSizes: _selectedSeats.isEmpty ? const [0.18] : const [0.18, 0.55],
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.darkAsh,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            physics: _selectedSeats.isEmpty
                ? const NeverScrollableScrollPhysics()
                : const ClampingScrollPhysics(),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.lightAsh.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Price',
                            style: TextStyle(color: AppColors.accent),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'GH₵${total.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: AnimatedBuilder(
                        animation: _sheetController,
                        builder: (context, child) {
                          final extent = _sheetController.isAttached
                              ? _sheetController.size
                              : 0.18;
                          final isExpanded = extent > 0.2;
                          return ElevatedButton(
                            onPressed: _selectedSeats.isEmpty
                                ? null
                                : () {
                                    if (isExpanded) {
                                      _sheetController.animateTo(
                                        0.18,
                                        duration: const Duration(
                                          milliseconds: 300,
                                        ),
                                        curve: Curves.easeOut,
                                      );
                                      setState(() {
                                        _selectedPaymentMethod = null;
                                      });
                                    } else {
                                      _sheetController.animateTo(
                                        0.55,
                                        duration: const Duration(
                                          milliseconds: 300,
                                        ),
                                        curve: Curves.easeOut,
                                      );
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: isExpanded
                                  ? AppColors.lightAsh
                                  : AppColors.red,
                            ),
                            child: Text(isExpanded ? 'Cancel' : 'Continue'),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Divider(color: AppColors.lightAsh),
                const SizedBox(height: 24),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _selectedPaymentMethod == 'momo'
                      ? _buildMomoForm(total)
                      : _selectedPaymentMethod == 'card'
                      ? _buildCardForm(total)
                      : _buildPaymentMethodsList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPaymentMethodsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Select Payment Method',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.white,
          ),
        ),
        const SizedBox(height: 16),
        _paymentOptionCard(
          context,
          icon: Icons.phone_android,
          title: 'Mobile Money',
          subtitle: 'MTN, Telecel, AT',
          onTap: () => setState(() => _selectedPaymentMethod = 'momo'),
        ),
        const SizedBox(height: 12),
        _paymentOptionCard(
          context,
          icon: Icons.credit_card,
          title: 'Debit Card',
          subtitle: 'Visa, Mastercard',
          onTap: () => setState(() => _selectedPaymentMethod = 'card'),
        ),
      ],
    );
  }

  Widget _buildMomoForm(double total) {
    return Form(
      key: _momoFormKey,
      child: Column(
        key: const ValueKey('momo'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColors.white),
                onPressed: () => setState(() => _selectedPaymentMethod = null),
              ),
              const Text(
                'Mobile Money',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone Number',
              hintText: '054 XXXXXXX',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter your phone number';
              }
              if (value.trim().length < 9) {
                return 'Please enter a valid phone number';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),
          _buildPayButton(total),
        ],
      ),
    );
  }

  Widget _buildCardForm(double total) {
    return Form(
      key: _cardFormKey,
      child: Column(
        key: const ValueKey('card'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColors.white),
                onPressed: () => setState(() => _selectedPaymentMethod = null),
              ),
              const Text(
                'Debit Card',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _cardNumberController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Card Number',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Required';
              }
              if (value.trim().length < 13) {
                return 'Invalid card number';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _expiryController,
                  keyboardType: TextInputType.datetime,
                  decoration: const InputDecoration(labelText: 'MM/YY'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Required';
                    if (!RegExp(r'^\d{2}\/\d{2}$').hasMatch(value.trim())) {
                      return 'MM/YY';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: _cvvController,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'CVV'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Required';
                    if (value.trim().length < 3) return 'Invalid';
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildPayButton(total),
        ],
      ),
    );
  }

  Widget _buildPayButton(double total) {
    return ElevatedButton(
      onPressed: _isProcessingPayment ? null : () => _processPayment(),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      child: _isProcessingPayment
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                color: AppColors.white,
                strokeWidth: 2,
              ),
            )
          : Text('Pay GH₵${total.toStringAsFixed(2)}'),
    );
  }

  Future<void> _processPayment() async {
    if (_selectedPaymentMethod == 'momo') {
      if (!_momoFormKey.currentState!.validate()) return;
    } else if (_selectedPaymentMethod == 'card') {
      if (!_cardFormKey.currentState!.validate()) return;
    }

    setState(() => _isProcessingPayment = true);

    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    setState(() => _isProcessingPayment = false);

    // Proceed with booking
    _bookTickets();
  }

  Widget _paymentOptionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.lightAsh.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.lightAsh.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.white),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.accent,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.accent),
          ],
        ),
      ),
    );
  }
}
