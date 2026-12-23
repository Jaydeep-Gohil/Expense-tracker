import 'package:flutter/material.dart';

import '../constants/color.dart';
import '../widgets/back_record_button_bar.dart';
import '../widgets/labeled_dropdown_field.dart';

class RecordTransactionStep2Screen extends StatefulWidget {
  const RecordTransactionStep2Screen({super.key});

  @override
  State<RecordTransactionStep2Screen> createState() =>
      _RecordTransactionStep2ScreenState();
}

class _RecordTransactionStep2ScreenState
    extends State<RecordTransactionStep2Screen> {
  final _formKey = GlobalKey<FormState>();

  // Selected values
  String selectedAccount = 'HDFC Bank';
  String selectedParty = 'Shree Laxman';
  String selectedProject = 'Voops';
  String selectedCategory = 'Marketing';

  // Dropdown options mapped to their prefix icons
  final Map<String, IconData> accountOptions = const {
    'HDFC Bank': Icons.account_balance_wallet_outlined,
    'SBI Bank': Icons.account_balance_outlined,
    'Cash': Icons.payments_outlined,
  };

  final Map<String, IconData> partyOptions = const {
    'Shree Laxman': Icons.domain_outlined,
    'Acme Corp': Icons.business_outlined,
    'John Doe': Icons.person_outline,
  };

  final Map<String, IconData> projectOptions = const {
    'None': Icons.folder_open_outlined,
    'Voops': Icons.folder_open_outlined,
    'Website Redesign': Icons.folder_open_outlined,
    'Mobile App': Icons.folder_open_outlined,
  };

  final Map<String, IconData> categoryOptions = const {
    'None': Icons.category_outlined,
    'Marketing': Icons.category_outlined,
    'Development': Icons.category_outlined,
    'Design': Icons.category_outlined,
  };

  void submitTransaction() {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Transaction saved successfully!'),
      ),
    );
    Navigator.popUntil(context, (route) => route.isFirst);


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
            Expanded(
              child: Padding(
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
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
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

                      // TITLE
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

                      // SUBTITLE
                      const Text(
                        'Add a new transaction to your records.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Gray_palette.gray7,
                        ),
                      ),

                      const Spacer(flex: 3),

                      // ACCOUNT DROPDOWN
                      LabeledDropdownField(
                        label: 'Account',
                        isRequired: true,
                        value: selectedAccount,
                        options: accountOptions,
                        onChanged: (value) =>
                            setState(() => selectedAccount = value),
                      ),

                      const SizedBox(height: 16),

                      // PARTY DROPDOWN
                      LabeledDropdownField(
                        label: 'Party',
                        isRequired: true,
                        value: selectedParty,
                        options: partyOptions,
                        onChanged: (value) =>
                            setState(() => selectedParty = value),
                      ),

                      const SizedBox(height: 16),

                      // PROJECT DROPDOWN
                      LabeledDropdownField(
                        label: 'Project',
                        value: selectedProject,
                        options: projectOptions,
                        onChanged: (value) =>
                            setState(() => selectedProject = value),
                      ),

                      const SizedBox(height: 16),

                      // CATEGORY DROPDOWN
                      LabeledDropdownField(
                        label: 'Category',
                        value: selectedCategory,
                        options: categoryOptions,
                        onChanged: (value) =>
                            setState(() => selectedCategory = value),
                      ),

                      const Spacer(flex: 4),

                      // BACK & RECORD BUTTONS
                      BackRecordButtonBar(
                        onBack: () => Navigator.maybePop(context),
                        onRecord: submitTransaction,
                      ),

                      const Spacer(flex: 1),
                    ],
                  ),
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
