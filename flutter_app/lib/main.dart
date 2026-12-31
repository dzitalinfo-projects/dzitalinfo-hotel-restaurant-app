import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_provider.dart';
import 'services/api_service.dart';
import 'widgets/coupon_box.dart';
import 'dart:async';

// Reference Palette: Deep Navy + Warm Gold
const kNavy = Color(0xFF0B162C);
const kNavyLight = Color(0xFF162442);
const kGold = Color(0xFFF4C44E);
const kBg = Color(0xFFF6F7FB);

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: const RestaurantApp(),
    ),
  );
}

class RestaurantApp extends StatelessWidget {
  const RestaurantApp({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    return MaterialApp(
      title: app.companyName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: kBg,
        colorScheme: ColorScheme.fromSeed(seedColor: kGold, primary: kNavy, secondary: kGold),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}

// ============================================================================
//  1. LOGIN SCREEN (Mobile + OTP, Navy & Gold Design)
// ============================================================================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _mobileCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  bool _otpSent = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadDefaultBranch();
  }

  @override
  void dispose() {
    _mobileCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadDefaultBranch() async {
    try {
      final res = await ApiService.get({'transac': 'get', 'table': 'branches', 'condition': 'status'});
      if (mounted && res is List && res.isNotEmpty) {
        final first = Map<String, dynamic>.from(res.first);
        final name = first['name']?.toString() ?? 'MVInn Hotel';
        final addr = first['address']?.toString() ?? '';
        context.read<AppProvider>().setBranch(name, address: addr);
      }
    } catch (_) {}
  }

  Future<void> _sendOtp() async {
    final mobile = _mobileCtrl.text.trim();
    if (mobile.length < 10) {
      _msg('Enter a valid 10-digit mobile number');
      return;
    }
    setState(() => _loading = true);
    try {
      final res = await ApiService.post(
        {'transac': 'login_send_otp'},
        {'client_code': ApiService.defaultClientCode, 'mobile': mobile},
      );
      if (res['status'] == 'sent') {
        final otp = res['otp']?.toString() ?? '';
        if (otp.isNotEmpty) {
          await ApiService.sendOtpDirect(mobile, otp);
        }
        setState(() => _otpSent = true);
        _msg('OTP sent to your registered mobile');
      } else {
        _msg(res['message']?.toString() ?? 'Mobile not registered');
      }
    } catch (e) {
      _msg('Error: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _verifyOtp() async {
    final mobile = _mobileCtrl.text.trim();
    final otp = _otpCtrl.text.trim();
    if (otp.length < 4) {
      _msg('Enter the OTP');
      return;
    }
    setState(() => _loading = true);
    try {
      final res = await ApiService.post(
        {'transac': 'login_verify_otp'},
        {'client_code': ApiService.defaultClientCode, 'mobile': mobile, 'otp': otp},
      );
      if (res['status'] == 'ok') {
        final user = Map<String, dynamic>.from(res['data'] ?? {'mobile': mobile});
        user['login_name'] = user['name'] ?? mobile;
        if (!mounted) return;
        context.read<AppProvider>().setUser(user);
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ServiceSelectScreen()));
      } else {
        _msg(res['message']?.toString() ?? 'Invalid OTP');
      }
    } catch (e) {
      _msg('Error: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _msg(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final company = context.watch<AppProvider>().companyName;
    return Scaffold(
      backgroundColor: kNavy,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 28),
              const Icon(Icons.room_service, size: 58, color: kGold),
              const SizedBox(height: 12),
              Text(
                company,
                textAlign: TextAlign.center,
                style: const TextStyle(color: kGold, fontSize: 28, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              const Text('Good Food  •  Good Mood', style: TextStyle(color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 36),
              const Text('Welcome Back!', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text('Sign in with your registered mobile number', style: TextStyle(color: Colors.white60, fontSize: 13)),
              const SizedBox(height: 24),
              TextField(
                controller: _mobileCtrl,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                enabled: !_otpSent,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  counterStyle: const TextStyle(color: Colors.white38),
                  prefixIcon: const Icon(Icons.phone_android, color: kGold),
                  labelText: 'Mobile Number',
                  labelStyle: const TextStyle(color: Colors.white70),
                  filled: true,
                  fillColor: kNavyLight,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              if (_otpSent) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _otpCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    counterStyle: const TextStyle(color: Colors.white38),
                    prefixIcon: const Icon(Icons.lock_outline, color: kGold),
                    labelText: 'Enter OTP',
                    labelStyle: const TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: kNavyLight,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kGold,
                    foregroundColor: kNavy,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _loading ? null : (_otpSent ? _verifyOtp : _sendOtp),
                  child: _loading
                      ? const CircularProgressIndicator(color: kNavy)
                      : Text(
                          _otpSent ? 'Verify OTP & Login' : 'Send OTP',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                ),
              ),
              if (_otpSent)
                TextButton(
                  onPressed: _loading ? null : () => setState(() => _otpSent = false),
                  child: const Text('Change mobile number', style: TextStyle(color: Colors.white70)),
                ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _loading
                    ? null
                    : () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                child: const Text.rich(
                  TextSpan(
                    text: "Don't have an account? ",
                    style: TextStyle(color: Colors.white70),
                    children: [TextSpan(text: 'New Registration', style: TextStyle(color: kGold, fontWeight: FontWeight.bold))],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
//  2. NEW REGISTRATION SCREEN (Clean White Card with Gold Button)
// ============================================================================
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  bool _otpSent = false;
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _mobileCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  void _msg(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _sendOtp() async {
    final name = _nameCtrl.text.trim();
    final mobile = _mobileCtrl.text.trim();
    if (name.isEmpty || mobile.length < 10) {
      _msg('Enter your full name and 10-digit mobile number');
      return;
    }
    setState(() => _loading = true);
    try {
      final res = await ApiService.post(
        {'transac': 'register_send_otp'},
        {'client_code': ApiService.defaultClientCode, 'name': name, 'mobile': mobile},
      );
      if (res['status'] == 'sent') {
        final otp = res['otp']?.toString() ?? '';
        if (otp.isNotEmpty) {
          await ApiService.sendOtpDirect(mobile, otp);
        }
        setState(() => _otpSent = true);
        _msg('OTP sent to your mobile');
      } else {
        _msg(res['message']?.toString() ?? 'Could not send OTP');
      }
    } catch (e) {
      _msg('Error: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _verifyAndRegister() async {
    final name = _nameCtrl.text.trim();
    final mobile = _mobileCtrl.text.trim();
    final otp = _otpCtrl.text.trim();
    if (otp.length < 4) {
      _msg('Enter the OTP');
      return;
    }
    setState(() => _loading = true);
    try {
      final res = await ApiService.post(
        {'transac': 'register_verify_otp'},
        {'client_code': ApiService.defaultClientCode, 'name': name, 'mobile': mobile, 'otp': otp},
      );
      if (res['status'] == 'ok') {
        final user = Map<String, dynamic>.from(res['data'] ?? {'name': name, 'mobile': mobile});
        user['login_name'] = user['name'] ?? mobile;
        if (!mounted) return;
        context.read<AppProvider>().setUser(user);
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const ServiceSelectScreen()), (_) => false);
      } else {
        _msg(res['message']?.toString() ?? 'Invalid OTP');
      }
    } catch (e) {
      _msg('Error: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kNavy,
      appBar: AppBar(
        backgroundColor: kNavy,
        foregroundColor: Colors.white,
        title: const Text('Create Account'),
        elevation: 0,
      ),
      body: Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Join us for a delightful dining experience', style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 24),
            TextField(
              controller: _nameCtrl,
              enabled: !_otpSent,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.person_outline, color: kNavy),
                labelText: 'Full Name',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _mobileCtrl,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              enabled: !_otpSent,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.phone_android, color: kNavy),
                labelText: 'Mobile Number',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            if (_otpSent) ...[
              const SizedBox(height: 14),
              TextField(
                controller: _otpCtrl,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock_outline, color: kNavy),
                  labelText: 'Enter OTP',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kGold,
                  foregroundColor: kNavy,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _loading ? null : (_otpSent ? _verifyAndRegister : _sendOtp),
                child: _loading
                    ? const CircularProgressIndicator(color: kNavy)
                    : Text(
                        _otpSent ? 'Verify OTP & Register' : 'Send OTP',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Already have an account? Login', style: TextStyle(color: kNavy, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
//  3. SERVICE SELECT SCREEN (Restaurant vs Hotel)
// ============================================================================
class ServiceSelectScreen extends StatelessWidget {
  const ServiceSelectScreen({super.key});

  Future<void> _select(BuildContext context, String mod) async {
    await context.read<AppProvider>().setModule(mod);
    if (!context.mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainShell()));
  }

  @override
  Widget build(BuildContext context) {
    final company = context.watch<AppProvider>().companyName;
    return Scaffold(
      backgroundColor: kNavy,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.room_service, size: 52, color: kGold),
              const SizedBox(height: 10),
              Text(company, style: const TextStyle(color: kGold, fontSize: 26, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              const Text('Select Service', style: TextStyle(color: Colors.white70, fontSize: 15)),
              const SizedBox(height: 30),
              Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(18),
                  leading: const CircleAvatar(backgroundColor: kGold, child: Icon(Icons.restaurant, color: kNavy)),
                  title: const Text('Restaurant', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: kNavy)),
                  subtitle: const Text('Browse categories, add to cart & place orders'),
                  trailing: const Icon(Icons.chevron_right, color: kNavy),
                  onTap: () => _select(context, 'rest'),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(18),
                  leading: const CircleAvatar(backgroundColor: kNavy, child: Icon(Icons.hotel, color: kGold)),
                  title: const Text('Hotel', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: kNavy)),
                  subtitle: const Text('Rooms, bookings & room service'),
                  trailing: const Icon(Icons.chevron_right, color: kNavy),
                  onTap: () => _select(context, 'hotel'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
//  4. MAIN SHELL (Left-Side Drawer + Navy AppBar + Bottom Navigation)
// ============================================================================
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  Future<void> _doLogout() async {
    await context.read<AppProvider>().logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final pages = [
      DashboardPage(onNavigate: (i) => setState(() => _index = i)),
      const MenuPage(),
      CartPage(onOrderPlaced: () => setState(() => _index = 3)),
      const MyOrdersPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: kNavy,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(app.companyName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kGold)),
            Text(
              app.module == 'rest' ? 'Restaurant' : 'Hotel',
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => setState(() => _index = 2),
            icon: Badge(
              backgroundColor: kGold,
              textColor: kNavy,
              isLabelVisible: app.cartCount > 0,
              label: Text('${app.cartCount}', style: const TextStyle(fontWeight: FontWeight.bold)),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: SafeArea(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(18, 18, 12, 18),
                color: kNavy,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 26,
                          backgroundColor: kGold,
                          child: Icon(Icons.person, color: kNavy, size: 30),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                app.user?['name']?.toString() ?? app.user?['login_name']?.toString() ?? 'Guest',
                                style: const TextStyle(color: kGold, fontSize: 17, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                app.user?['mobile']?.toString() ?? '',
                                style: const TextStyle(color: Colors.white70, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white70),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: kNavyLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: kGold.withValues(alpha: 0.45)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${app.companyName} • ${app.branch}',
                              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              setState(() => _index = 1);
                            },
                            child: const Text('Order Now >', style: TextStyle(color: kGold, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  children: [
                    _drawerNavTile(Icons.home_outlined, 'Home', 0),
                    _drawerNavTile(Icons.receipt_long_outlined, 'My Orders', 3),
                    _drawerNavTile(Icons.favorite_border, 'Favorites', 1, badgeText: 'Soon'),
                    _drawerNavTile(Icons.shopping_cart_outlined, 'My Cart', 2, badgeCount: app.cartCount),
                    _drawerNavTile(Icons.local_offer_outlined, 'Offers', 1, badgeText: 'NEW'),
                    _drawerNavTile(Icons.location_on_outlined, 'Address', 4),
                    _drawerNavTile(Icons.credit_card_outlined, 'Payment Methods', 4),
                    _drawerNavTile(Icons.settings_outlined, 'Settings', 4),
                    _drawerNavTile(Icons.support_agent_outlined, 'Help and Support', 4),
                  ],
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text('Log Out', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(context);
                  _doLogout();
                },
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: Text('App Version 1.0.0', style: TextStyle(fontSize: 11, color: Colors.black45)),
              ),
            ],
          ),
        ),
      ),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: kGold.withValues(alpha: 0.35),
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: kNavy), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.restaurant_menu), selectedIcon: Icon(Icons.restaurant_menu, color: kNavy), label: 'Menu'),
          NavigationDestination(icon: Icon(Icons.shopping_cart_outlined), selectedIcon: Icon(Icons.shopping_cart, color: kNavy), label: 'Cart'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long, color: kNavy), label: 'Orders'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person, color: kNavy), label: 'Master'),
        ],
      ),
    );
  }

  Widget _drawerNavTile(
    IconData icon,
    String title,
    int targetIndex, {
    int badgeCount = 0,
    String? badgeText,
  }) {
    final active = _index == targetIndex && title != 'Favorites' && title != 'Offers';
    return ListTile(
      dense: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      leading: Icon(icon, color: active ? kNavy : Colors.black54),
      title: Text(
        title,
        style: TextStyle(
          color: active ? kNavy : Colors.black87,
          fontWeight: active ? FontWeight.bold : FontWeight.w500,
        ),
      ),
      tileColor: active ? kGold.withValues(alpha: 0.22) : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (badgeCount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              margin: const EdgeInsets.only(right: 4),
              decoration: const BoxDecoration(color: kNavy, shape: BoxShape.circle),
              child: Text('$badgeCount', style: const TextStyle(color: kGold, fontSize: 11, fontWeight: FontWeight.bold)),
            )
          else if (badgeText != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              margin: const EdgeInsets.only(right: 4),
              decoration: BoxDecoration(color: kGold.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(10)),
              child: Text(badgeText, style: const TextStyle(color: kNavy, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          const Icon(Icons.chevron_right, size: 18, color: Colors.black38),
        ],
      ),
      onTap: () {
        Navigator.pop(context);
        if (title == 'Favorites' || title == 'Offers') {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$title coming soon')));
          return;
        }
        setState(() => _index = targetIndex);
      },
    );
  }
}

// ============================================================================
//  5. DASHBOARD PAGE (No Sales / Receipts — Reference Design)
// ============================================================================
class DashboardPage extends StatefulWidget {
  final void Function(int) onNavigate;
  const DashboardPage({super.key, required this.onNavigate});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<dynamic> _specialItems = [];

  @override
  void initState() {
    super.initState();
    _loadSpecialMenu();
  }

  Future<void> _loadSpecialMenu() async {
    final branch = context.read<AppProvider>().branch;
    try {
      final res = await ApiService.get({
        'transac': 'get',
        'table': 'items',
        'condition': 'get_active_items',
        'branch': branch,
      });
      if (mounted && res is List) {
        setState(() => _specialItems = res.take(8).toList());
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: kNavy,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Delicious Food\nGreat Times!',
                      style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, height: 1.2),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kGold,
                        foregroundColor: kNavy,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      onPressed: () => widget.onNavigate(1),
                      icon: const Text('Order Now', style: TextStyle(fontWeight: FontWeight.bold)),
                      label: const Icon(Icons.arrow_forward, size: 16),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.dinner_dining, size: 72, color: kGold),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _quickTile(Icons.restaurant, 'Order Now', () => widget.onNavigate(1)),
            _quickTile(Icons.receipt_long, 'My Orders', () => widget.onNavigate(3)),
            _quickTile(Icons.shopping_cart, 'Cart', () => widget.onNavigate(2)),
            _quickTile(Icons.settings, 'Master', () => widget.onNavigate(4)),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Our Special Menu', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: kNavy)),
            TextButton(
              onPressed: () => widget.onNavigate(1),
              child: const Text('View All →', style: TextStyle(color: kNavy, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        SizedBox(
          height: 168,
          child: _specialItems.isEmpty
              ? const Center(child: Text('Tap Menu to browse items', style: TextStyle(color: Colors.grey)))
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _specialItems.length,
                  itemBuilder: (_, idx) {
                    final item = Map<String, dynamic>.from(_specialItems[idx]);
                    return Container(
                      width: 155,
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.black12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 62,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: kGold.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.fastfood, color: kNavy, size: 32),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item['item_name']?.toString() ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: kNavy),
                          ),
                          const Spacer(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('₹${item['item_price']}', style: const TextStyle(fontWeight: FontWeight.w800, color: kNavy)),
                              InkWell(
                                onTap: () => app.addToCart(item),
                                child: const CircleAvatar(
                                  radius: 14,
                                  backgroundColor: kNavy,
                                  child: Icon(Icons.add, color: kGold, size: 16),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: kNavyLight, borderRadius: BorderRadius.circular(16)),
          child: Row(
            children: [
              const Icon(Icons.local_dining, color: kGold, size: 42),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Good Food... Good Mood...', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text('Freshly prepared at ${app.companyName}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _quickTile(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 78,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.black12)),
              child: Icon(icon, color: kNavy, size: 24),
            ),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: kNavy), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
//  6. MENU PAGE (Category Pills + 2-Column Grid)
// ============================================================================
class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  List<dynamic> _groups = [];
  List<dynamic> _items = [];
  String _selectedGroup = 'All';
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final branch = context.read<AppProvider>().branch;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final g = await ApiService.get({
        'transac': 'get',
        'table': 'groups',
        'condition': 'get_active_groups',
        'branch': branch,
      });
      final i = await ApiService.get({
        'transac': 'get',
        'table': 'items',
        'condition': 'get_active_items',
        'branch': branch,
      });
      if (!mounted) return;
      setState(() {
        _groups = g is List ? g : [];
        _items = i is List ? i : [];
        if (_items.isEmpty && i is Map && i['message'] != null) {
          _error = i['message'].toString();
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Failed to load menu: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final categories = ['All', ..._groups.map((g) => g['item_name'].toString())];
    final filtered = _selectedGroup == 'All'
        ? _items
        : _items.where((i) => (i['group'] ?? i['group_name']) == _selectedGroup).toList();

    return Column(
      children: [
        Container(
          color: kNavy,
          height: 54,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: categories.length,
            itemBuilder: (_, idx) {
              final cat = categories[idx];
              final sel = _selectedGroup == cat;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  selectedColor: kGold,
                  backgroundColor: kNavyLight,
                  label: Text(cat, style: TextStyle(color: sel ? kNavy : Colors.white, fontWeight: FontWeight.w600)),
                  selected: sel,
                  onSelected: (_) => setState(() => _selectedGroup = cat),
                ),
              );
            },
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
                          const SizedBox(height: 10),
                          ElevatedButton(onPressed: _load, child: const Text('Retry')),
                        ],
                      ),
                    )
                  : filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('No menu items found.'),
                              const SizedBox(height: 10),
                              ElevatedButton(onPressed: _load, child: const Text('Reload')),
                            ],
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.all(12),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 0.88,
                          ),
                          itemCount: filtered.length,
                          itemBuilder: (_, idx) {
                            final item = Map<String, dynamic>.from(filtered[idx]);
                            final name = item['item_name'].toString();
                            final cartItem = app.cart.where((c) => c.itemName == name).toList();
                            final qty = cartItem.isNotEmpty ? cartItem.first.qty : 0;

                            return Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: Colors.black12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: 68,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: kGold.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(Icons.restaurant, color: kNavy, size: 32),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: kNavy)),
                                  Text(item['group']?.toString() ?? 'General', maxLines: 1, style: const TextStyle(fontSize: 11, color: Colors.black45)),
                                  const Spacer(),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('₹${item['item_price']}', style: const TextStyle(fontWeight: FontWeight.w800, color: kNavy)),
                                      qty == 0
                                          ? InkWell(
                                              onTap: () => app.addToCart(item),
                                              child: const CircleAvatar(
                                                radius: 15,
                                                backgroundColor: kNavy,
                                                child: Icon(Icons.add, color: kGold, size: 18),
                                              ),
                                            )
                                          : Row(
                                              children: [
                                                InkWell(
                                                  onTap: () => app.updateQty(name, -1),
                                                  child: const CircleAvatar(radius: 12, backgroundColor: kGold, child: Icon(Icons.remove, size: 14, color: kNavy)),
                                                ),
                                                Padding(
                                                  padding: const EdgeInsets.symmetric(horizontal: 6),
                                                  child: Text('$qty', style: const TextStyle(fontWeight: FontWeight.bold)),
                                                ),
                                                InkWell(
                                                  onTap: () => app.updateQty(name, 1),
                                                  child: const CircleAvatar(radius: 12, backgroundColor: kNavy, child: Icon(Icons.add, size: 14, color: kGold)),
                                                ),
                                              ],
                                            ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
        ),
      ],
    );
  }
}

// ============================================================================
//  7. CART & CHECKOUT PAGE (Default Table/Service = App, Hidden on UI)
// ============================================================================
class CartPage extends StatefulWidget {
  final VoidCallback onOrderPlaced;
  const CartPage({super.key, required this.onOrderPlaced});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  static const bool _hideAppAndRoomAtCheckout = true;
  final _tableCtrl = TextEditingController(text: 'App');
  final _roomCtrl = TextEditingController();
  bool _submitting = false;
  AppliedCoupon? _coupon;

  @override
  void dispose() {
    _tableCtrl.dispose();
    _roomCtrl.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    final app = context.read<AppProvider>();
    if (app.cart.isEmpty) return;
    setState(() => _submitting = true);
    final orderRef = 'ORD-${DateTime.now().millisecondsSinceEpoch}';
    final mobile = app.user?['mobile']?.toString() ?? '';
    final customerName = (app.user?['name'] ?? app.user?['login_name'] ?? '').toString();

    final payload = app.cart
        .map((c) => {
              'table_name': _tableCtrl.text.trim(),
              'service_type_name': 'App',
              'room_no': _roomCtrl.text.trim(),
              'mobile': mobile,
              'customer_name': customerName,
              'group_name': c.groupName,
              'item_name': c.itemName,
              'item_qty': c.qty,
              'item_price': c.price,
              'remark_prod': c.remark,
              'coupon_code': _coupon?.code ?? '',
              'coupon_discount': _coupon?.discountFor(app.cartTotal) ?? 0,
            })
        .toList();

    try {
      final res = await ApiService.post({
        'transac': 'insert_kot',
        'service_type_name': 'App',
        'order_ref': orderRef,
        'branch': app.branch,
        'username': customerName.isNotEmpty ? customerName : 'AppUser',
        'room_no': _roomCtrl.text.trim(),
        'mobile': mobile,
        'customer_name': customerName,
      }, payload);

      if (res['status'] == 'success') {
        _coupon = null;
        app.clearCart();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Order Placed: $orderRef')));
        widget.onOrderPlaced();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    if (app.cart.isEmpty) {
      return const Center(child: Text('Your cart is empty.', style: TextStyle(color: Colors.grey)));
    }
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: app.cart.length + 1,
            itemBuilder: (_, idx) {
              if (idx == 0) {
                return CouponBox(
                  applied: _coupon,
                  subtotal: app.cartTotal,
                  mobile: app.user?['mobile']?.toString() ?? '',
                  onChanged: (v) => setState(() => _coupon = v),
                );
              }
              final c = app.cart[idx - 1];
              return Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text(c.itemName, style: const TextStyle(fontWeight: FontWeight.bold, color: kNavy))),
                          Text('₹${(c.price * c.qty).toStringAsFixed(2)}', style: const TextStyle(color: kNavy, fontWeight: FontWeight.w800)),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              decoration: const InputDecoration(hintText: 'Special note'),
                              onChanged: (v) => app.updateRemark(c.itemName, v),
                            ),
                          ),
                          IconButton(icon: const Icon(Icons.remove_circle_outline, color: kNavy), onPressed: () => app.updateQty(c.itemName, -1)),
                          Text('${c.qty}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          IconButton(icon: const Icon(Icons.add_circle, color: kNavy), onPressed: () => app.updateQty(c.itemName, 1)),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
          child: Column(
            children: [
              if (!_hideAppAndRoomAtCheckout) ...[
                Row(
                  children: [
                    Expanded(child: TextField(controller: _tableCtrl, decoration: const InputDecoration(labelText: 'Table', border: OutlineInputBorder()))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: _roomCtrl, decoration: const InputDecoration(labelText: 'Room (opt)', border: OutlineInputBorder()))),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Amount', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: kNavy)),
                  Text('₹${(app.cartTotal - (_coupon?.discountFor(app.cartTotal) ?? 0)).toStringAsFixed(2)}',style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kNavy)),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kGold,
                    foregroundColor: kNavy,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _submitting ? null : _placeOrder,
                  child: Text(_submitting ? 'Placing Order...' : 'Place Order', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

Future<bool> showOtpCancelDialog({
  required BuildContext context,
  required String branch,
  required String mobile,
  required String orderRef,
  int? kotId,
  String? itemName,
  String clientCode = ApiService.defaultClientCode,
}) async {
  final isItem = kotId != null && kotId > 0;
  final otpCtrl = TextEditingController();
  final reasonCtrl = TextEditingController();
  Timer? timer;

  try {
    final okResult = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: false,
      builder: (dialogCtx) {
        bool sending = false;
        bool verifying = false;
        bool otpSent = false;
        bool closed = false;
        int cooldown = 0;
        String? err;

        void startTimer(void Function(void Function()) setState) {
          timer?.cancel();
          cooldown = 30;
          timer = Timer.periodic(const Duration(seconds: 1), (t) {
            if (closed || !dialogCtx.mounted) {
              t.cancel();
              return;
            }
            if (cooldown <= 1) {
              t.cancel();
              setState(() => cooldown = 0);
            } else {
              setState(() => cooldown -= 1);
            }
          });
        }

        void closeDialog(bool value) {
          if (closed) return;
          closed = true;
          timer?.cancel();
          if (dialogCtx.mounted) {
            Navigator.of(dialogCtx, rootNavigator: true).pop(value);
          }
        }

        return StatefulBuilder(
          builder: (ctx, setState) {
            Future<void> sendOtp() async {
              setState(() {
                sending = true;
                err = null;
              });
              try {
                final res = await ApiService.post(
                  {'transac': 'login_send_otp'},
                  {'client_code': clientCode, 'mobile': mobile},
                );
                if (closed || !ctx.mounted) return;
                if (res['status'] == 'sent') {
                  final otp = res['otp']?.toString() ?? '';
                  if (otp.isNotEmpty) {
                    await ApiService.sendOtpDirect(mobile, otp);
                  }
                  if (closed || !ctx.mounted) return;
                  setState(() => otpSent = true);
                  startTimer(setState);
                } else {
                  setState(() => err = res['message']?.toString() ?? 'Could not send OTP');
                }
              } catch (e) {
                if (!closed && ctx.mounted) setState(() => err = '$e');
              } finally {
                if (!closed && ctx.mounted) setState(() => sending = false);
              }
            }

            Future<void> verifyAndCancel() async {
              final otp = otpCtrl.text.trim();
              if (otp.length < 4) {
                setState(() => err = 'Enter the OTP sent to $mobile');
                return;
              }
              setState(() {
                verifying = true;
                err = null;
              });
              try {
                final verifyRes = await ApiService.post(
                  {'transac': 'login_verify_otp'},
                  {'client_code': clientCode, 'mobile': mobile, 'otp': otp},
                );
                if (closed || !ctx.mounted) return;
                if (verifyRes['status'] != 'ok') {
                  setState(() => err = verifyRes['message']?.toString() ?? 'Invalid OTP');
                  return;
                }

                final otpToken = verifyRes['token']?.toString() ?? '';
                final params = <String, String>{
                  'transac': 'self_order_cancel',
                  'order_ref': orderRef,
                  'branch': branch,
                  'mobile': mobile,
                  'client_code': clientCode,
                  'remark_prod': reasonCtrl.text.trim().isEmpty
                      ? 'Cancelled by customer via OTP'
                      : reasonCtrl.text.trim(),
                  if (isItem) 'kot_id': kotId.toString(),
                };

                final cancelRes = await ApiService.post(
                  {...params, 'otp_token': otpToken},
                  {'otp_token': otpToken, 'mobile': mobile, 'order_ref': orderRef},
                );
                if (closed || !ctx.mounted) return;

                if (cancelRes['status'] == 'cancelled') {
                  closeDialog(true);
                } else {
                  setState(() => err = cancelRes['message']?.toString() ?? 'Cancellation not allowed');
                }
              } catch (e) {
                if (!closed && ctx.mounted) setState(() => err = '$e');
              } finally {
                if (!closed && ctx.mounted) setState(() => verifying = false);
              }
            }

            return AlertDialog(
              title: Text(isItem ? 'Cancel ${itemName ?? 'Item'}' : 'Cancel Order $orderRef'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Verify OTP sent to $mobile before cancelling.'),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: (sending || cooldown > 0) ? null : sendOtp,
                      child: Text(
                        sending
                            ? 'Sending OTP...'
                            : cooldown > 0
                                ? 'Resend in ${cooldown}s'
                                : otpSent
                                    ? 'Resend OTP'
                                    : 'Send OTP',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: otpCtrl,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: const InputDecoration(
                        labelText: 'Enter OTP',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: reasonCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Reason (optional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    if (err != null) ...[
                      const SizedBox(height: 8),
                      Text(err!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: verifying ? null : () => closeDialog(false),
                  child: const Text('Keep Order'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                  onPressed: verifying ? null : verifyAndCancel,
                  child: Text(verifying ? 'Cancelling...' : 'Verify & Cancel'),
                ),
              ],
            );
          },
        );
      },
    );
    return okResult ?? false;
  } finally {
    timer?.cancel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      otpCtrl.dispose();
      reasonCtrl.dispose();
    });
  }
}

// ============================================================================
//  8. MY ORDERS PAGE (Filtered by Mobile + Status Filter Chips + Invoice)
// ============================================================================
class MyOrdersPage extends StatefulWidget {
  const MyOrdersPage({super.key});

  @override
  State<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage> {
  List<dynamic> _orders = [];
  String _filter = 'All';
  bool _loading = false;
  Timer? _tickTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _load();
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    super.dispose();
  }

  int _secondsLeft(Map<String, dynamic> o) {
    final raw = (o['created_at'] ?? o['order_created_at'] ?? '').toString().trim();
    if (raw.isEmpty) return 0;
    var dt = DateTime.tryParse(raw.replaceFirst(' ', 'T'));
    if (dt == null) return 0;
    // Backend MySQL NOW() / IST vs UTC fallback: if future by >5s, treat as UTC
    if (dt.isAfter(_now.add(const Duration(seconds: 5)))) {
      final utcDt = DateTime.tryParse('${raw.replaceFirst(' ', 'T')}Z');
      if (utcDt != null) dt = utcDt.toLocal();
    }
    return (60 - _now.difference(dt).inSeconds).clamp(0, 60);
  }

  bool _isAcceptedByKitchen(Map<String, dynamic> o) {
    final krs = int.tryParse(o['kot_running_status']?.toString() ?? '0') ?? 0;
    final ks = int.tryParse(o['kot_status']?.toString() ?? '0') ?? 0;
    final acceptedFlag = (o['is_accepted'] ?? o['accepted'] ?? '').toString().toLowerCase();
    final statusText = (o['order_status'] ?? o['status'] ?? o['kot_status_text'] ?? '').toString().toLowerCase();

    if (acceptedFlag == '1' || acceptedFlag == 'true' || acceptedFlag == 'yes') return true;
    if (ks == 1 && krs != 5 && krs != 6) return true;
    if (krs >= 2 && krs != 5 && krs != 6) return true;
    if (statusText.contains('accept') || statusText.contains('prepar') || statusText.contains('kitchen') || statusText.contains('cook')) {
      return true;
    }
    return false;
  }

  bool _canCancelOrder(Map<String, dynamic> o, String status) {
    if (status != 'Pending') return false;
    if (_isAcceptedByKitchen(o)) return false;
    return _secondsLeft(o) > 0;
  }

  String _resolveStatus(Map<String, dynamic> o) {
    final ks = int.tryParse(o['kot_status']?.toString() ?? '0') ?? 0;
    final krs = int.tryParse(o['kot_running_status']?.toString() ?? '0') ?? 0;
    if ((ks == 0 || ks == 1) && (krs == 5 || krs == 6)) return 'Cancelled';
    if (ks == 1 && krs != 5) return 'Success';
    return 'Pending';
  }

  Color _statusColor(String status) {
    if (status == 'Success') return Colors.green;
    if (status == 'Cancelled') return Colors.red;
    return Colors.orange;
  }

  Future<void> _load() async {
    final app = context.read<AppProvider>();
    final mobile = app.user?['mobile']?.toString() ?? '';
    setState(() => _loading = true);
    try {
      final res = await ApiService.get({
        'transac': 'get',
        'table': 'kot_orders',
        'branch': app.branch,
        'mobile': mobile,
      });
      setState(() => _orders = res is List ? res : []);
    } catch (_) {
      setState(() => _orders = []);
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filter == 'All'
        ? _orders
        : _orders.where((raw) => _resolveStatus(Map<String, dynamic>.from(raw)) == _filter).toList();

    return Column(
      children: [
        Container(
          color: kNavy,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: ['All', 'Pending', 'Success', 'Cancelled'].map((tab) {
              final sel = _filter == tab;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  selectedColor: kGold,
                  backgroundColor: kNavyLight,
                  label: Text(tab, style: TextStyle(color: sel ? kNavy : Colors.white, fontWeight: FontWeight.w600, fontSize: 12)),
                  selected: sel,
                  onSelected: (_) => setState(() => _filter = tab),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : filtered.isEmpty
                  ? const Center(child: Text('No orders found.'))
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: filtered.length,
                        itemBuilder: (_, idx) {
                          final o = Map<String, dynamic>.from(filtered[idx]);
                          final status = _resolveStatus(o);
                          final color = _statusColor(status);
                          return Card(
                            color: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: kGold.withValues(alpha: 0.25),
                                child: const Icon(Icons.receipt_long, color: kNavy),
                              ),
                             title: Text(
                                o['order_ref']?.toString() ?? '-',
                                style: const TextStyle(fontWeight: FontWeight.bold, color: kNavy),
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text('Table: ${o['table_name'] ?? '-'} • ${o['created_at'] ?? '-'}\n₹${o['total'] ?? 0}'),
                              isThreeLine: true,
                              trailing: Builder(
                                builder: (_) {
                                  final secsLeft = _secondsLeft(o);
                                  final showCancel = _canCancelOrder(o, status);
                                  return Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: color.withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: color),
                                        ),
                                        child: Text(
                                          showCancel ? '$status • ${secsLeft}s' : status,
                                          style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      if (showCancel) ...[
                                        const SizedBox(width: 4),
                                        InkWell(
                                          borderRadius: BorderRadius.circular(8),
                                          onTap: () async {
                                            final app = context.read<AppProvider>();
                                            final mobile = app.user?['mobile']?.toString() ?? '';
                                            final ok = await showOtpCancelDialog(
                                              context: context,
                                              branch: app.branch,
                                              mobile: mobile,
                                              orderRef: o['order_ref']?.toString() ?? '',
                                            );
                                            if (ok && mounted) {
                                              await Future<void>.delayed(const Duration(milliseconds: 120));
                                              if (mounted) _load();
                                            }
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: Colors.red.withValues(alpha: 0.1),
                                              borderRadius: BorderRadius.circular(8),
                                              border: Border.all(color: Colors.red),
                                            ),
                                            child: const Text(
                                              'Cancel',
                                              style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ),
                                      ],
                                      const SizedBox(width: 2),
                                      const Icon(Icons.chevron_right, color: kNavy, size: 18),
                                    ],
                                  );
                                },
                              ),
                              onTap: () async {
                                final changed = await Navigator.push<bool>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => InvoiceDetailsPage(
                                      orderRef: o['order_ref']?.toString() ?? '',
                                      initialStatus: status,
                                    ),
                                  ),
                                );
                                if (changed == true && mounted) _load();
                              },
                            ),
                          );
                        },
                      ),
                    ),
        ),
      ],
    );
  }
}

// ============================================================================
//  9. INVOICE DETAILS PAGE (Uses Company Name from Branches Table)
// ============================================================================
class InvoiceDetailsPage extends StatefulWidget {
  final String orderRef;
  final String initialStatus;

  const InvoiceDetailsPage({super.key, required this.orderRef, required this.initialStatus});

  @override
  State<InvoiceDetailsPage> createState() => _InvoiceDetailsPageState();
}

class _InvoiceDetailsPageState extends State<InvoiceDetailsPage> {
  Map<String, dynamic>? _invoice;
  bool _loading = true;
  String? _error;
  Timer? _tickTimer;
  DateTime _now = DateTime.now();
final Set<int> _selectedKotIds = {};
  bool _bulkCancelling = false;

  @override
  void initState() {
    super.initState();
    _loadInvoice();
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    super.dispose();
  }

  int _invoiceSecondsLeft() {
    final d = _invoice?['kot_date']?.toString() ?? '';
    final t = _invoice?['kot_time']?.toString() ?? '00:00:00';
    if (d.isEmpty) return 0;
    final dt = DateTime.tryParse('${d}T$t');
    if (dt == null) return 0;
    return (60 - _now.difference(dt).inSeconds).clamp(0, 60);
  }

  Future<void> _loadInvoice() async {
    final mobile = context.read<AppProvider>().user?['mobile']?.toString() ?? '';
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ApiService.get({
        'transac': 'get_order_invoice',
        'order_ref': widget.orderRef,
        'mobile': mobile,
      });
      if (res is Map<String, dynamic> && res['status'] == 'ok') {
        setState(() => _invoice = res);
      } else {
        setState(() => _error = res['message']?.toString() ?? 'Could not load invoice');
      }
    } catch (e) {
      setState(() => _error = 'Error: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Color _statusColor(String s) {
    final v = s.toLowerCase();
    if (v == 'success') return Colors.green;
    if (v == 'cancelled') return Colors.red;
    return Colors.orange;
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final statusRaw = _invoice?['order_status']?.toString() ?? widget.initialStatus;
    final statusLabel = statusRaw.isNotEmpty ? '${statusRaw[0].toUpperCase()}${statusRaw.substring(1).toLowerCase()}' : widget.initialStatus;
    final statusColor = _statusColor(statusLabel);

    final company = _invoice?['company'] is Map ? Map<String, dynamic>.from(_invoice!['company']) : <String, dynamic>{};
    final items = _invoice?['items'] is List ? (_invoice!['items'] as List) : [];
    double num_(dynamic v) => double.tryParse('$v') ?? 0;
final live = items.where((i) => '${i['kot_running_status']}' != '5').toList();
final code = live.isEmpty ? '' : '${live.first['coupon_code'] ?? ''}';
final grand = num_(_invoice?['grand_total']);
final discount = code.isEmpty ? 0.0 : num_(live.first['coupon_discount']).clamp(0.0, grand).toDouble();

    return Scaffold(
      appBar: AppBar(title: Text('Invoice • ${widget.orderRef}'), backgroundColor: kNavy, foregroundColor: Colors.white),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              company['company_name']?.toString() ?? app.companyName,
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kNavy),
                            ),
                            if ((company['address'] ?? app.companyAddress).toString().isNotEmpty)
                              Text('${company['address'] ?? app.companyAddress}'),
                            if ((company['proprietor_mobile'] ?? '').toString().isNotEmpty)
                              Text('Phone: ${company['proprietor_mobile']}'),
                            if ((company['gstin_number'] ?? '').toString().isNotEmpty)
                              Text('GSTIN: ${company['gstin_number']}'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Order: ${widget.orderRef}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: statusColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: statusColor),
                                  ),
                                  child: Text(statusLabel, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text('Customer: ${_invoice?['customer_name'] ?? '-'}'),
                            Text('Mobile: ${_invoice?['mobile'] ?? '-'}'),
                            Text('Table: ${_invoice?['table_name'] ?? '-'}  •  Date: ${_invoice?['kot_date'] ?? ''} ${_invoice?['kot_time'] ?? ''}'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Order Items', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: kNavy)),
                            const Divider(),
                            ...items.map((raw) {
                              final it = Map<String, dynamic>.from(raw);
                              final krs = int.tryParse(it['kot_running_status']?.toString() ?? '0') ?? 0;
                              final isCancelled = krs == 5;
                              final secs = _invoiceSecondsLeft();
                              final canCancelItem = statusLabel == 'Pending' && !isCancelled && krs < 2 && secs > 0;
                              final kotId = int.tryParse(it['id']?.toString() ?? '');

                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                                child: Row(
                                  children: [
                                    if (statusLabel == 'Pending' && !isCancelled && krs < 2 && secs > 0 && kotId != null)
                                      Checkbox(
                                        value: _selectedKotIds.contains(kotId),
                                        visualDensity: VisualDensity.compact,
                                        onChanged: (checked) {
                                          setState(() {
                                            if (checked == true) {
                                              _selectedKotIds.add(kotId);
                                            } else {
                                              _selectedKotIds.remove(kotId);
                                            }
                                          });
                                        },
                                      ),
                                    Expanded(
                                      child: Text(
                                        '${it['item_name'] ?? ''}  (${it['item_qty'] ?? 0} x ₹${it['item_price'] ?? 0})',
                                        style: TextStyle(
                                          decoration: isCancelled ? TextDecoration.lineThrough : null,
                                          color: isCancelled ? Colors.red : Colors.black87,
                                        ),
                                      ),
                                    ),
                                    if (isCancelled)
                                      const Text('Cancelled', style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold))
                                    else ...[
                                      Text('₹${it['total_amount'] ?? 0}', style: const TextStyle(fontWeight: FontWeight.w600)),
                                      if (canCancelItem && kotId != null)
                                        TextButton(
                                          onPressed: () async {
                                            final mobile = app.user?['mobile']?.toString() ?? '';
                                            final ok = await showOtpCancelDialog(
                                              context: context,
                                              branch: app.branch,
                                              mobile: mobile,
                                              orderRef: widget.orderRef,
                                              kotId: kotId,
                                              itemName: it['item_name']?.toString(),
                                            );
                                            if (ok && mounted) {
                                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                                if (mounted) _loadInvoice();
                                              });
                                            }
                                          },
                                          child: Text('Cancel (${secs}s)', style: const TextStyle(color: Colors.red, fontSize: 12)),
                                        ),
                                    ],
                                  ],
                                ),
                              );
                            }),
                            const Divider(),
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Subtotal'), Text('₹${_invoice?['subtotal'] ?? 0}')]),
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Tax'), Text('₹${_invoice?['tax_total'] ?? 0}')]),
                            if (discount > 0)
  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Coupon ($code)'), Text('-₹${discount.toStringAsFixed(2)}')]),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Grand Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: kNavy)),
                                Text('₹${(grand - discount).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: kNavy)),
                              ],
                            ),
                            if (statusLabel == 'Pending' && _invoiceSecondsLeft() > 0 && _selectedKotIds.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                                  onPressed: _bulkCancelling
                                      ? null
                                      : () async {
                                          final mobile = app.user?['mobile']?.toString() ?? '';
                                          final ids = _selectedKotIds.toList();
                                          setState(() => _bulkCancelling = true);
                                          try {
                                            for (final id in ids) {
                                              final ok = await showOtpCancelDialog(
                                                context: context,
                                                branch: app.branch,
                                                mobile: mobile,
                                                orderRef: widget.orderRef,
                                                kotId: id,
                                                itemName: '${ids.length} selected item(s)',
                                              );
                                              if (!ok) break;
                                            }
                                            if (mounted) {
                                              _selectedKotIds.clear();
                                              _loadInvoice();
                                            }
                                          } finally {
                                            if (mounted) setState(() => _bulkCancelling = false);
                                          }
                                        },
                                  child: Text(_bulkCancelling ? 'Cancelling...' : 'Cancel Selected Items (${_selectedKotIds.length})'),
                                ),
                              ),
                            ],
                            if (statusLabel == 'Pending' && _invoiceSecondsLeft() > 0) ...[
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red, side: const BorderSide(color: Colors.red)),
                                  onPressed: () async {
                                    final mobile = app.user?['mobile']?.toString() ?? '';
                                    final ok = await showOtpCancelDialog(
                                      context: context,
                                      branch: app.branch,
                                      mobile: mobile,
                                      orderRef: widget.orderRef,
                                    );
                                    if (ok && mounted) {
                                      WidgetsBinding.instance.addPostFrameCallback((_) {
                                        if (mounted) Navigator.pop(context, true);
                                      });
                                    }
                                  },
                                  child: Text('Cancel Whole Order (${_invoiceSecondsLeft()}s)'),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}

// ============================================================================
//  10. MASTER / PROFILE PAGE (Navy Header + Branch & Module Switcher)
// ============================================================================
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  List<dynamic> _branches = [];

  @override
  void initState() {
    super.initState();
    ApiService.get({'transac': 'get', 'table': 'branches', 'condition': 'status'}).then((res) {
      if (mounted && res is List) setState(() => _branches = res);
    }).catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    return ListView(
      padding: const EdgeInsets.all(0),
      children: [
        Container(
          color: kNavy,
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
          child: Column(
            children: [
              const CircleAvatar(radius: 36, backgroundColor: kGold, child: Icon(Icons.person, color: kNavy, size: 42)),
              const SizedBox(height: 12),
              Text(
                app.user?['name']?.toString() ?? app.user?['login_name']?.toString() ?? 'Guest',
                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(app.user?['mobile']?.toString() ?? '', style: const TextStyle(color: Colors.white70)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Active Module', style: TextStyle(fontWeight: FontWeight.bold, color: kNavy)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      selectedColor: kGold,
                      label: const Text('Restaurant'),
                      selected: app.module == 'rest',
                      onSelected: (_) => app.setModule('rest'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      selectedColor: kGold,
                      label: const Text('Hotel'),
                      selected: app.module == 'hotel',
                      onSelected: (_) => app.setModule('hotel'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Text('Select Branch / Company', style: TextStyle(fontWeight: FontWeight.bold, color: kNavy)),
              const SizedBox(height: 6),
              ..._branches.map((b) => Card(
                    color: Colors.white,
                    child: ListTile(
                      title: Text(b['name'].toString(), style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: (b['address'] ?? '').toString().isNotEmpty ? Text(b['address'].toString()) : null,
                      trailing: app.branch == b['name'] ? const Icon(Icons.check_circle, color: kNavy) : null,
                      onTap: () => app.setBranch(b['name'].toString(), address: b['address']?.toString() ?? ''),
                    ),
                  )),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                  onPressed: () async {
                    await app.logout();
                    if (!context.mounted) return;
                    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}