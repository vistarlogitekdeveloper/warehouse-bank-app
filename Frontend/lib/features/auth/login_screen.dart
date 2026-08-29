import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/theme/vistar_tokens.dart';
import '../../core/widgets/vistar_components.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailCtrl = TextEditingController(text: 'operations@vistar.in');
  final TextEditingController _passwordCtrl = TextEditingController(text: '••••••••');
  UserRole _selectedRole = UserRole.operationsManager;
  bool _rememberMe = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      final auth = context.read<AuthProvider>();
      await auth.login(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text.trim(),
        role: _selectedRole,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: VistarTokens.getBg(context),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth > 900;

          if (isDesktop) {
            return Row(
              children: [
                // 1) Left Art Panel (1.05fr)
                Expanded(
                  flex: 11,
                  child: _buildLeftArtPanel(context),
                ),

                // Vertical hairline divider
                Container(width: 1, color: VistarTokens.getLine(context)),

                // 2) Right Form Panel (0.95fr)
                Expanded(
                  flex: 9,
                  child: _buildRightFormPanel(auth.isLoading),
                ),
              ],
            );
          } else {
            // Mobile Stacked View
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
                child: Column(
                  children: [
                    _buildMobileBrandHeader(),
                    const SizedBox(height: 24),
                    _buildRightFormPanel(auth.isLoading, isMobile: true),
                  ],
                ),
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildLeftArtPanel(BuildContext context) {
    return Container(
      color: VistarTokens.getBg(context),
      child: Stack(
        children: [
          // Aurora radial glow 1
          Positioned(
            left: -80,
            top: -60,
            child: Container(
              width: 550,
              height: 550,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    VistarTokens.purple.withValues(alpha: 0.28),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Aurora radial glow 2
          Positioned(
            right: 0,
            bottom: -60,
            child: Container(
              width: 500,
              height: 500,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    VistarTokens.orange.withValues(alpha: 0.18),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Huge rotated faint S-mark watermark
          Positioned(
            right: -120,
            top: 100,
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.12,
                child: Transform.rotate(
                  angle: 8 * math.pi / 180,
                  child: Image.asset(
                    VistarTokens.logoMark,
                    width: 700,
                    height: 700,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),

          // Content overlay
          Padding(
            padding: const EdgeInsets.fromLTRB(48, 48, 48, 48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Wordmark Brand Header
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: VistarTokens.surface,
                        borderRadius: BorderRadius.circular(VistarTokens.rSm),
                        border: Border.all(color: VistarTokens.line),
                      ),
                      child: Image.asset(
                        VistarTokens.logoMark,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ViStar',
                          style: VistarTokens.display(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        Text(
                          'Industrial Warehouse Banking',
                          style: VistarTokens.body(
                            fontSize: 11,
                            color: VistarTokens.txt3,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // Pitch Headline with Ribbon Accent
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const VistarPill(
                      label: 'ENTERPRISE WAREHOUSE SYSTEM',
                      color: VistarTokens.pink,
                    ),
                    const SizedBox(height: 18),
                    RichText(
                      text: TextSpan(
                        style: VistarTokens.display(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          color: VistarTokens.txt,
                          letterSpacing: -0.8,
                        ),
                        children: [
                          const TextSpan(text: 'Intelligent Real-Time\n'),
                          TextSpan(
                            text: 'Warehouse Bank',
                            style: TextStyle(
                              foreground: Paint()
                                ..shader = VistarTokens.ribbonHorizontal.createShader(
                                  const Rect.fromLTWH(0.0, 0.0, 320.0, 50.0),
                                ),
                            ),
                          ),
                          const TextSpan(text: ' & Space Logistics.'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Comprehensive property management, space banking, 16-point compliance audits, and instant broker-owner connectivity.',
                      style: VistarTokens.body(
                        fontSize: 15,
                        color: VistarTokens.txt2,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),

                // 3 Stat Figures
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: VistarTokens.surface.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(VistarTokens.r),
                    border: Border.all(color: VistarTokens.line),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildStatItem('6,75,000+', 'Total Sq. Ft.'),
                      ),
                      Container(width: 1, height: 36, color: VistarTokens.line),
                      Expanded(
                        child: _buildStatItem('100%', 'Verified Sites'),
                      ),
                      Container(width: 1, height: 36, color: VistarTokens.line),
                      Expanded(
                        child: _buildStatItem('5 Zones', 'National Hubs'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String val, String label) {
    return Column(
      children: [
        Text(
          val,
          style: VistarTokens.display(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: VistarTokens.pink,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: VistarTokens.body(fontSize: 11, color: VistarTokens.txt3),
        ),
      ],
    );
  }

  Widget _buildMobileBrandHeader() {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: VistarTokens.surface,
            borderRadius: BorderRadius.circular(VistarTokens.r),
            border: Border.all(color: VistarTokens.line),
          ),
          child: Image.asset(VistarTokens.logoMark, fit: BoxFit.contain),
        ),
        const SizedBox(height: 12),
        Text(
          'ViStar Warehouse Bank',
          style: VistarTokens.display(
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          'Sign in to access property management',
          style: VistarTokens.body(color: VistarTokens.txt3, fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildRightFormPanel(bool isLoading, {bool isMobile = false}) {
    return Container(
      color: isMobile ? Colors.transparent : VistarTokens.getBg2(context),
      alignment: Alignment.center,
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 0 : 48,
          vertical: 36,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (!isMobile)
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: VistarTokens.getSurface(context),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: VistarTokens.getLine(context)),
                            ),
                            child: Image.asset(VistarTokens.logoMark, fit: BoxFit.contain),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Operations Portal',
                            style: VistarTokens.body(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: VistarTokens.getText3(context),
                            ),
                          ),
                        ],
                      )
                    else
                      const SizedBox.shrink(),
                    const VistarThemeSwitcher(isCompact: true),
                  ],
                ),
                const SizedBox(height: 16),

                Text(
                  'Sign In',
                  style: VistarTokens.display(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: VistarTokens.getText(context),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Select your operational role and credentials below.',
                  style: VistarTokens.body(
                    fontSize: 13,
                    color: VistarTokens.txt3,
                  ),
                ),

                const SizedBox(height: 24),

                // Role Picker Grid
                Text(
                  'SELECT ROLE',
                  style: VistarTokens.body(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: VistarTokens.txt3,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 10),

                _buildRolePickerGrid(),

                const SizedBox(height: 20),

                // Email Field
                VistarTextField(
                  controller: _emailCtrl,
                  label: 'Work Email Address',
                  hintText: 'name@vistar.in',
                  prefixIcon: const Icon(Icons.email_outlined, color: VistarTokens.txt3, size: 18),
                  validator: (v) => (v == null || !v.contains('@')) ? 'Please enter a valid email' : null,
                ),

                const SizedBox(height: 16),

                // Password Field
                VistarTextField(
                  controller: _passwordCtrl,
                  label: 'Password',
                  hintText: '••••••••',
                  obscureText: true,
                  prefixIcon: const Icon(Icons.lock_outline_rounded, color: VistarTokens.txt3, size: 18),
                  validator: (v) => (v == null || v.length < 4) ? 'Please enter your password' : null,
                ),

                const SizedBox(height: 14),

                // Remember Me & Forgot
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () => setState(() => _rememberMe = !_rememberMe),
                      child: Row(
                        children: [
                          Checkbox(
                            value: _rememberMe,
                            activeColor: VistarTokens.pink,
                            onChanged: (val) => setState(() => _rememberMe = val ?? true),
                          ),
                          Text(
                            'Remember session',
                            style: VistarTokens.body(fontSize: 12.5, color: VistarTokens.txt2),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'Forgot password?',
                      style: VistarTokens.body(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: VistarTokens.pink,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Primary Sign In Button
                VistarButton(
                  label: 'Sign In to Warehouse Bank',
                  width: double.infinity,
                  isLoading: isLoading,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 16, color: Colors.white),
                  onPressed: _handleLogin,
                ),

                const SizedBox(height: 20),

                // Demo Quick-Fill Helper
                Center(
                  child: Text(
                    'Demo Instance • Switch roles anytime from sidebar',
                    style: VistarTokens.body(fontSize: 11.5, color: VistarTokens.txt3),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRolePickerGrid() {
    final roles = [
      {'role': UserRole.operationsManager, 'label': 'Operations Mgr', 'desc': 'Manage & Edit'},
      {'role': UserRole.superAdmin, 'label': 'Super Admin', 'desc': 'Full Access'},
      {'role': UserRole.warehouseAuditor, 'label': 'Auditor', 'desc': 'View Only'},
    ];

    return Row(
      children: roles.map((r) {
        final role = r['role'] as UserRole;
        final isSelected = _selectedRole == role;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: InkWell(
              onTap: () => setState(() => _selectedRole = role),
              borderRadius: BorderRadius.circular(VistarTokens.rSm),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                decoration: BoxDecoration(
                  gradient: isSelected ? VistarTokens.ribbon : null,
                  color: isSelected ? null : VistarTokens.surface,
                  borderRadius: BorderRadius.circular(VistarTokens.rSm),
                  border: Border.all(
                    color: isSelected ? Colors.transparent : VistarTokens.line,
                    width: 1,
                  ),
                  boxShadow: isSelected ? VistarTokens.buttonGlow : null,
                ),
                child: Column(
                  children: [
                    Text(
                      r['label'] as String,
                      style: VistarTokens.body(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: isSelected ? Colors.white : VistarTokens.txt,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      r['desc'] as String,
                      style: VistarTokens.body(
                        fontSize: 10,
                        color: isSelected ? Colors.white.withValues(alpha: 0.85) : VistarTokens.txt3,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
