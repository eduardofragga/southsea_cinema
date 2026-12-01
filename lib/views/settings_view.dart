import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:southsea_cinema/widgets/primary_button.dart';

class SettingsView extends StatefulWidget {
  final SharedPreferencesAsync? preferences;
  final ThemeMode themeMode;
  final Future<void> Function(ThemeMode)? onThemeModeChanged;

  const SettingsView({
    super.key,
    this.preferences,
    this.themeMode = ThemeMode.dark,
    this.onThemeModeChanged,
  });

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final _formKey = GlobalKey<FormState>();

  late ThemeMode _themeMode;

  final _nameController = TextEditingController(text: 'Alex Morgan');
  final _emailController = TextEditingController(
    text: 'alex.morgan@example.com',
  );
  final _phoneController = TextEditingController(text: '07123456789');
  final _addressController = TextEditingController(
    text: '12 Cinema Lane, Portsmouth',
  );

  bool _emailNews = true;
  bool _profileSaved = false;

  late final SharedPreferencesAsync _preferences;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.themeMode;

    if (widget.preferences != null) {
      _preferences = widget.preferences!;
    } else {
      _preferences = SharedPreferencesAsync();
    }

    _loadProfile();
  }

  @override
  void didUpdateWidget(covariant SettingsView oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.themeMode != widget.themeMode) {
      _themeMode = widget.themeMode;
    }
  }

  Future<void> _changeThemeMode(bool darkModeEnabled) async {
    ThemeMode themeMode;

    if (darkModeEnabled) {
      themeMode = ThemeMode.dark;
    } else {
      themeMode = ThemeMode.light;
    }

    setState(() {
      _themeMode = themeMode;
    });

    if (widget.onThemeModeChanged != null) {
      await widget.onThemeModeChanged!(themeMode);
    }
  }

  Future<void> _loadProfile() async {
    final name = await _preferences.getString('profile_name');
    final email = await _preferences.getString('profile_email');
    final phone = await _preferences.getString('profile_phone');
    final address = await _preferences.getString('profile_address');
    final emailNews = await _preferences.getBool('profile_email_news');

    if (!mounted) return;

    setState(() {
      if (name != null) _nameController.text = name;
      if (email != null) _emailController.text = email;
      if (phone != null) _phoneController.text = phone;
      if (address != null) _addressController.text = address;
      if (emailNews != null) _emailNews = emailNews;
    });
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    await _preferences.setString('profile_name', _nameController.text);
    await _preferences.setString('profile_email', _emailController.text);
    await _preferences.setString('profile_phone', _phoneController.text);
    await _preferences.setString('profile_address', _addressController.text);
    await _preferences.setBool('profile_email_news', _emailNews);

    if (!mounted) return;

    setState(() {
      _profileSaved = true;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          onChanged: () {
            if (_profileSaved) {
              setState(() {
                _profileSaved = false;
              });
            }
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                title: const Text('Dark Mode'),
                value: _themeMode == ThemeMode.dark,
                onChanged: _changeThemeMode,
              ),
              const SizedBox(height: 8),
              const Text('Customer Profile'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                ),
                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty ||
                      !value.contains('@')) {
                    return 'Please enter a valid email address';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                ),
              ),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Address',
                ),
              ),
              CheckboxListTile(
                title: const Text('Receive email news'),
                value: _emailNews,
                onChanged: (value) {
                  setState(() {
                    if (value == true) {
                      _emailNews = true;
                    } else {
                      _emailNews = false;
                    }

                    _profileSaved = false;
                  });
                },
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Save Profile',
                onPressed: _saveProfile,
              ),
              if (_profileSaved) const Text('Profile saved'),
            ],
          ),
        ),
      ),
    );
  }
}
