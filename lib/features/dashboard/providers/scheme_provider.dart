import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/scheme_model.dart';
import '../../profile/models/user_profile.dart';

class SchemeProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  List<SchemeModel> _allSchemes = [];
  List<SchemeModel> get allSchemes => _allSchemes;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> fetchSchemes() async {
    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _db.collection('Schemes').get();
      _allSchemes = snapshot.docs.map((doc) => SchemeModel.fromMap(doc.data(), doc.id)).toList();
      
      // If DB is empty, let's inject comprehensive mock data for display
      if (_allSchemes.isEmpty) {
        _allSchemes = _getMockSchemes();
      }
    } catch (e) {
      debugPrint("Error fetching schemes: \$e");
      _allSchemes = _getMockSchemes(); // Fallback to mock
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<SchemeModel> getEligibleSchemes(UserProfile? profile) {
    if (profile == null) return _allSchemes; 
    
    return _allSchemes.where((scheme) {
      // 1. Occupation Check
      bool matchesOccupation = scheme.eligibleOccupations.isEmpty || 
        scheme.eligibleOccupations.contains(profile.occupation ?? 'Any') ||
        (scheme.category == 'Employment & Business' && (profile.employmentStatus == 'Unemployed' || profile.employmentStatus == 'Self-Employed'));
      
      // 2. Gender Check
      bool matchesGender = scheme.eligibleGenders.isEmpty || 
        scheme.eligibleGenders.contains(profile.gender ?? 'Any');
      
      // 3. Income Check
      bool matchesIncome = scheme.eligibleIncomeLevels.isEmpty || 
        scheme.eligibleIncomeLevels.contains(profile.incomeLevel ?? 'Any') ||
        ((profile.rationCardStatus == 'BPL' || profile.rationCardStatus == 'AAY') && scheme.eligibleIncomeLevels.contains('< 1L'));
      
      // 4. Special Conditions Check
      bool matchesStudent = true;
      if (scheme.id == 'scholarship' && (profile.studentStatus == 'Dropped Out' || profile.occupation != 'Student')) {
         matchesStudent = false;
      }
      
      bool matchesPregnancy = true;
      if (scheme.id == 'pmmvy' && (profile.pregnancyStatus == 'No' || profile.gender != 'Female')) {
         matchesPregnancy = false;
      }
      
      return matchesOccupation && matchesGender && matchesIncome && matchesStudent && matchesPregnancy;
    }).toList();
  }

  List<SchemeModel> _getMockSchemes() {
    return [
      SchemeModel(
        id: 'pm-kisan',
        title: 'PM-KISAN',
        description: 'Financial benefit of ₹6000 per year to eligible farmer families.',
        benefits: '₹2000 per 4 months directly to bank account.',
        category: 'Agriculture',
        requiredDocuments: ['Aadhaar Card', 'Land Ownership Record', 'Bank Passbook'],
        eligibleOccupations: ['Farmer'],
        eligibleGenders: [],
        eligibleIncomeLevels: [],
      ),
      SchemeModel(
        id: 'pmjdy',
        title: 'PM Jan Dhan Yojana (PMJDY)',
        description: 'Zero-balance bank account, ₹2 lakh accidental insurance cover.',
        benefits: 'Financial Inclusion and Direct Benefit Transfer (DBT) access.',
        category: 'Financial Inclusion',
        requiredDocuments: ['Aadhaar Card', 'Address Proof', 'Passport Photo'],
        eligibleOccupations: [],
        eligibleGenders: [],
        eligibleIncomeLevels: [],
      ),
      SchemeModel(
        id: 'pm-mudra',
        title: 'PM Mudra Yojana (PMMY)',
        description: 'Loans up to ₹10 lakh for Small businesses and MSMEs.',
        benefits: 'Working capital and term loans (Shishu, Kishore, Tarun).',
        category: 'Employment & Business',
        requiredDocuments: ['Aadhaar Card', 'PAN Card', 'Business Proof', 'Income Proof'],
        eligibleOccupations: ['Business', 'Vendor', 'Self-Employed'],
        eligibleGenders: [],
        eligibleIncomeLevels: [],
      ),
      SchemeModel(
        id: 'ayushman-bharat',
        title: 'Ayushman Bharat (PM-JAY)',
        description: 'Health insurance for economically vulnerable families.',
        benefits: '₹5 lakh health insurance per family per year.',
        category: 'Healthcare',
        requiredDocuments: ['Aadhaar Card', 'Ration Card', 'Income Certificate'],
        eligibleOccupations: [],
        eligibleGenders: [],
        eligibleIncomeLevels: ['< 1L', '1L - 3L'],
      ),
      SchemeModel(
        id: 'ujjwala',
        title: 'PM Ujjwala Yojana',
        description: 'LPG connections to women from below poverty line households.',
        benefits: 'Free LPG connection.',
        category: 'Women & Child',
        requiredDocuments: ['Aadhaar Card', 'BPL Ration Card', 'Bank Passbook'],
        eligibleOccupations: [],
        eligibleGenders: ['Female'],
        eligibleIncomeLevels: ['< 1L'],
      ),
      SchemeModel(
        id: 'scholarship',
        title: 'National Scholarship Schemes',
        description: 'Financial aid for students (SC/ST/OBC/Minority).',
        benefits: 'Fee reimbursement and monthly stipend.',
        category: 'Education',
        requiredDocuments: ['Aadhaar Card', 'Caste Certificate', 'Income Certificate', 'Academic Records'],
        eligibleOccupations: ['Student'],
        eligibleGenders: [],
        eligibleIncomeLevels: ['< 1L', '1L - 3L'],
      ),
      SchemeModel(
        id: 'pmay',
        title: 'PMAY (Housing)',
        description: 'Housing subsidy and financial assistance for EWS/LIG.',
        benefits: 'Interest subsidy on housing loans.',
        category: 'Housing',
        requiredDocuments: ['Aadhaar Card', 'Income Certificate', 'Housing Status Proof'],
        eligibleOccupations: [],
        eligibleGenders: [],
        eligibleIncomeLevels: ['< 1L', '1L - 3L'],
      ),
      SchemeModel(
        id: 'pm-svanidhi',
        title: 'PM SVANidhi',
        description: 'Working capital loans for street vendors.',
        benefits: '₹10,000–₹50,000 micro-credit facility.',
        category: 'Employment & Business',
        requiredDocuments: ['Aadhaar Card', 'Vendor Certificate', 'Bank Passbook'],
        eligibleOccupations: ['Vendor'],
        eligibleGenders: [],
        eligibleIncomeLevels: [],
      ),
      SchemeModel(
        id: 'mgnrega',
        title: 'MGNREGA',
        description: '100 days guaranteed wage employment for rural households.',
        benefits: 'Unskilled wage employment guarantee.',
        category: 'Employment',
        requiredDocuments: ['Aadhaar Card', 'Address Proof (Rural)', 'Bank Passbook'],
        eligibleOccupations: ['Laborer', 'Unemployed'],
        eligibleGenders: [],
        eligibleIncomeLevels: ['< 1L'],
      ),
      SchemeModel(
        id: 'pmmvy',
        title: 'PM Matru Vandana Yojana',
        description: 'Maternity benefit for pregnant and lactating women.',
        benefits: '₹5000 maternity benefit in installments.',
        category: 'Women & Child',
        requiredDocuments: ['Aadhaar Card', 'Health Registration Details', 'Bank Passbook'],
        eligibleOccupations: [],
        eligibleGenders: ['Female'],
        eligibleIncomeLevels: ['< 1L', '1L - 3L'],
      ),
    ];
  }
}
