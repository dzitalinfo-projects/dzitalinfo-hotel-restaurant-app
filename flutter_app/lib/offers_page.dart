import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/app_provider.dart';
import 'services/api_service.dart';

const _navy = Color(0xFF0B162C);
const _gold = Color(0xFFF4C44E);

class OffersPage extends StatefulWidget {
  const OffersPage({super.key});

  @override
  State<OffersPage> createState() => _OffersPageState();
}

class _OffersPageState extends State<OffersPage> {
  List<dynamic> _coupons = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final mobile = context.read<AppProvider>().user?['mobile']?.toString() ?? '';
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ApiService.get({'transac': 'my_coupons', 'mobile': mobile});
      if (!mounted) return;
      if (res is Map && res['status'] == 'ok') {
        _coupons = res['coupons'] is List ? res['coupons'] : [];
      } else {
        _error = res is Map ? res['message']?.toString() : 'Could not load offers';
      }
    } catch (e) {
      _error = 'Error: $e';
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Offers'), backgroundColor: _navy, foregroundColor: Colors.white),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: TextButton(onPressed: _load, child: Text('$_error\nTap to retry', textAlign: TextAlign.center)))
              : _coupons.isEmpty
                  ? const Center(child: Text('No offers for your number now.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _coupons.length,
                      itemBuilder: (_, i) {
                        final c = Map<String, dynamic>.from(_coupons[i]);
                        final code = '${c['code']}';
                        final off = c['discount_type'] == 'percentage' ? '${c['discount_value']}% OFF' : '₹${c['discount_value']} OFF';
                        final validTo = '${c['valid_to'] ?? ''}';
                        return Card(
                          color: Colors.white,
                          child: ListTile(
                            leading: const CircleAvatar(backgroundColor: _gold, child: Icon(Icons.local_offer, color: _navy)),
                            title: Text(off, style: const TextStyle(fontWeight: FontWeight.bold, color: _navy)),
                            subtitle: Text('Code: $code${validTo.isEmpty ? '' : '\nValid till $validTo'}'),
                            trailing: TextButton(
                              child: const Text('Copy'),
                              onPressed: () async {
                                await Clipboard.setData(ClipboardData(text: code));
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$code copied. Use it in Cart.')));
                              },
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}