import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_provider.dart';

// CHANGE THIS: put the real hotel phone number
const _supportPhone = '+91 9876543210';

class DrawerInfoPage extends StatelessWidget {
  final String title; // 'Address', 'Payment Methods' or 'Help and Support'
  const DrawerInfoPage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final List<Widget> rows;

    if (title == 'Address') {
      rows = [_row(Icons.location_on, app.companyName, '${app.companyAddress}')];
          } else if (title == 'Settings') {
      rows = [
        _row(Icons.person, 'My account', '${app.user?['name'] ?? ''}\n${app.user?['mobile'] ?? ''}'),
        Card(
          color: Colors.white,
          child: ListTile(
            leading: const Icon(Icons.room_service, color: Color(0xFF0B162C)),
            title: const Text('Service', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Restaurant'),
                  selected: app.module == 'rest',
                  onSelected: (_) => app.setModule('rest'),
                ),
                ChoiceChip(
                  label: const Text('Hotel'),
                  selected: app.module == 'hotel',
                  onSelected: (_) => app.setModule('hotel'),
                ),
              ],
            ),
          ),
        ),
        _row(Icons.store, 'Branch', '${app.branch}\n${app.companyAddress}'),
        _row(Icons.info_outline, 'App version', '1.0.0'),
      ];
    } else if (title == 'Payment Methods') {
      // CHANGE THIS: keep only the methods your hotel really accepts
      rows = [
        _row(Icons.payments, 'Cash', 'Pay at the counter'),
        _row(Icons.qr_code, 'UPI', 'Pay at the counter'),
      ];
    } else {
      rows = [
        _row(Icons.phone, 'Call us', _supportPhone),
        _row(Icons.cancel_outlined, 'Cancel an order', 'My Orders > Cancel, within 60 seconds, before the kitchen accepts it'),
        _row(Icons.local_offer_outlined, 'Use an offer', 'Copy the code in Offers and apply it in Cart'),
      ];
    }

        return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...rows,
      ],
    );
  }

  Widget _row(IconData icon, String heading, String text) => Card(
        color: Colors.white,
        child: ListTile(
          leading: Icon(icon, color: const Color(0xFF0B162C)),
          title: Text(heading, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(text),
        ),
      );
}