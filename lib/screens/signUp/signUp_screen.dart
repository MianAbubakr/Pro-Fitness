import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> with SingleTickerProviderStateMixin {
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill in all fields")));
      return;
    }

    setState(() => _isLoading = true);

    try {
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).set({
        'fullName': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'email': _emailController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        'setupComplete': false,
      });

      if (mounted) context.push('/profiling_steps');
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? "Error")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  const Text("CREATE ACCOUNT", style: TextStyle(fontFamily: 'Montserrat', fontSize: 22, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  const Text("Please enter your credentials to proceed", style: TextStyle(fontFamily: 'Montserrat', fontSize: 16, color: Colors.black54)),
                  const SizedBox(height: 30),

                  // Staggered Fields
                  _staggeredSlideItem(index: 1, child: _fieldGroup("Full Name", _nameController, "Full Name")),
                  _staggeredSlideItem(index: 2, child: _fieldGroup("Phone", _phoneController, "9876543210", keyboardType: TextInputType.phone)),
                  _staggeredSlideItem(index: 3, child: _fieldGroup("Email address", _emailController, "example@gmail.com", keyboardType: TextInputType.emailAddress)),

                  _staggeredSlideItem(
                      index: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel("Password"),
                          TextField(
                            controller: _passwordController,
                            obscureText: !_isPasswordVisible,
                            decoration: _inputDecoration("••••••••").copyWith(
                              suffixIcon: IconButton(
                                icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off, size: 18),
                                onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                              ),
                            ),
                          ),
                        ],
                      )
                  ),

                  const SizedBox(height: 30),

                  // Button with spring scale effect
                  _staggeredSlideItem(
                    index: 5,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: const Duration(milliseconds: 800),
                      curve: Curves.elasticOut,
                      builder: (context, val, child) => Transform.scale(scale: val, child: child),
                      child: SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _signUp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFA9C128),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text("CREATE ACCOUNT", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),
                  const Center(child: Text("Or Register with", style: TextStyle(color: Colors.black45))),
                  const SizedBox(height: 20),

                  _staggeredSlideItem(index: 6, child: _buildSocialButton(label: "Connect With Google", iconAsset: Icons.g_mobiledata, backgroundColor: Colors.white, textColor: Colors.black54, isBordered: true)),
                  const SizedBox(height: 12),
                  _staggeredSlideItem(index: 7, child: _buildSocialButton(label: "Connect With Facebook", iconAsset: Icons.facebook, backgroundColor: const Color(0xFF3B5998), textColor: Colors.white)),

                  const SizedBox(height: 30),
                  _buildLoginLink(),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
          if (_isLoading) Container(
            color: Colors.black12,
            child: const Center(child: CircularProgressIndicator(color: Color(0xFFA9C128))),
          ),
        ],
      ),
    );
  }

  // HELPER: Staggered Slide Animation
  Widget _staggeredSlideItem({required int index, required Widget child}) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final start = index * 0.1;
        final curve = CurvedAnimation(
            parent: _controller,
            curve: Interval(start, (start + 0.4).clamp(0.0, 1.0), curve: Curves.easeOutCubic)
        );
        return Opacity(
          opacity: curve.value,
          child: Transform.translate(
            offset: Offset(30 * (1 - curve.value), 0), // Slides in from the right
            child: child,
          ),
        );
      },
      child: Padding(padding: const EdgeInsets.only(bottom: 20), child: child),
    );
  }

  Widget _fieldGroup(String label, TextEditingController controller, String hint, {TextInputType keyboardType = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        TextField(controller: controller, keyboardType: keyboardType, decoration: _inputDecoration(hint)),
      ],
    );
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: Colors.grey[100],
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
  );

  Widget _buildLabel(String text) => Padding(padding: const EdgeInsets.only(bottom: 8.0), child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)));

  Widget _buildSocialButton({required String label, required IconData iconAsset, required Color backgroundColor, required Color textColor, bool isBordered = false}) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: OutlinedButton.icon(
        icon: Icon(iconAsset, color: textColor),
        label: Text(label, style: TextStyle(color: textColor, fontWeight: FontWeight.w600)),
        onPressed: () {},
        style: OutlinedButton.styleFrom(backgroundColor: backgroundColor, side: isBordered ? const BorderSide(color: Colors.black12) : BorderSide.none, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
      ),
    );
  }

  Widget _buildLoginLink() {
    return Center(
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: RichText(
          text: const TextSpan(
            style: TextStyle(color: Colors.black54, fontFamily: 'Montserrat'),
            children: [
              TextSpan(text: "Already have an account? "),
              TextSpan(text: "Login!", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
            ],
          ),
        ),
      ),
    );
  }
}