import '../core/update_text.dart';
import '../widgets/hold_bar.dart';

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
      return local(context,'Please enter your $label');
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
          content: UpdateText(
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
      messenger.showSnackBar(SnackBar(content: UpdateText(error.toString())));
      navigator.popUntil((route) => route.isFirst);
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(
          content: UpdateText('Could not save your booking. Try again.'),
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
      appBar: AppBar(
        title: const UpdateText('Your details'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(48),
          child: HoldBar(),
        ),
      ),
      body: booking.selectedCount == 0 && !_isSaving
          ? const Center(child: UpdateText('Hold ended. Go back to select seats.'))
          : Center(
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
                          decoration: InputDecoration(
                            labelText: local(context,'Full name'),
                            prefixIcon: Icon(Icons.person_outline),
                            border: OutlineInputBorder(),
                          ),
                          validator: (x){final msg=Validators.name(x);return msg==null?null:local(context,msg);},
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _phoneController,
                          enabled: !_isSaving,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: local(context,'Phone number'),
                            hintText: local(context,'+964 750 123 4567'),
                            prefixIcon: Icon(Icons.phone_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (x){final msg=Validators.phone(x);return msg==null?null:local(context,msg);},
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
                                  value: Formatters.currency(
                                    booking.totalPrice,
                                  ),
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
                                label: const Center(child: UpdateText('FIB')),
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
                                label: const Center(child: UpdateText('FastPay')),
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
                            labelText: local(context,'$_selectedPayment number'),
                            hintText: _selectedPayment == 'FIB'
                                ? local(context,'Enter your FIB account or phone number')
                                : local(context,'Enter your FastPay number'),
                            prefixIcon: const Icon(
                              Icons.account_balance_outlined,
                            ),
                            border: const OutlineInputBorder(),
                          ),
                          validator: (value) => _validateRequired(
                            value,
                            '$_selectedPayment number',
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _cardIdController,
                          enabled: !_isSaving,
                          keyboardType: TextInputType.text,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            labelText: local(context,'$_selectedPayment card ID'),
                            hintText: local(context,'Enter your $_selectedPayment card ID'),
                            prefixIcon: const Icon(Icons.credit_card_outlined),
                            border: const OutlineInputBorder(),
                          ),
                          validator: (value) => _validateRequired(
                            value,
                            '$_selectedPayment card ID',
                          ),
                        ),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed:
                              _isSaving || booking.busy || booking.seconds == 0
                              ? null
                              : _submit,
                          child: _isSaving
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const UpdateText('Confirm booking'),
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
    final style = Theme.of(context).textTheme.bodyLarge
        ?.copyWith(fontWeight: bold ? FontWeight.w800 : FontWeight.w400);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        UpdateText(label, style: style),
        UpdateText(value, style: style),
      ],
    );
  }
}
