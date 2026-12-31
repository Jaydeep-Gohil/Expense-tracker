import 'package:flutter/material.dart';

import '../constants/color.dart';
import '../providers/app_state.dart';
import '../screens/account_profile_screen.dart';
import '../screens/categories_screen.dart';
import '../screens/members_screen.dart';

class DashboardDrawer extends StatelessWidget {
  const DashboardDrawer({super.key});

  void _openPage(BuildContext context, Widget page) {
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: MediaQuery.of(context).size.width * 0.78,
      backgroundColor: Colors.white,
      child: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
            // DRAWER HEADER
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: BrandColor.brand1,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Voops',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: BrandColor.brand1,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),

            const Divider(),

            // MANAGEMENT SECTION
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 18, 20, 10),
              child: Text(
                'MANAGEMENT',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                  letterSpacing: 1,
                ),
              ),
            ),

            ListTile(
              leading: const Icon(
                Icons.category_outlined,
                color: BrandColor.brand1,
              ),
              title: const Text('Categories'),
              trailing: const Icon(Icons.chevron_right, size: 20),
              onTap: () => _openPage(context, const CategoriesScreen()),
            ),

            ListTile(
              leading: const Icon(
                Icons.people_outline,
                color: BrandColor.brand1,
              ),
              title: const Text('Members'),
              trailing: const Icon(Icons.chevron_right, size: 20),
              onTap: () => _openPage(context, const MembersScreen()),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Divider(),
            ),

            // PERSONAL SECTION
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 10),
              child: Text(
                'PERSONAL',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                  letterSpacing: 1,
                ),
              ),
            ),

            ListTile(
              leading: const Icon(
                Icons.person_outline,
                color: BrandColor.brand1,
              ),
              title: const Text('Account / Profile'),
              trailing: const Icon(Icons.chevron_right, size: 20),
              onTap: () => _openPage(context, const AccountProfileScreen()),
            ),

            ListTile(
              leading: const Icon(
                Icons.logout,
                color: BrandColor.brand11,
              ),
              title: const Text(
                'Sign Out',
                style: TextStyle(color: BrandColor.brand11),
              ),
              onTap: () async {
                Navigator.pop(context);
                await AppScope.read(context).signOut();
              },
            ),

            const Spacer(),

            const Divider(),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Voops  •  labs.sylvorn.com',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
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
