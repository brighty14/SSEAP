class UserProfile {
  final String uid;
  final String phone;
  
  // Identity & Demographics
  String? profilePic;
  String? name;
  String? dob;
  String? gender;
  String? aadhaar;
  String? pan;

  // Social & Household
  String? caste;
  String? community;
  String? religion;
  int? familySize;
  String? rationCardStatus;

  // Economic, Occupation, Financial
  String? incomeLevel;
  String? occupation;
  String? employmentStatus;
  String? bankAccountDetails;
  String? bankAccountStatus;

  // Location
  String? pincode;
  String? state;
  String? district;
  String? ruralUrbanStatus;

  // Special Conditions & Health
  String? disabilityStatus;
  String? pregnancyStatus;
  String? seniorCitizenStatus;
  String? healthCondition;
  String? healthRegistrationDetails;

  // Agriculture specific
  String? landOwnershipDetails;
  String? farmingType;
  String? landDetails;
  String? cropDetails;

  // Business & Vendor
  String? businessType;
  String? vendorCertificate;
  String? businessPlan;

  // Education
  String? studentStatus;
  String? schoolDetails;
  String? academicDetails;
  String? educationLevel;

  // Employment specifics
  String? employerDetails;
  String? salaryRange;

  // Housing
  String? housingStatus;

  UserProfile({
    required this.uid,
    required this.phone,
    this.profilePic,
    this.name,
    this.dob,
    this.gender,
    this.aadhaar,
    this.pan,
    this.caste,
    this.community,
    this.religion,
    this.familySize,
    this.rationCardStatus,
    this.incomeLevel,
    this.occupation,
    this.employmentStatus,
    this.bankAccountDetails,
    this.bankAccountStatus,
    this.pincode,
    this.state,
    this.district,
    this.ruralUrbanStatus,
    this.disabilityStatus,
    this.pregnancyStatus,
    this.seniorCitizenStatus,
    this.healthCondition,
    this.healthRegistrationDetails,
    this.landOwnershipDetails,
    this.farmingType,
    this.landDetails,
    this.cropDetails,
    this.businessType,
    this.vendorCertificate,
    this.businessPlan,
    this.studentStatus,
    this.schoolDetails,
    this.academicDetails,
    this.educationLevel,
    this.employerDetails,
    this.salaryRange,
    this.housingStatus,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'phone': phone,
      'profilePic': profilePic,
      'name': name,
      'dob': dob,
      'gender': gender,
      'aadhaar': aadhaar,
      'pan': pan,
      'caste': caste,
      'community': community,
      'religion': religion,
      'familySize': familySize,
      'rationCardStatus': rationCardStatus,
      'incomeLevel': incomeLevel,
      'occupation': occupation,
      'employmentStatus': employmentStatus,
      'bankAccountDetails': bankAccountDetails,
      'bankAccountStatus': bankAccountStatus,
      'pincode': pincode,
      'state': state,
      'district': district,
      'ruralUrbanStatus': ruralUrbanStatus,
      'disabilityStatus': disabilityStatus,
      'pregnancyStatus': pregnancyStatus,
      'seniorCitizenStatus': seniorCitizenStatus,
      'healthCondition': healthCondition,
      'healthRegistrationDetails': healthRegistrationDetails,
      'landOwnershipDetails': landOwnershipDetails,
      'farmingType': farmingType,
      'landDetails': landDetails,
      'cropDetails': cropDetails,
      'businessType': businessType,
      'vendorCertificate': vendorCertificate,
      'businessPlan': businessPlan,
      'studentStatus': studentStatus,
      'schoolDetails': schoolDetails,
      'academicDetails': academicDetails,
      'educationLevel': educationLevel,
      'employerDetails': employerDetails,
      'salaryRange': salaryRange,
      'housingStatus': housingStatus,
      'updatedAt': DateTime.now().toIso8601String(),
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map, String uid) {
    return UserProfile(
      uid: uid,
      phone: map['phone'] ?? '',
      profilePic: map['profilePic'],
      name: map['name'],
      dob: map['dob'],
      gender: map['gender'],
      aadhaar: map['aadhaar'],
      pan: map['pan'],
      caste: map['caste'],
      community: map['community'],
      religion: map['religion'],
      familySize: map['familySize'],
      rationCardStatus: map['rationCardStatus'],
      incomeLevel: map['incomeLevel'],
      occupation: map['occupation'],
      employmentStatus: map['employmentStatus'],
      bankAccountDetails: map['bankAccountDetails'],
      bankAccountStatus: map['bankAccountStatus'],
      pincode: map['pincode'],
      state: map['state'],
      district: map['district'],
      ruralUrbanStatus: map['ruralUrbanStatus'],
      disabilityStatus: map['disabilityStatus'],
      pregnancyStatus: map['pregnancyStatus'],
      seniorCitizenStatus: map['seniorCitizenStatus'],
      healthCondition: map['healthCondition'],
      healthRegistrationDetails: map['healthRegistrationDetails'],
      landOwnershipDetails: map['landOwnershipDetails'],
      farmingType: map['farmingType'],
      landDetails: map['landDetails'],
      cropDetails: map['cropDetails'],
      businessType: map['businessType'],
      vendorCertificate: map['vendorCertificate'],
      businessPlan: map['businessPlan'],
      studentStatus: map['studentStatus'],
      schoolDetails: map['schoolDetails'],
      academicDetails: map['academicDetails'],
      educationLevel: map['educationLevel'],
      employerDetails: map['employerDetails'],
      salaryRange: map['salaryRange'],
      housingStatus: map['housingStatus'],
    );
  }
}
