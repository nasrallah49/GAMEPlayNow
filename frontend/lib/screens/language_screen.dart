import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import 'onboarding_screen.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String selectedLanguage = 'English';
  bool _isLoading = false;

  final List<Map<String, String>> languages = [
    {'name': 'English', 'flag': '🇺🇸'},
    {'name': 'Deutsch', 'flag': '🇩🇪'},
    {'name': 'Français', 'flag': '🇫🇷'},
    {'name': 'Brasil', 'flag': '🇧🇷'},
    {'name': 'Español', 'flag': '🇪🇸'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              // Small logo at top
              Text(
                'FUNXRUSH',
                style: AppStyles.heading.copyWith(color: AppColors.primary, fontSize: 18),
              ),
              const SizedBox(height: 40),
              const Text(
                'Welcome to the Arena',
                style: AppStyles.heading,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Choose your language to start the competition',
                style: AppStyles.body,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 60),
              Expanded(
                child: ListView.builder(
                  itemCount: languages.length,
                  itemBuilder: (context, index) {
                    final lang = languages[index];
                    final isSelected = selectedLanguage == lang['name'];
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedLanguage = lang['name']!;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : AppColors.surface,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: isSelected ? AppColors.primary : Colors.white10,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(lang['flag']!, style: const TextStyle(fontSize: 20)),
                            const SizedBox(width: 16),
                            Text(
                              lang['name']!,
                              style: TextStyle(
                                color: isSelected ? Colors.black : Colors.white,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                fontSize: 16,
                              ),
                            ),
                            const Spacer(),
                            if (isSelected)
                              const Icon(Icons.check_circle, color: Colors.black),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isLoading ? null : () async {
                  setState(() { _isLoading = true; });
                  try {
                    final prefs = await SharedPreferences.getInstance();
                    String? savedUserId = prefs.getString('user_id');

                    if (savedUserId == null) {
                      final String deviceId = const Uuid().v4();
                      final String pseudo = "Player_${deviceId.substring(0, 4)}";
                      final response = await ApiService().createUser(deviceId, pseudo);
                      
                      await prefs.setString('user_id', response['id']);
                      await prefs.setString('pseudo', pseudo);
                      await prefs.setInt('lives', 5); // Initialize lives
                    }
                    
                    if (!mounted) return;
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const OnboardingScreen()),
                    );
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(e.toString())),
                    );
                  } finally {
                    if (mounted) {
                      setState(() { _isLoading = false; });
                    }
                  }
                },
                style: AppStyles.primaryButton,
                child: _isLoading 
                  ? const SizedBox(
                      width: 20, 
                      height: 20, 
                      child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2)
                    )
                  : const Text('Confirm & Continue'),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
