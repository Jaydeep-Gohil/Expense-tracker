import 'package:expense_tracker/constants/color.dart';
import 'package:expense_tracker/widgets/field_label.dart';
import 'package:flutter/material.dart';

import '../widgets/custom_dropdown_field.dart';
import '../widgets/custome_text_field.dart';

class AddAccountScreen extends StatefulWidget {
  const AddAccountScreen({super.key});

  @override
  State<AddAccountScreen> createState() => _AddAccountScreenState();
}

class _AddAccountScreenState extends State<AddAccountScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController =
  TextEditingController();

  final TextEditingController balanceController =
  TextEditingController();

  String selectedCurrency = 'Cash';

  final List<Map<String, String>> currencyList = [
    {'code': 'Cash', 'symbol': '💵'},
    {'code': 'Bank', 'symbol': '🏦'},
    {'code': 'Card', 'symbol': '💳'},
    {'code': 'Wallet', 'symbol': '👛'},
    {'code': 'Other', 'symbol': '📁'},

  ];

  void addAccount() {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Account Added successfully!'),
      ),
    );
    Navigator.pop(context);
  }

  @override
  void dispose() {
    nameController.dispose();
    balanceController.dispose();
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
            // TOP SPACING
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),

                    // BACK BUTTON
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

                    const SizedBox(height: 100),

                    // TITLE
                    const Text(
                      'Add Account',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: BrandColor.brand1,
                        letterSpacing: -0.5,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // SUBTITLE
                    const Text(
                      'Add bank or wallet account to track transactions.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Gray_palette.gray7,
                      ),
                    ),

                    const SizedBox(height: 75),

                    // BANK NAME
                    FieldLabel(text: 'Name',isRequired: true,),

                    const SizedBox(height: 8),
                    CustomTextField(
                      controller: nameController,
                      hintText: 'HDFC Bank',
                      prefixIcon: Icons.domain_outlined,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter Bank name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 22),

                    // DROPDOWN
                    FieldLabel(text: 'Kind',isRequired: true,),
                    const SizedBox(height: 8),
                    CustomDropdownField<String>(
                      value: selectedCurrency,
                      prefixWidget: Text(
                        currencyList.firstWhere(
                              (c) => c['code'] == selectedCurrency,
                        )['symbol']!,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: BrandColor.brand1,
                        ),
                      ),
                      items: currencyList.map((currency) {
                        return DropdownMenuItem<String>(
                          value: currency['code'],
                          child: Text(currency['code']!),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            selectedCurrency = value;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 22),

                    FieldLabel(text: 'Opening Balance',isRequired: true,),

                    const SizedBox(height: 8),
                    CustomTextField(
                      keyboardType: TextInputType.number,
                      controller: balanceController,
                      hintText: '10,000 INR',
                      prefixIcon: Icons.currency_rupee,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter Balance';
                        }
                        final cleaned = value.trim().replaceAll(',', '');
                        if (double.tryParse(cleaned) == null) {
                          return 'Please enter a valid number';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 75),

                    // ADD Account BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: addAccount,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: BrandColor.brand1,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Add Account',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // MOUNTAIN BANNER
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