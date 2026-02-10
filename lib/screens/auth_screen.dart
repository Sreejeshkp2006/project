import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:async';
import '../services/auth_service.dart';
import '../widgets/energeye_logo.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with SingleTickerProviderStateMixin {
  final AuthService _auth = AuthService();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _consumerIdController = TextEditingController();
  
  late AnimationController _bgAnimationController;
  bool _isLogin = true;
  bool _isLoading = false;
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _bgAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);

    // Landing Splash Timer: 4 seconds
    Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _showSplash = false);
    });
  }

  @override
  void dispose() {
    _bgAnimationController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _consumerIdController.dispose();
    super.dispose();
  }

  void _handleSubmit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final name = _nameController.text.trim();
    final consumerId = _consumerIdController.text.trim();

    if (email.isEmpty || password.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      if (_isLogin) {
        await _auth.login(email, password);
      } else {
        if (name.isEmpty || consumerId.isEmpty) {
          throw 'Please enter name and consumer ID';
        }
        await _auth.signUp(
          email: email, 
          password: password,
          name: name,
          consumerId: consumerId,
        );
      }
    } on Exception catch (e) {
      String errorMessage = 'Authentication failed. Please try again.';
      final errorStr = e.toString().toLowerCase();
      
      if (errorStr.contains('invalid-credential') || 
          errorStr.contains('wrong-password') || 
          errorStr.contains('user-not-found') ||
          errorStr.contains('invalid-email')) {
        errorMessage = 'Invalid credentials. Please check your email and password.';
      } else if (errorStr.contains('email-already-in-use')) {
        errorMessage = 'This email is already registered.';
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.redAccent.shade400,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _handleForgotPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your email first')),
      );
      return;
    }

    try {
      await _auth.sendPasswordResetEmail(email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password reset email sent! Check your inbox.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Animated Gradient Background
          AnimatedBuilder(
            animation: _bgAnimationController,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.lerp(Colors.green.shade900, Colors.blue.shade900, _bgAnimationController.value)!,
                      Color.lerp(Colors.teal.shade700, Colors.green.shade600, _bgAnimationController.value)!,
                    ],
                  ),
                ),
              );
            },
          ),
          
          // 2. Moving Decorative Shapes
          _buildAnimatedBlobs(),

          // 3. Central View Transition
          Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 1000),
              switchInCurve: Curves.easeInOut,
              switchOutCurve: Curves.easeInOut,
              child: _showSplash 
                ? _buildSplashView()
                : _buildLoginCard(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSplashView() {
    return Column(
      key: const ValueKey('splash_view'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const EnergEyeLogo(size: 150),
        const SizedBox(height: 24),
        const Text(
          'ENERGEYE',
          style: TextStyle(
            fontSize: 48, 
            fontWeight: FontWeight.w900, 
            color: Colors.white,
            letterSpacing: 8.0,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'YOUR SMART ENERGY MONITOR',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.6), 
            fontSize: 14, 
            letterSpacing: 2.0,
            fontWeight: FontWeight.w300,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginCard() {
    return SingleChildScrollView(
      key: const ValueKey('login_card'),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            width: 400,
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const EnergEyeLogo(size: 80),
                const SizedBox(height: 16),
                const Text(
                  'EnergEye',
                  style: TextStyle(
                    fontSize: 32, 
                    fontWeight: FontWeight.bold, 
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  'Personal Energy Analytics',
                  style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14),
                ),
                const SizedBox(height: 40),
                
                _buildTextField(
                  controller: _emailController,
                  label: 'Email Address',
                  icon: Icons.email_outlined,
                ),
                
                if (!_isLogin) ...[
                  const SizedBox(height: 20),
                  _buildTextField(
                    controller: _nameController,
                    label: 'Full Name',
                    icon: Icons.person_outline,
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    controller: _consumerIdController,
                    label: 'Consumer ID',
                    icon: Icons.numbers_outlined,
                  ),
                ],
                
                const SizedBox(height: 20),
                _buildTextField(
                  controller: _passwordController,
                  label: 'Password',
                  icon: Icons.lock_outline,
                  isPassword: true,
                ),
                
                if (_isLogin)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _handleForgotPassword,
                      child: const Text('Forgot Password?', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    ),
                  ),
                
                const SizedBox(height: 32),
                
                _buildSubmitButton(),
                
                const SizedBox(height: 16),
                _buildToggleButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.white70),
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return _HoverScaleButton(
      onPressed: _isLoading ? null : _handleSubmit,
      child: Container(
        height: 55,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.greenAccent.shade700,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.greenAccent.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: _isLoading 
          ? const CircularProgressIndicator(color: Colors.white)
          : Text(
              _isLogin ? 'LOGIN' : 'SIGN UP',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
                letterSpacing: 1.5,
              ),
            ),
      ),
    );
  }

  Widget _buildToggleButton() {
    return TextButton(
      onPressed: () => setState(() => _isLogin = !_isLogin),
      child: Text(
        _isLogin ? "Don't have an account? Sign Up" : "Already have an account? Login",
        style: const TextStyle(color: Colors.white70, fontSize: 13),
      ),
    );
  }

  Widget _buildAnimatedBlobs() {
    return Stack(
      children: [
        _buildBlob(
          alignment: Alignment(0.8, -0.6),
          size: 200,
          color: Colors.blue.withOpacity(0.3),
        ),
        _buildBlob(
          alignment: Alignment(-0.8, 0.6),
          size: 250,
          color: Colors.green.withOpacity(0.2),
        ),
      ],
    );
  }

  Widget _buildBlob({required Alignment alignment, required double size, required Color color}) {
    return AnimatedBuilder(
      animation: _bgAnimationController,
      builder: (context, child) {
        return Align(
          alignment: alignment + Alignment(
            0.1 * (0.5 - _bgAnimationController.value), 
            0.1 * (0.5 - _bgAnimationController.value)
          ),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
        );
      },
    );
  }
}

class _HoverScaleButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget child;

  const _HoverScaleButton({required this.onPressed, required this.child});

  @override
  State<_HoverScaleButton> createState() => _HoverScaleButtonState();
}

class _HoverScaleButtonState extends State<_HoverScaleButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _isHovered ? 1.05 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: widget.child,
        ),
      ),
    );
  }
}
