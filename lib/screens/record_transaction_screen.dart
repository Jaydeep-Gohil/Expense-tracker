import 'package:flutter/material.dart';

import '../constants/color.dart';
import 'record_transaction_step2_screen.dart';
import '../widgets/custome_text_field.dart';
import '../widgets/field_label.dart';

class RecordTransactionScreen extends StatefulWidget {
  final String initialTransactionType;

  const RecordTransactionScreen({
    super.key,
    this.initialTransactionType = 'Income',
  });

  @override
  State<RecordTransactionScreen> createState() => _RecordTransactionScreenState();
}

class _RecordTransactionScreenState extends State<RecordTransactionScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController amountController =
  TextEditingController();
  final TextEditingController dateController =
  TextEditingController();
  final TextEditingController descriptionController =
  TextEditingController();

  // 'Income' or 'Expense'
  String transactionType = 'Income';

  @override
  void initState() {
    super.initState();
    transactionType =
        widget.initialTransactionType == 'Expense' ? 'Expense' : 'Income';
  }

  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  String _formatDate(DateTime date) {
    final day = date.day;
    String suffix;
    if (day >= 11 && day <= 13) {
      suffix = 'th';
    } else {
      switch (day % 10) {
        case 1:
          suffix = 'st';
          break;
        case 2:
          suffix = 'nd';
          break;
        case 3:
          suffix = 'rd';
          break;
        default:
          suffix = 'th';
      }
    }
    return '$day$suffix ${_monthNames[date.month - 1]} ${date.year}';
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: BrandColor.brand1,
              onPrimary: Colors.white,
              onSurface: BrandColor.brand1,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        dateController.text = _formatDate(picked);
      });
    }
  }

  void proceedToNext() {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const RecordTransactionStep2Screen(),
      ),
    );
  }

  @override
  void dispose() {
    amountController.dispose();
    dateController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                children: [
            //SPACED
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),

                      //BACK BUTTON
                      GestureDetector(
                        onTap: () => Navigator.maybePop(context),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(
                              Icons.chevron_left,
                              color: BrandColor.brand1,
                              size: 22,
                            ),
                            SizedBox(width: 2),
                            Text(
                              'Back',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: BrandColor.brand1,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Spacer(flex: 2),

                      //TITLE
                      const Text(
                        'Record Transaction',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: BrandColor.brand1,
                          letterSpacing: -0.5,
                        ),
                      ),

                      const SizedBox(height: 6),

                      //SUBTITLE
                      const Text(
                        'Add a new transaction to your records.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Gray_palette.gray7,
                        ),
                      ),

                      const Spacer(flex: 3),

                      //INCOME / EXPENSE TOGGLE BUTTONS
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  transactionType = 'Income';
                                });
                              },
                              child: Container(
                                height: 48,
                                decoration: BoxDecoration(
                                  color: transactionType == 'Income'
                                      ? BrandColor.brand6
                                      : Gray_palette.gray2,
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.arrow_circle_down_outlined,
                                      color: transactionType == 'Income'
                                          ? Colors.white
                                          : Gray_palette.gray7,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Income',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: transactionType == 'Income'
                                            ? Colors.white
                                            : Gray_palette.gray7,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  transactionType = 'Expense';
                                });
                              },
                              child: Container(
                                height: 48,
                                decoration: BoxDecoration(
                                  color: transactionType == 'Expense'
                                      ? BrandColor.brand11
                                      : Gray_palette.gray2,
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.arrow_circle_up_outlined,
                                      color: transactionType == 'Expense'
                                          ? Colors.white
                                          : Gray_palette.gray7,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Expense',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: transactionType == 'Expense'
                                            ? Colors.white
                                            : Gray_palette.gray7,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      //AMOUNT FIELD
                      const FieldLabel(text: 'Amount', isRequired: true),
                      const SizedBox(height: 6),
                      CustomTextField(
                        controller: amountController,
                        hintText: '18,000 INR',
                        prefixIcon: Icons.currency_rupee,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter amount';
                          }
                          final cleaned = value.trim().replaceAll(',', '');
                          final parsed = double.tryParse(cleaned);
                          if (parsed == null || parsed <= 0) {
                            return 'Please enter a valid amount';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      //DATE PICKER FIELD
                      const FieldLabel(text: 'Occured On', isRequired: true),
                      const SizedBox(height: 6),
                      GestureDetector(
                        onTap: () => _selectDate(context),
                        child: AbsorbPointer(
                          child: CustomTextField(
                            controller: dateController,
                            hintText: 'Select Date',
                            prefixIcon: Icons.calendar_today_outlined,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please select a date';
                              }
                              return null;
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      //DESCRIPTION FIELD
                      const FieldLabel(text: 'Description', isRequired: false),
                      const SizedBox(height: 6),
                      CustomTextField(
                        controller: descriptionController,
                        hintText: 'Phase-1 Payment',
                        prefixIcon: Icons.article_outlined,
                      ),

                      const Spacer(flex: 4),

                      //NEXT BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: proceedToNext,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: BrandColor.brand1,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Next',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      const Spacer(flex: 1),
                    ],
                  ),
                ),
              ),
            ),

            //MOUNTAIN BANNER
            Image.asset(
              'assets/images/mountain_banner.png',
              width: double.infinity,
              fit: BoxFit.fill,
            ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}