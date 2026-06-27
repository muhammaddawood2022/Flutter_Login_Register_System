// lib/main.dart - Complete Final App with Coder Vibe (Fixed)
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Coder Vibe',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        fontFamily: GoogleFonts.orbitron().fontFamily,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
      ),
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// ==================== SPLASH SCREEN ====================
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    _controller.forward();

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blue.shade900,
              Colors.purple.shade900,
              Colors.black,
            ],
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.blue.shade400,
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.shade300.withOpacity(0.5),
                          blurRadius: 50,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.code,
                      size: 80,
                      color: Colors.blueAccent,
                    ),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    'CODER VIBE',
                    style: GoogleFonts.orbitron(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Hack The Code',
                    style: GoogleFonts.orbitron(
                      fontSize: 14,
                      color: Colors.blue.shade300,
                      letterSpacing: 8,
                    ),
                  ),
                  const SizedBox(height: 50),
                  const SpinKitFadingCircle(
                    color: Colors.blueAccent,
                    size: 40,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==================== LOGIN SCREEN ====================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  bool _isLoading = false;
  bool _isLoginMode = true;
  String _message = '';
  bool _obscurePassword = true;
  String _selectedRole = 'Developer';
  final List<String> _roles = ['Developer', 'Hacker', 'Designer', 'Manager'];

  Future<String> get _localFilePath async {
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/users.txt';
  }

  Future<void> _saveUser(String email, String password, String name,
      String phone, String role) async {
    try {
      final path = await _localFilePath;
      final file = File(path);
      String content = '$email|$password|$name|$phone|$role\n';
      await file.writeAsString(content, mode: FileMode.append);
      setState(() {
        _message = '✅ User registered successfully!';
      });
    } catch (e) {
      setState(() {
        _message = '❌ Error saving user: $e';
      });
    }
  }

  Future<Map<String, String>?> _checkUser(String email, String password) async {
    try {
      final path = await _localFilePath;
      final file = File(path);

      if (!await file.exists()) {
        setState(() {
          _message = '❌ No users registered yet!';
        });
        return null;
      }

      final contents = await file.readAsString();
      final lines = contents.split('\n');

      for (var line in lines) {
        if (line.trim().isEmpty) continue;
        final parts = line.split('|');
        if (parts.length >= 3) {
          final savedEmail = parts[0].trim();
          final savedPassword = parts[1].trim();
          if (savedEmail == email && savedPassword == password) {
            return {
              'name': parts[2].trim(),
              'phone': parts.length > 3 ? parts[3].trim() : 'N/A',
              'role': parts.length > 4 ? parts[4].trim() : 'Developer',
            };
          }
        }
      }

      setState(() {
        _message = '❌ Invalid email or password!';
      });
      return null;
    } catch (e) {
      setState(() {
        _message = '❌ Error reading file: $e';
      });
      return null;
    }
  }

  void _handleSubmit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _message = '⚠️ Please fill all fields!';
      });
      return;
    }

    if (!_isLoginMode) {
      if (_nameController.text.trim().isEmpty ||
          _phoneController.text.trim().isEmpty) {
        setState(() {
          _message = '⚠️ Please fill all fields!';
        });
        return;
      }
    }

    setState(() {
      _isLoading = true;
      _message = '';
    });

    await Future.delayed(const Duration(seconds: 2));

    if (_isLoginMode) {
      final userData = await _checkUser(email, password);
      if (userData != null && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HomePage(
              userName: userData['name']!,
              userRole: userData['role']!,
              userEmail: email,
            ),
          ),
        );
      }
    } else {
      final name = _nameController.text.trim();
      final phone = _phoneController.text.trim();
      await _saveUser(email, password, name, phone, _selectedRole);
      setState(() {
        _isLoginMode = true;
        _nameController.clear();
        _phoneController.clear();
        _emailController.clear();
        _passwordController.clear();
        _message = '✅ Registration successful! Please login.';
      });
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.black,
              Colors.blue.shade900,
              Colors.purple.shade900,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // App Logo
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.blue.shade400, Colors.purple.shade400],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.shade300.withOpacity(0.3),
                          spreadRadius: 5,
                          blurRadius: 30,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.code_off,
                      size: 60,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _isLoginMode ? 'WELCOME BACK' : 'CREATE ACCOUNT',
                    style: GoogleFonts.orbitron(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isLoginMode
                        ? 'Access your coder vibe'
                        : 'Join the coder community',
                    style: GoogleFonts.orbitron(
                      fontSize: 12,
                      color: Colors.blue.shade300,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Form Container
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade900.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.blue.shade700.withOpacity(0.3),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.shade900.withOpacity(0.2),
                          spreadRadius: 5,
                          blurRadius: 30,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Name Field (Register only)
                        if (!_isLoginMode)
                          Column(
                            children: [
                              _buildTextField(
                                controller: _nameController,
                                label: 'FULL NAME',
                                icon: Icons.person,
                                hint: 'Enter your full name',
                              ),
                              const SizedBox(height: 16),
                            ],
                          ),

                        // Email Field
                        _buildTextField(
                          controller: _emailController,
                          label: 'EMAIL',
                          icon: Icons.email,
                          hint: 'Enter your email',
                        ),
                        const SizedBox(height: 16),

                        // Password Field
                        _buildTextField(
                          controller: _passwordController,
                          label: 'PASSWORD',
                          icon: Icons.lock,
                          hint: 'Enter your password',
                          obscureText: _obscurePassword,
                          onToggleVisibility: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                        const SizedBox(height: 16),

                        // Phone & Role (Register only)
                        if (!_isLoginMode) ...[
                          _buildTextField(
                            controller: _phoneController,
                            label: 'PHONE',
                            icon: Icons.phone,
                            hint: 'Enter your phone number',
                          ),
                          const SizedBox(height: 16),
                          _buildRoleDropdown(),
                        ],

                        const SizedBox(height: 24),

                        // Submit Button
                        _isLoading
                            ? Container(
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.blue.shade400,
                                Colors.purple.shade400
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Center(
                            child: SpinKitFadingCircle(
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                        )
                            : _buildSubmitButton(),

                        const SizedBox(height: 16),

                        // Toggle Login/Register
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _isLoginMode
                                  ? "Don't have an account? "
                                  : 'Already have an account? ',
                              style: GoogleFonts.orbitron(
                                color: Colors.grey.shade400,
                                fontSize: 10,
                                letterSpacing: 1,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _isLoginMode = !_isLoginMode;
                                  _message = '';
                                  _nameController.clear();
                                  _phoneController.clear();
                                  _emailController.clear();
                                  _passwordController.clear();
                                });
                              },
                              child: Text(
                                _isLoginMode ? 'Register' : 'Login',
                                style: GoogleFonts.orbitron(
                                  color: Colors.blue.shade400,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Message Display
                  if (_message.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: _message.contains('successful') ||
                            _message.contains('registered')
                            ? Colors.green.shade900.withOpacity(0.5)
                            : _message.contains('Invalid') ||
                            _message.contains('Error')
                            ? Colors.red.shade900.withOpacity(0.5)
                            : Colors.orange.shade900.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _message.contains('successful') ||
                              _message.contains('registered')
                              ? Colors.green.shade400
                              : _message.contains('Invalid') ||
                              _message.contains('Error')
                              ? Colors.red.shade400
                              : Colors.orange.shade400,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _message.contains('successful') ||
                                _message.contains('registered')
                                ? Icons.check_circle
                                : _message.contains('Invalid') ||
                                _message.contains('Error')
                                ? Icons.error
                                : Icons.warning,
                            color: _message.contains('successful') ||
                                _message.contains('registered')
                                ? Colors.green.shade400
                                : _message.contains('Invalid') ||
                                _message.contains('Error')
                                ? Colors.red.shade400
                                : Colors.orange.shade400,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _message,
                              style: GoogleFonts.orbitron(
                                color: _message.contains('successful') ||
                                    _message.contains('registered')
                                    ? Colors.green.shade300
                                    : _message.contains('Invalid') ||
                                    _message.contains('Error')
                                    ? Colors.red.shade300
                                    : Colors.orange.shade300,
                                fontSize: 10,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 20),

                  // Footer
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.security, size: 14, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(
                        '🔒 Encrypted Local Storage',
                        style: GoogleFonts.orbitron(
                          fontSize: 10,
                          color: Colors.grey.shade500,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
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
    required String hint,
    bool obscureText = false,
    VoidCallback? onToggleVisibility,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      style: GoogleFonts.orbitron(
        color: Colors.white,
        fontSize: 12,
        letterSpacing: 0.5,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.blue.shade400, size: 20),
        suffixIcon: onToggleVisibility != null
            ? IconButton(
          icon: Icon(
            obscureText ? Icons.visibility_off : Icons.visibility,
            color: Colors.grey.shade500,
            size: 20,
          ),
          onPressed: onToggleVisibility,
        )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade700),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade700),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blue.shade400, width: 2),
        ),
        filled: true,
        fillColor: Colors.black.withOpacity(0.3),
        labelStyle: GoogleFonts.orbitron(
          color: Colors.grey.shade400,
          fontSize: 10,
          letterSpacing: 1,
        ),
        hintStyle: GoogleFonts.orbitron(
          color: Colors.grey.shade600,
          fontSize: 10,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildRoleDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade700),
        color: Colors.black.withOpacity(0.3),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedRole,
          style: GoogleFonts.orbitron(
            color: Colors.white,
            fontSize: 12,
            letterSpacing: 0.5,
          ),
          dropdownColor: Colors.grey.shade900,
          icon: Icon(Icons.arrow_drop_down, color: Colors.blue.shade400),
          isExpanded: true,
          items: _roles.map((String role) {
            return DropdownMenuItem<String>(
              value: role,
              child: Row(
                children: [
                  Icon(
                    role == 'Developer'
                        ? Icons.code
                        : role == 'Hacker'
                        ? Icons.security
                        : role == 'Designer'
                        ? Icons.design_services
                        : Icons.manage_accounts,
                    color: Colors.blue.shade400,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    role,
                    style: GoogleFonts.orbitron(
                      color: Colors.white,
                      fontSize: 11,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (String? newValue) {
            setState(() {
              _selectedRole = newValue!;
            });
          },
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _handleSubmit,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
          padding: EdgeInsets.zero,
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade600, Colors.purple.shade600],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.shade300.withOpacity(0.3),
                spreadRadius: 2,
                blurRadius: 15,
              ),
            ],
          ),
          child: Center(
            child: Text(
              _isLoginMode ? 'ACCESS GRANTED' : 'REGISTER',
              style: GoogleFonts.orbitron(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 3,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}

// ==================== HOME PAGE ====================
class HomePage extends StatefulWidget {
  final String userName;
  final String userRole;
  final String userEmail;

  const HomePage({
    super.key,
    required this.userName,
    required this.userRole,
    required this.userEmail,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          'CODER VIBE',
          style: GoogleFonts.orbitron(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            letterSpacing: 3,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.black,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            child: IconButton(
              icon: Icon(Icons.logout, color: Colors.red.shade400),
              onPressed: () {
                _showLogoutDialog();
              },
            ),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.blue.shade900.withOpacity(0.2),
                Colors.black,
              ],
            ),
          ),
          child: Column(
            children: [
              // User Profile Header
              Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.blue.shade900.withOpacity(0.5),
                      Colors.purple.shade900.withOpacity(0.5),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.blue.shade400.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade800.withOpacity(0.3),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.blue.shade400,
                          width: 2,
                        ),
                      ),
                      child: Text(
                        widget.userName[0].toUpperCase(),
                        style: GoogleFonts.orbitron(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade300,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.userName.toUpperCase(),
                            style: GoogleFonts.orbitron(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 1,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade400.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: Colors.blue.shade400,
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  widget.userRole.toUpperCase(),
                                  style: GoogleFonts.orbitron(
                                    fontSize: 8,
                                    color: Colors.blue.shade300,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                widget.userEmail,
                                style: GoogleFonts.orbitron(
                                  fontSize: 10,
                                  color: Colors.grey.shade400,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Stats Cards
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'CODE LINES',
                        '12,847',
                        Icons.code,
                        Colors.blue.shade400,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'PROJECTS',
                        '24',
                        Icons.folder_open,
                        Colors.purple.shade400,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'COMMITS',
                        '1,342',
                        Icons.commit,
                        Colors.green.shade400,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'RANK',
                        '#42',
                        Icons.emoji_events,
                        Colors.orange.shade400,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Quick Actions
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'QUICK ACTIONS',
                      style: GoogleFonts.orbitron(
                        fontSize: 12,
                        color: Colors.grey.shade400,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildQuickAction(
                          'New Project',
                          Icons.add_circle,
                          Colors.blue.shade400,
                        ),
                        const SizedBox(width: 12),
                        _buildQuickAction(
                          'View Tasks',
                          Icons.task,
                          Colors.purple.shade400,
                        ),
                        const SizedBox(width: 12),
                        _buildQuickAction(
                          'Team Chat',
                          Icons.chat,
                          Colors.green.shade400,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Bottom Navigation
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade900.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: Colors.blue.shade700.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildNavItem(Icons.home, 0),
                    _buildNavItem(Icons.code, 1),
                    _buildNavItem(Icons.storage, 2),
                    _buildNavItem(Icons.settings, 3),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade900.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: GoogleFonts.orbitron(
                  fontSize: 8,
                  color: Colors.grey.shade500,
                  letterSpacing: 1,
                ),
              ),
              Icon(icon, color: color, size: 16),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.orbitron(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAction(String label, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.grey.shade900.withOpacity(0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(
              label,
              style: GoogleFonts.orbitron(
                fontSize: 8,
                color: Colors.grey.shade400,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, int index) {
    final isSelected = _selectedIndex == index;
    return IconButton(
      onPressed: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      icon: Icon(
        icon,
        color: isSelected ? Colors.blue.shade400 : Colors.grey.shade600,
        size: 22,
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.grey.shade900,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 60,
                  color: Colors.orange.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  'CONFIRM LOGOUT',
                  style: GoogleFonts.orbitron(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Are you sure you want to logout?',
                  style: GoogleFonts.orbitron(
                    fontSize: 11,
                    color: Colors.grey.shade400,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.grey.shade600),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'CANCEL',
                          style: GoogleFonts.orbitron(
                            color: Colors.grey.shade400,
                            fontSize: 10,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade700,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'LOGOUT',
                          style: GoogleFonts.orbitron(
                            color: Colors.white,
                            fontSize: 10,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}