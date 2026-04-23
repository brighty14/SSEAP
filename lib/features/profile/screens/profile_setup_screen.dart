import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../providers/profile_provider.dart';
import '../models/user_profile.dart';
import 'dart:convert';
import 'dart:typed_data';
import '../../../core/theme/app_theme.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({Key? key}) : super(key: key);

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  int _currentStep = 0;
  bool _isUploadingImage = false;
  
  // -- Step 1: Basic Identity --
  final _nameController = TextEditingController();
  final _dobController = TextEditingController();
  String? _selectedGender;
  final _aadhaarController = TextEditingController();
  final _panController = TextEditingController();
  File? _profileImageFile;
  String? _existingProfilePicUrl;

  // -- Step 2: Social & Household --
  String? _selectedReligion;
  String? _selectedCaste;
  String? _selectedCommunity;
  final _familySizeController = TextEditingController();
  String? _selectedRation;

  // -- Step 3: Address & Location --
  final _pincodeController = TextEditingController();
  final _districtController = TextEditingController();
  final _stateController = TextEditingController();
  String? _selectedRuralUrban;

  // -- Step 4: Work & Financial --
  String? _selectedEmployment;
  String? _selectedOccupation;
  String? _selectedIncome;
  final _bankDetailsController = TextEditingController();
  String? _selectedBankStatus;

  // -- Step 5: Special Conditions & Scheme Specifics --
  String? _selectedDisability;
  String? _selectedPregnancy;
  String? _selectedSeniorCitizen;
  final _healthConditionController = TextEditingController();
  final _healthRegistrationController = TextEditingController();

  final _landOwnershipController = TextEditingController();
  String? _selectedFarmingType;
  final _landDetailsController = TextEditingController();
  final _cropDetailsController = TextEditingController();

  String? _selectedBusinessType;
  final _vendorCertificateController = TextEditingController();
  final _businessPlanController = TextEditingController();

  String? _selectedStudentStatus;
  final _schoolDetailsController = TextEditingController();
  final _academicDetailsController = TextEditingController();
  String? _selectedEducationLevel;

  final _employerDetailsController = TextEditingController();
  final _salaryRangeController = TextEditingController();

  String? _selectedHousingStatus;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileProvider>().fetchProfile().then((_) {
        final profile = context.read<ProfileProvider>().userProfile;
        if (profile != null) {
          _nameController.text = profile.name ?? '';
          _dobController.text = profile.dob ?? '';
          _selectedGender = profile.gender;
          _aadhaarController.text = profile.aadhaar ?? '';
          _panController.text = profile.pan ?? '';
          _existingProfilePicUrl = profile.profilePic;

          _selectedReligion = profile.religion;
          _selectedCaste = profile.caste;
          _selectedCommunity = profile.community;
          _familySizeController.text = profile.familySize?.toString() ?? '';
          _selectedRation = profile.rationCardStatus;

          _pincodeController.text = profile.pincode ?? '';
          _districtController.text = profile.district ?? '';
          _stateController.text = profile.state ?? '';
          _selectedRuralUrban = profile.ruralUrbanStatus;

          _selectedEmployment = profile.employmentStatus;
          _selectedOccupation = profile.occupation;
          _selectedIncome = profile.incomeLevel;
          _bankDetailsController.text = profile.bankAccountDetails ?? '';
          _selectedBankStatus = profile.bankAccountStatus;

          _selectedDisability = profile.disabilityStatus;
          _selectedPregnancy = profile.pregnancyStatus;
          _selectedSeniorCitizen = profile.seniorCitizenStatus;
          _healthConditionController.text = profile.healthCondition ?? '';
          _healthRegistrationController.text = profile.healthRegistrationDetails ?? '';

          _landOwnershipController.text = profile.landOwnershipDetails ?? '';
          _selectedFarmingType = profile.farmingType;
          _landDetailsController.text = profile.landDetails ?? '';
          _cropDetailsController.text = profile.cropDetails ?? '';

          _selectedBusinessType = profile.businessType;
          _vendorCertificateController.text = profile.vendorCertificate ?? '';
          _businessPlanController.text = profile.businessPlan ?? '';

          _selectedStudentStatus = profile.studentStatus;
          _schoolDetailsController.text = profile.schoolDetails ?? '';
          _academicDetailsController.text = profile.academicDetails ?? '';
          _selectedEducationLevel = profile.educationLevel;

          _employerDetailsController.text = profile.employerDetails ?? '';
          _salaryRangeController.text = profile.salaryRange ?? '';

          _selectedHousingStatus = profile.housingStatus;
          setState(() {});
        }
      });
    });
  }

  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      setState(() {
        _dobController.text = "${pickedDate.day}-${pickedDate.month}-${pickedDate.year}";
      });
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);

    if (pickedFile != null) {
      setState(() {
        _profileImageFile = File(pickedFile.path);
      });
    }
  }

  void _onSaveAndContinue() async {
    final profileProvider = context.read<ProfileProvider>();
    UserProfile profile = profileProvider.userProfile ?? UserProfile(uid: 'mock_uid', phone: '');
    
    // Save current step data sequentially
    if (_currentStep < 4) {
      setState(() => _currentStep += 1);
      return;
    }

    // Final Step: Upload image if selected
    if (_profileImageFile != null) {
      setState(() => _isUploadingImage = true);
      try {
        final bytes = await _profileImageFile!.readAsBytes();
        profile.profilePic = base64Encode(bytes);
      } catch (e) {
        debugPrint("Image upload error: \$e");
      }
      setState(() => _isUploadingImage = false);
    } else if (_existingProfilePicUrl != null) {
      profile.profilePic = _existingProfilePicUrl;
    }

    // Assign all local fields
    profile.name = _nameController.text;
    profile.dob = _dobController.text;
    profile.gender = _selectedGender;
    profile.aadhaar = _aadhaarController.text;
    profile.pan = _panController.text;

    profile.religion = _selectedReligion;
    profile.caste = _selectedCaste;
    profile.community = _selectedCommunity;
    profile.familySize = int.tryParse(_familySizeController.text);
    profile.rationCardStatus = _selectedRation;

    profile.pincode = _pincodeController.text;
    profile.district = _districtController.text;
    profile.state = _stateController.text;
    profile.ruralUrbanStatus = _selectedRuralUrban;

    profile.employmentStatus = _selectedEmployment;
    profile.occupation = _selectedOccupation;
    profile.incomeLevel = _selectedIncome;
    profile.bankAccountDetails = _bankDetailsController.text;
    profile.bankAccountStatus = _selectedBankStatus;

    profile.disabilityStatus = _selectedDisability;
    profile.pregnancyStatus = _selectedPregnancy;
    profile.seniorCitizenStatus = _selectedSeniorCitizen;
    profile.healthCondition = _healthConditionController.text;
    profile.healthRegistrationDetails = _healthRegistrationController.text;

    profile.landOwnershipDetails = _landOwnershipController.text;
    profile.farmingType = _selectedFarmingType;
    profile.landDetails = _landDetailsController.text;
    profile.cropDetails = _cropDetailsController.text;

    profile.businessType = _selectedBusinessType;
    profile.vendorCertificate = _vendorCertificateController.text;
    profile.businessPlan = _businessPlanController.text;

    profile.studentStatus = _selectedStudentStatus;
    profile.schoolDetails = _schoolDetailsController.text;
    profile.academicDetails = _academicDetailsController.text;
    profile.educationLevel = _selectedEducationLevel;

    profile.employerDetails = _employerDetailsController.text;
    profile.salaryRange = _salaryRangeController.text;

    profile.housingStatus = _selectedHousingStatus;

    profileProvider.updateLocalProfile(profile);

    final success = await profileProvider.saveProfileToFirestore();
    if (success && mounted) {
      context.go('/dashboard');
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to save profile')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Setup Comprehensive Profile')),
      body: Consumer<ProfileProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading || _isUploadingImage) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.primary));
          }

          return Stepper(
            type: StepperType.vertical,
            physics: const BouncingScrollPhysics(),
            currentStep: _currentStep,
            onStepContinue: _onSaveAndContinue,
            onStepCancel: () {
              if (_currentStep > 0) setState(() => _currentStep -= 1);
            },
            controlsBuilder: (context, details) {
              return Padding(
                padding: const EdgeInsets.only(top: 24.0),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: details.onStepContinue,
                        child: Text(_currentStep == 4 ? 'Save Full Profile' : 'Next'),
                      ),
                    ),
                    if (_currentStep > 0) ...[
                      const SizedBox(width: 16),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: details.onStepCancel,
                          child: const Text('Back'),
                        ),
                      ),
                    ]
                  ],
                ),
              );
            },
            steps: [
              // Step 0: Basic
              Step(
                title: const Text('Basic Identity'),
                isActive: _currentStep >= 0,
                content: Column(
                  children: [
                    GestureDetector(
                      onTap: _pickImage,
                      child: CircleAvatar(
                        radius: 50,
                        backgroundColor: AppTheme.primary,
                        backgroundImage: _profileImageFile != null 
                            ? FileImage(_profileImageFile!) 
                            : (_existingProfilePicUrl != null && _existingProfilePicUrl!.isNotEmpty 
                                ? (_existingProfilePicUrl!.startsWith('http') 
                                    ? NetworkImage(_existingProfilePicUrl!) as ImageProvider 
                                    : MemoryImage(base64Decode(_existingProfilePicUrl!)))
                                : null),
                        child: (_profileImageFile == null && (_existingProfilePicUrl == null || _existingProfilePicUrl!.isEmpty))
                            ? const Icon(Icons.camera_alt, color: Colors.white, size: 40) 
                            : null,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Full Name')),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _dobController, 
                      readOnly: true,
                      onTap: _pickDate,
                      decoration: const InputDecoration(labelText: 'Date of Birth', suffixIcon: Icon(Icons.calendar_today)),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedGender,
                      decoration: const InputDecoration(labelText: 'Gender'),
                      items: ['Male', 'Female', 'Other'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                      onChanged: (val) => setState(() => _selectedGender = val),
                    ),
                    const SizedBox(height: 16),
                    TextField(controller: _aadhaarController, decoration: const InputDecoration(labelText: 'Aadhaar Number'), keyboardType: TextInputType.number),
                    const SizedBox(height: 16),
                    TextField(controller: _panController, decoration: const InputDecoration(labelText: 'PAN Number (Optional)')),
                  ],
                ),
              ),
              // Step 1: Social
              Step(
                title: const Text('Social & Household'),
                isActive: _currentStep >= 1,
                content: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      value: _selectedReligion,
                      decoration: const InputDecoration(labelText: 'Religion'),
                      items: ['Hindu', 'Muslim', 'Christian', 'Sikh', 'Buddhist', 'Jain', 'Other'].map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
                      onChanged: (val) => setState(() => _selectedReligion = val),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedCaste,
                      decoration: const InputDecoration(labelText: 'Social Category (Caste)'),
                      items: ['General', 'OBC', 'SC', 'ST'].map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
                      onChanged: (val) => setState(() => _selectedCaste = val),
                    ),
                    const SizedBox(height: 16),
                    TextField(controller: TextEditingController(text: _selectedCommunity ?? ''), decoration: const InputDecoration(labelText: 'Specific Community/Sub-Caste (Optional)'), onChanged: (val) => _selectedCommunity = val),
                    const SizedBox(height: 16),
                    TextField(controller: _familySizeController, decoration: const InputDecoration(labelText: 'Family Size'), keyboardType: TextInputType.number),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedRation,
                      decoration: const InputDecoration(labelText: 'Ration Card Type'),
                      items: ['AAY', 'BPL', 'APL', 'None'].map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
                      onChanged: (val) => setState(() => _selectedRation = val),
                    ),
                  ],
                ),
              ),
              // Step 2: Location
              Step(
                title: const Text('Address & Location'),
                isActive: _currentStep >= 2,
                content: Column(
                  children: [
                    TextField(controller: _pincodeController, decoration: const InputDecoration(labelText: 'Pincode'), keyboardType: TextInputType.number),
                    const SizedBox(height: 16),
                    TextField(controller: _districtController, decoration: const InputDecoration(labelText: 'District')),
                    const SizedBox(height: 16),
                    TextField(controller: _stateController, decoration: const InputDecoration(labelText: 'State')),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedRuralUrban,
                      decoration: const InputDecoration(labelText: 'Rural / Urban Status'),
                      items: ['Rural', 'Urban', 'Semi-Urban'].map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
                      onChanged: (val) => setState(() => _selectedRuralUrban = val),
                    ),
                  ],
                ),
              ),
              // Step 3: Work & Fin
              Step(
                title: const Text('Work & Financial Basics'),
                isActive: _currentStep >= 3,
                content: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      value: _selectedEmployment,
                      decoration: const InputDecoration(labelText: 'Employment Status'),
                      items: ['Employed', 'Unemployed', 'Self-Employed'].map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
                      onChanged: (val) => setState(() => _selectedEmployment = val),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedOccupation,
                      decoration: const InputDecoration(labelText: 'Broad Occupation'),
                      items: ['Farmer', 'Student', 'Vendor', 'Business', 'Laborer', 'Other'].map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
                      onChanged: (val) => setState(() => _selectedOccupation = val),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedIncome,
                      decoration: const InputDecoration(labelText: 'Annual Income Level'),
                      items: ['< 1L', '1L - 3L', '3L - 5L', '> 5L'].map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
                      onChanged: (val) => setState(() => _selectedIncome = val),
                    ),
                    const SizedBox(height: 16),
                    TextField(controller: _bankDetailsController, decoration: const InputDecoration(labelText: 'Bank Account Number')),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedBankStatus,
                      decoration: const InputDecoration(labelText: 'Bank Account Status'),
                      items: ['Active', 'Dormant', 'No Account'].map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
                      onChanged: (val) => setState(() => _selectedBankStatus = val),
                    ),
                  ],
                ),
              ),
              // Step 4: Special
              Step(
                title: const Text('App-Specific Details (Optional)'),
                isActive: _currentStep >= 4,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Only fill the fields required for the schemes you want to apply for. Relevant fields will appear dynamically based on your previous answers.', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    const SizedBox(height: 16),
                    
                    DropdownButtonFormField<String>(
                      value: _selectedDisability,
                      decoration: const InputDecoration(labelText: 'Disability Status'),
                      items: ['Yes', 'No'].map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
                      onChanged: (val) => setState(() => _selectedDisability = val),
                    ),
                    const SizedBox(height: 16),
                    
                    DropdownButtonFormField<String>(
                      value: _selectedSeniorCitizen,
                      decoration: const InputDecoration(labelText: 'Senior Citizen Status'),
                      items: ['Yes', 'No'].map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
                      onChanged: (val) => setState(() => _selectedSeniorCitizen = val),
                    ),
                    const SizedBox(height: 16),
                    
                    TextField(controller: _healthConditionController, decoration: const InputDecoration(labelText: 'Specific Health Condition (if any)')),
                    const SizedBox(height: 16),
                    
                    if (_selectedGender == 'Female') ...[
                      DropdownButtonFormField<String>(
                        value: _selectedPregnancy,
                        decoration: const InputDecoration(labelText: 'Pregnancy / Lactating Status'),
                        items: ['Yes - First Child', 'Yes - Second Child', 'No'].map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
                        onChanged: (val) => setState(() => _selectedPregnancy = val),
                      ),
                      const SizedBox(height: 16),
                      TextField(controller: _healthRegistrationController, decoration: const InputDecoration(labelText: 'Health Registration Details (PICME etc.)')),
                      const SizedBox(height: 16),
                    ],
                    
                    if (_selectedOccupation == 'Farmer') ...[
                      TextField(controller: _landOwnershipController, decoration: const InputDecoration(labelText: 'Land Ownership Details')),
                      const SizedBox(height: 16),
                      TextField(controller: _landDetailsController, decoration: const InputDecoration(labelText: 'Land Holding Size (Acres)')),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _selectedFarmingType,
                        decoration: const InputDecoration(labelText: 'Type of Farming'),
                        items: ['Small/Marginal', 'Large', 'Tenant'].map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
                        onChanged: (val) => setState(() => _selectedFarmingType = val),
                      ),
                      const SizedBox(height: 16),
                      TextField(controller: _cropDetailsController, decoration: const InputDecoration(labelText: 'Primary Crops Grown')),
                      const SizedBox(height: 16),
                    ],

                    if (_selectedOccupation == 'Vendor' || _selectedOccupation == 'Business') ...[
                      DropdownButtonFormField<String>(
                        value: _selectedBusinessType,
                        decoration: const InputDecoration(labelText: 'Business Type'),
                        items: ['Retail', 'Wholesale', 'Manufacturing', 'Services', 'Street Vendor'].map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
                        onChanged: (val) => setState(() => _selectedBusinessType = val),
                      ),
                      const SizedBox(height: 16),
                      TextField(controller: _vendorCertificateController, decoration: const InputDecoration(labelText: 'Vendor Certificate Num (if any)')),
                      const SizedBox(height: 16),
                      TextField(controller: _businessPlanController, decoration: const InputDecoration(labelText: 'Business Plan Summary')),
                      const SizedBox(height: 16),
                    ],

                    if (_selectedOccupation == 'Student') ...[
                      DropdownButtonFormField<String>(
                        value: _selectedStudentStatus,
                        decoration: const InputDecoration(labelText: 'Student Status'),
                        items: ['Regular', 'Distance', 'Dropped Out'].map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
                        onChanged: (val) => setState(() => _selectedStudentStatus = val),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _selectedEducationLevel,
                        decoration: const InputDecoration(labelText: 'Current Education Level'),
                        items: ['Primary', '8th Pass', '10th Pass', '12th Pass', 'Graduate', 'Post-Graduate'].map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
                        onChanged: (val) => setState(() => _selectedEducationLevel = val),
                      ),
                      const SizedBox(height: 16),
                      TextField(controller: _schoolDetailsController, decoration: const InputDecoration(labelText: 'School/College Name')),
                      const SizedBox(height: 16),
                      TextField(controller: _academicDetailsController, decoration: const InputDecoration(labelText: 'Academic Performance (%)')),
                      const SizedBox(height: 16),
                    ],

                    if (_selectedEmployment == 'Employed' || _selectedOccupation == 'Laborer') ...[
                      TextField(controller: _employerDetailsController, decoration: const InputDecoration(labelText: 'Employer Details (Company/Contractor)')),
                      const SizedBox(height: 16),
                      TextField(controller: _salaryRangeController, decoration: const InputDecoration(labelText: 'Salary Range/Daily Wage')),
                      const SizedBox(height: 16),
                    ],

                    DropdownButtonFormField<String>(
                      value: _selectedHousingStatus,
                      decoration: const InputDecoration(labelText: 'Housing Status'),
                      items: ['Kutcha (Temporary)', 'Pucca (Permanent)', 'Rented'].map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
                      onChanged: (val) => setState(() => _selectedHousingStatus = val),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
