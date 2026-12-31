import 'dart:math';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AppliedCoupon {
  final String code;
  final String type; // 'percentage' or 'amount'
  final double value;

  const AppliedCoupon(this.code, this.type, this.value);

  // Same formula as validate_coupon in rest-api.php, so it follows cart changes
  double discountFor(double subtotal) {
    final d = type == 'percentage' ? subtotal * value / 100 : min(value, subtotal);
    return (d * 100).round() / 100;
  }
}

class CouponBox extends StatefulWidget {
  final AppliedCoupon? applied;
  final double subtotal;
  final String mobile;
  final ValueChanged<AppliedCoupon?> onChanged;

  const CouponBox({
    super.key,
    required this.applied,
    required this.subtotal,
    required this.mobile,
    required this.onChanged,
  });

  @override
  State<CouponBox> createState() => _CouponBoxState();
}

class _CouponBoxState extends State<CouponBox> {
  final _ctrl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final code = _ctrl.text.trim().toUpperCase();
    if (code.isEmpty) {
      setState(() => _error = 'Enter a coupon code');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ApiService.get({
        'transac': 'validate_coupon',
        'code': code,
        'subtotal': widget.subtotal.toString(),
        'mobile': widget.mobile,
      });
      if (!mounted) return;
      if (res['status'] == 'ok') {
        widget.onChanged(AppliedCoupon(
          res['code'].toString(),
          res['discount_type'].toString(),
          double.tryParse(res['discount_value'].toString()) ?? 0,
        ));
      } else {
        setState(() => _error = res['message']?.toString() ?? 'Invalid coupon');
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not validate coupon');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.applied;
    if (c != null) {
      return Card(
        color: Colors.white,
        child: ListTile(
          leading: const Icon(Icons.local_offer, color: Colors.green),
          title: Text('${c.code} applied', style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('You save ₹${c.discountFor(widget.subtotal).toStringAsFixed(2)}'),
          trailing: TextButton(
            onPressed: () {
              _ctrl.clear();
              widget.onChanged(null);
            },
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ),
      );
    }
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _ctrl,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Enter coupon code',
                  errorText: _error,
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: _loading ? null : _apply,
              child: Text(_loading ? '...' : 'Apply'),
            ),
          ],
        ),
      ),
    );
  }
}