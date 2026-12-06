import 'package:comsats_hero/models/users.dart';
import 'package:comsats_hero/screens/MainScreen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/Colors.dart';
import 'LoginScreen.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  final User? user = FirebaseAuth.instance.currentUser;
  final _formKey = GlobalKey<FormState>();


  String _session = 'SP';
  String _year = '';
  String _major = 'BAF';
  String _regNumber = '';
  final _yearController = TextEditingController();
  final _regController = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadRollNumber();
  }

  @override
  void dispose() {
    _yearController.dispose();
    _regController.dispose();
    super.dispose();
  }

  /// Prefills the form with a saved roll number like "FA22-BSE-053".
  Future<void> _loadRollNumber() async {
    final email = user?.email;
    if (email == null) return;
    final doc = await UserService.getUser(email);
    final data = doc.data() as Map<String, dynamic>?;
    final roll = data?['rollNumber'] as String?;
    final m = RegExp(r'^(SP|FA)(\d{2})-([A-Z0-9]{3})-(\d{3})$').firstMatch(roll ?? '');
    if (m == null || !mounted) return;
    setState(() {
      _session = m.group(1)!;
      _yearController.text = m.group(2)!;
      if (_majors.contains(m.group(3))) _major = m.group(3)!;
      _regController.text = m.group(4)!;
    });
  }

  Future<void> _saveRollNumber(String registrationNumber) async {
    setState(() => _saving = true);
    try {
      await UserService.addRollNumber(user!.email!, registrationNumber);
      if (!mounted) return;
      // Opened from the home screen: go back. Opened right after sign-up: go home.
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MainScreen()));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not save: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  final List<String> _sessions = ['SP', 'FA'];
  final List<String> _majors = [
    'BAF', 'BAI', 'BAR', 'BAT', 'BBA', 'BBD', 'BCE', 'BCH', 'BCS', 'BCT',
    'BDE', 'BDS', 'BEC', 'BEE', 'BEL', 'BEN', 'BET', 'BFA', 'BID', 'BIR',
    'BMC', 'BPH', 'BPY', 'BRG', 'BSE', 'BSI', 'BSM', 'BSO', 'ECE', 'EEE',
    'ELC', 'MB4', 'MBA', 'MSR', 'P12', 'PBM', 'PBS', 'PCE', 'PCH', 'PCS',
    'PEC', 'PEE', 'PME', 'PMG', 'PMI', 'PMS', 'PMT', 'PPH', 'PRG', 'R06',
    'RAI', 'RBA', 'RBI', 'RBM', 'RBS', 'RCE', 'RCS', 'REC', 'REE', 'REL',
    'RHI', 'RIR', 'RIS', 'RME', 'RMG', 'RMI', 'RMS', 'RMT', 'RMV', 'RPH',
    'RPM', 'RRG', 'RSE'
  ];

  void _signOut() async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => SignningWidget()),(route) =>false ,
    );
  }

  @override
  Widget build(BuildContext context) {
    final myColors = Provider.of<MyColors>(context);


    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: myColors.primaryColorLight,

      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (user?.photoURL != null)
                ClipOval(

                  child: Image.network(
                    user!.photoURL!,
                    fit: BoxFit.scaleDown,
                    width: 100,
                    height: 100,
                  ),
                )
              else
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.grey,
                  child: const Icon(
                    Icons.person,
                    size: 50,
                    color: Colors.white,
                  ),
                ),
              const SizedBox(height: 20),
              Text(
                user?.displayName ?? 'No display name',
                style: const TextStyle(fontSize: 24),
              ),
              const SizedBox(height: 10),
              Text(
                user?.email ?? 'No email',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      value: _session,
                      decoration: const InputDecoration(
                        labelText: 'Session',
                      ),
                      items: _sessions.map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (newValue) {
                        setState(() {
                          _session = newValue!;
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _yearController,
                      decoration: const InputDecoration(
                        labelText: 'Year',
                      ),
                      keyboardType: TextInputType.number,
                      maxLength: 2,
                      validator: (value) {
                        if (value == null || value.isEmpty || value.length != 2) {
                          return 'Please enter a valid year (e.g., 22)';
                        }
                        return null;
                      },
                      onSaved: (value) {
                        _year = value!;
                      },
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: _major,
                      decoration: const InputDecoration(
                        labelText: 'Major',
                      ),
                      items: _majors.map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (newValue) {
                        setState(() {
                          _major = newValue!;
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _regController,
                      decoration: const InputDecoration(
                        labelText: 'Registration Number',
                      ),
                      keyboardType: TextInputType.number,
                      maxLength: 3,
                      validator: (value) {
                        if (value == null || value.isEmpty || value.length != 3) {
                          return 'Please enter a valid registration number (e.g., 053)';
                        }
                        return null;
                      },
                      onSaved: (value) {
                        _regNumber = value!;
                      },
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _saving ? null : () {
                        if (_formKey.currentState!.validate()) {
                          _formKey.currentState!.save();
                          final registrationNumber = '$_session$_year-$_major-$_regNumber';
                          if (registrationNumber.length == 12) {
                            _saveRollNumber(registrationNumber);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Registration number must be 12 characters long')),
                            );
                          }
                        }
                      },
                      child: const Text('Save Registration Number'),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _signOut,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red, // Background color
                      ),
                      child: const Text('Sign Out'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
