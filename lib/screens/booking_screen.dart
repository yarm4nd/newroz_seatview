import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/exceptions.dart';
import '../core/formatters.dart';
import '../core/validators.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import 'tickets_screen.dart';

/// Step 4: enter name, phone, and payment details, then confirm the booking.
class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _bankNumberController = TextEditingController();
  final _cardIdController = TextEditingController();
  String _selectedPayment = 'FIB';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      _nameController.text = user.name;
      _phoneController.text = user.phone;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _bankNumberController.dispose();
    _cardIdController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your $label';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final booking = context.read<BookingProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _isSaving = true);
    try {
      await booking.confirmBooking(
        name: _nameController.text,
        phone: _phoneController.text,
      );
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Booking confirmed via $_selectedPayment (${_bankNumberController.text.trim()}). Enjoy the match!',
          ),
        ),
      );
      await navigator.pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const TicketsScreen()),
        (route) => route.isFirst,
      );
    } on SeatAlreadyBookedException catch (error) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(error.toString())));
      navigator.popUntil((route) => route.isFirst);
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Could not save your booking. Try again.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = context.watch<BookingProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Your details')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _nameController,
                    enabled: !_isSaving,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Full name',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                    validator: Validators.name,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phoneController,
                    enabled: !_isSaving,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Phone number',
                      hintText: '+964 750 123 4567',
                      prefixIcon: Icon(Icons.phone_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: Validators.phone,
                  ),
                  const SizedBox(height: 24),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _SummaryRow(
                            label: 'Seats',
                            value: '${booking.selectedCount}',
                          ),
                          const SizedBox(height: 8),
                          _SummaryRow(
                            label: 'Total',
                            value: Formatters.currency(booking.totalPrice),
                            bold: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('FIB')),
                          selected: _selectedPayment == 'FIB',
                          onSelected: _isSaving
                              ? null
                              : (_) => setState(() {
                                  _selectedPayment = 'FIB';
                                  _bankNumberController.clear();
                                  _cardIdController.clear();
                                }),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('FastPay')),
                          selected: _selectedPayment == 'FastPay',
                          onSelected: _isSaving
                              ? null
                              : (_) => setState(() {
                                  _selectedPayment = 'FastPay';
                                  _bankNumberController.clear();
                                  _cardIdController.clear();
                                }),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _bankNumberController,
                    enabled: !_isSaving,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: '$_selectedPayment number',
                      hintText: _selectedPayment == 'FIB'
                          ? 'Enter your FIB account or phone number'
                          : 'Enter your FastPay number',
                      prefixIcon: const Icon(Icons.account_balance_outlined),
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        _validateRequired(value, '$_selectedPayment number'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _cardIdController,
                    enabled: !_isSaving,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: '$_selectedPayment card ID',
                      hintText: 'Enter your $_selectedPayment card ID',
                      prefixIcon: const Icon(Icons.credit_card_outlined),
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        _validateRequired(value, '$_selectedPayment card ID'),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _isSaving ? null : _submit,
                    child: _isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : const Text('Confirm booking'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge?.copyWith(
          fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
        );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}
