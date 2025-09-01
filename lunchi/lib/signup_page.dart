// ✅ Full code below
// (unchanged import section)
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'login_page.dart';
import 'otp_verification_page.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final TextEditingController employeeIdController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController departmentController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  bool isLoading = false;
  bool emailSent = false;
  bool isEmployeeValid = false;

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _autoFillDetails(String empId) async {
    final doc = await FirebaseFirestore.instance.collection('users').doc(empId).get();
    if (doc.exists) {
      final data = doc.data();
      final isRegistered = data?['isRegistered'] ?? false;
      if (isRegistered) {
        _showMessage("This Employee ID is already registered.");
        isEmployeeValid = false;
        nameController.clear();
        departmentController.clear();
        return;
      }
      nameController.text = data?['name'] ?? '';
      departmentController.text = data?['department'] ?? '';
      isEmployeeValid = true;
    } else {
      nameController.clear();
      departmentController.clear();
      isEmployeeValid = false;
      _showMessage("Invalid Employee ID");
    }
  }

  Future<void> _registerWithEmail() async {
    final empId = employeeIdController.text.trim();
    final email = emailController.text.trim();
    final phone = phoneController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (!isEmployeeValid || empId.isEmpty || nameController.text.isEmpty || departmentController.text.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      _showMessage("Please enter a valid Employee ID to proceed.");
      return;
    }

    if (password != confirmPassword) {
      _showMessage("Passwords do not match.");
      return;
    }

    setState(() => isLoading = true);

    try {
      final docRef = FirebaseFirestore.instance.collection('users').doc(empId);
      final existingDoc = await docRef.get();
      final data = existingDoc.data();

      if (data?['isRegistered'] == true) {
        _showMessage("This Employee ID is already registered.");
        setState(() => isLoading = false);
        return;
      }

      final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = userCredential.user;

      if (user != null) {
        await docRef.set({
          'email': email,
          'phone': phone,
          'password': password,
          'firebaseUid': user.uid,
          'emailVerified': false,
          'createdAt': Timestamp.now(),
          'couponsUsed': 0,
          'couponsLeft': 16,
          'isRegistered': true,
        }, SetOptions(merge: true));

        await user.sendEmailVerification();
        _showMessage("Verification email sent to $email");
        setState(() => emailSent = true);
      }
    } catch (e) {
      _showMessage("Error: ${e.toString()}");
    }

    setState(() => isLoading = false);
  }

  Future<void> _signUpWithGoogle() async {
    final empId = employeeIdController.text.trim();

    if (!isEmployeeValid || empId.isEmpty) {
      _showMessage("Enter a valid Employee ID first.");
      return;
    }

    final docRef = FirebaseFirestore.instance.collection('users').doc(empId);
    final docSnapshot = await docRef.get();
    final existingData = docSnapshot.data();

    if (existingData?['isRegistered'] == true) {
      _showMessage("This Employee ID is already registered.");
      return;
    }

    if (existingData == null ||
        existingData['name'] == null ||
        existingData['department'] == null ||
        existingData['name'].toString().trim().isEmpty ||
        existingData['department'].toString().trim().isEmpty) {
      _showMessage("Name and Department must exist for this Employee ID.");
      return;
    }

    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return;

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final authResult = await FirebaseAuth.instance.signInWithCredential(credential);
      final user = authResult.user;

      if (user != null) {
        await docRef.set({
          'email': user.email,
          'googleLinked': true,
          'firebaseUid': user.uid,
          'createdAt': Timestamp.now(),
          'couponsUsed': 0,
          'couponsLeft': 16,
          'isRegistered': true,
        }, SetOptions(merge: true));

        if (!user.emailVerified) {
          await user.sendEmailVerification();
          _showMessage("Verification email sent. Please check your inbox.");
        }

        _showMessage("Signed up with Google.");
      }
    } catch (e) {
      _showMessage("Google Sign-Up failed: ${e.toString()}");
    }
  }

  Future<void> _resendVerificationEmail() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
      _showMessage("Verification email resent.");
    }
  }

  void _navigateToOTPPage() {
    final empId = employeeIdController.text.trim();
    final phone = phoneController.text.trim();

    if (!isEmployeeValid || empId.isEmpty || nameController.text.isEmpty || departmentController.text.isEmpty || phone.isEmpty) {
      _showMessage("Enter a valid Employee ID and phone number.");
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OTPVerificationPage(
          empId: empId,
          name: nameController.text.trim(),
          department: departmentController.text.trim(),
          phone: phone,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Image.asset(
            "assets/images/8BAE09D1-7DE6-42A7-BD6E-D33305007554.jpeg",
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
          Container(color: Colors.black.withOpacity(0.5)),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const Text(
                    "Sign Up",
                    style: TextStyle(
                      fontSize: 36,
                      color: Colors.amberAccent,
                      fontFamily: 'PlayfairDisplay',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 30),
                  _buildTextField(employeeIdController, "Employee ID", Icons.badge, onChanged: (val) {
                    if (val.length >= 4) _autoFillDetails(val);
                    else {
                      isEmployeeValid = false;
                      nameController.clear();
                      departmentController.clear();
                    }
                  }),
                  _buildTextField(nameController, "Name", Icons.person, readOnly: true),
                  _buildTextField(departmentController, "Department", Icons.business, readOnly: true),
                  _buildTextField(emailController, "Email", Icons.email, keyboardType: TextInputType.emailAddress),
                  _buildTextField(phoneController, "Phone (Optional)", Icons.phone, keyboardType: TextInputType.phone),
                  _buildTextField(passwordController, "Set Password", Icons.lock, obscure: true),
                  _buildTextField(confirmPasswordController, "Confirm Password", Icons.lock_outline, obscure: true),
                  const SizedBox(height: 24),
                  _actionButton("Sign Up with Email", Icons.person_add, _registerWithEmail),
                  _actionButton("Sign Up with Phone OTP", Icons.sms, _navigateToOTPPage),
                  _actionButton("Sign Up with Google", Icons.g_mobiledata, _signUpWithGoogle),
                  if (emailSent)
                    TextButton(
                      onPressed: _resendVerificationEmail,
                      child: const Text("Resend verification email", style: TextStyle(color: Colors.white70, fontFamily: 'Roboto')),
                    ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage()));
                    },
                    child: const Text("Already have an account? Log in", style: TextStyle(color: Colors.white70, fontFamily: 'Roboto')),
                  ),
                  if (isLoading)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(color: Colors.amber),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon,
      {bool readOnly = false, bool obscure = false, TextInputType keyboardType = TextInputType.text, void Function(String)? onChanged}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.black87, fontSize: 16, fontFamily: 'Roboto'),
        obscureText: obscure,
        readOnly: readOnly,
        keyboardType: keyboardType,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          labelStyle: const TextStyle(fontSize: 14, fontFamily: 'Roboto'),
          filled: true,
          fillColor: Colors.white.withOpacity(0.95),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _actionButton(String label, IconData icon, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: isLoading ? null : onPressed,
          icon: Icon(icon, size: 20),
          label: Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, fontFamily: 'Roboto'),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.amber.shade700,
            foregroundColor: Colors.white,
            shadowColor: Colors.black54,
            elevation: 6,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
    );
  }
}
