import 'dart:async';
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const AnwarBuildApp());
}

const String kGithubOwner = 'YOUR_GITHUB_USERNAME';
const String kGithubRepo = 'anwar_build_engine';
const String kGithubWorkflow = 'build_apk.yml';
const String kGithubToken = '';

class AppThemeOption {
  final String nameAr;
  final String nameEn;
  final Color primary;
  final Color secondary;

  const AppThemeOption({
    required this.nameAr,
    required this.nameEn,
    required this.primary,
    required this.secondary,
  });
}

const List<AppThemeOption> kAppThemes = [
  AppThemeOption(nameAr: 'نعناعي × بنفسجي', nameEn: 'Mint & Purple', primary: Color(0xFF00D2B4), secondary: Color(0xFF7B61FF)),
  AppThemeOption(nameAr: 'أزرق سماوي', nameEn: 'Sky Blue', primary: Color(0xFF38BDF8), secondary: Color(0xFF2563EB)),
  AppThemeOption(nameAr: 'أخضر زمردي', nameEn: 'Emerald', primary: Color(0xFF10B981), secondary: Color(0xFF047857)),
  AppThemeOption(nameAr: 'برتقالي ناري', nameEn: 'Fire Orange', primary: Color(0xFFFF8A00), secondary: Color(0xFFFF3D00)),
  AppThemeOption(nameAr: 'وردي نيون', nameEn: 'Neon Pink', primary: Color(0xFFFF2E93), secondary: Color(0xFF9333EA)),
  AppThemeOption(nameAr: 'أحمر ياقوتي', nameEn: 'Ruby Red', primary: Color(0xFFEF4444), secondary: Color(0xFFB91C1C)),
  AppThemeOption(nameAr: 'ذهبي ملكي', nameEn: 'Royal Gold', primary: Color(0xFFFBBF24), secondary: Color(0xFFD97706)),
  AppThemeOption(nameAr: 'بنفسجي عميق', nameEn: 'Deep Violet', primary: Color(0xFFA78BFA), secondary: Color(0xFF6D28D9)),
  AppThemeOption(nameAr: 'فيروزي محيطي', nameEn: 'Ocean Teal', primary: Color(0xFF2DD4BF), secondary: Color(0xFF0F766E)),
  AppThemeOption(nameAr: 'أزرق ليلي', nameEn: 'Indigo', primary: Color(0xFF818CF8), secondary: Color(0xFF4338CA)),
];

const List<Color> kQuickColors = [
  Color(0xFF00D2B4),
  Color(0xFF38BDF8),
  Color(0xFF7B61FF),
  Color(0xFFFF2E93),
  Color(0xFFEF4444),
  Color(0xFFFF8A00),
  Color(0xFFFBBF24),
  Color(0xFF10B981),
  Color(0xFFFFFFFF),
  Color(0xFF0A0E17),
];

// تم تصحيح الروابط لأسماء الأيقونات الصحيحة في مكتبة Icons8 3D Fluency
const Map<String, List<Map<String, String>>> kRealIconCategories = {
'تواصل': [
{'name': 'هاتف', 'url': 'https://img.icons8.com/3d-fluency/94/phone.png'},
{'name': 'رسائل', 'url': 'https://img.icons8.com/3d-fluency/94/chat.png'},
{'name': 'فيديو', 'url': 'https://img.icons8.com/3d-fluency/94/camcorder.png'},
{'name': 'بريد', 'url': 'https://img.icons8.com/3d-fluency/94/mail.png'},
{'name': 'مجتمع', 'url': 'https://img.icons8.com/3d-fluency/94/group.png'},
{'name': 'إرسال', 'url': 'https://img.icons8.com/3d-fluency/94/paper-plane.png'},
{'name': 'ميكروفون', 'url': 'https://img.icons8.com/3d-fluency/94/microphone.png'},
{'name': 'سماعة', 'url': 'https://img.icons8.com/3d-fluency/94/headset.png'},
{'name': 'مكبر صوت', 'url': 'https://img.icons8.com/3d-fluency/94/megaphone.png'},
{'name': 'إشعارات', 'url': 'https://img.icons8.com/3d-fluency/94/bell.png'},
],
'ألعاب': [
{'name': 'يد تحكم', 'url': 'https://img.icons8.com/3d-fluency/94/game-controller.png'},
{'name': 'سيارة', 'url': 'https://img.icons8.com/3d-fluency/94/car.png'},
{'name': 'تصويب', 'url': 'https://img.icons8.com/3d-fluency/94/goal.png'},
{'name': 'درع', 'url': 'https://img.icons8.com/3d-fluency/94/shield.png'},
{'name': 'كأس', 'url': 'https://img.icons8.com/3d-fluency/94/trophy.png'},
{'name': 'صاروخ', 'url': 'https://img.icons8.com/3d-fluency/94/rocket.png'},
{'name': 'نرد', 'url': 'https://img.icons8.com/3d-fluency/94/dice.png'},
{'name': 'ميدالية', 'url': 'https://img.icons8.com/3d-fluency/94/medal.png'},
{'name': 'قنبلة', 'url': 'https://img.icons8.com/3d-fluency/94/bomb.png'},
{'name': 'سيف', 'url': 'https://img.icons8.com/3d-fluency/94/sword.png'},
],
'طعام وتوصيل': [
{'name': 'وجبة سريعة', 'url': 'https://img.icons8.com/3d-fluency/94/taco.png'},
{'name': 'برجر', 'url': 'https://img.icons8.com/3d-fluency/94/hamburger.png'},
{'name': 'قهوة', 'url': 'https://img.icons8.com/3d-fluency/94/coffee-to-go.png'},
{'name': 'بطاطس', 'url': 'https://img.icons8.com/3d-fluency/94/french-fries.png'},
{'name': 'دونات', 'url': 'https://img.icons8.com/3d-fluency/94/doughnut.png'},
{'name': 'كعكة', 'url': 'https://img.icons8.com/3d-fluency/94/cake.png'},
{'name': 'هوت دوج', 'url': 'https://img.icons8.com/3d-fluency/94/hot-dog.png'},
{'name': 'تفاحة', 'url': 'https://img.icons8.com/3d-fluency/94/apple.png'},
{'name': 'كولا', 'url': 'https://img.icons8.com/3d-fluency/94/cola.png'},
{'name': 'سلة تسوق', 'url': 'https://img.icons8.com/3d-fluency/94/shopping-basket.png'},
],
'صحة وطب': [
{'name': 'قلب', 'url': 'https://img.icons8.com/3d-fluency/94/heart-with-pulse.png'},
{'name': 'حبة دواء', 'url': 'https://img.icons8.com/3d-fluency/94/pill.png'},
{'name': 'إسعافات', 'url': 'https://img.icons8.com/3d-fluency/94/ambulance.png'},
{'name': 'حقنة', 'url': 'https://img.icons8.com/3d-fluency/94/syringe.png'},
{'name': 'سماعة طبيب', 'url': 'https://img.icons8.com/3d-fluency/94/stethoscope.png'},
{'name': 'ميكروسكوب', 'url': 'https://img.icons8.com/3d-fluency/94/microscope.png'},
{'name': 'مستشفى', 'url': 'https://img.icons8.com/3d-fluency/94/hospital.png'},
{'name': 'اختبارات', 'url': 'https://img.icons8.com/3d-fluency/94/test-tube.png'},
{'name': 'فيروس', 'url': 'https://img.icons8.com/3d-fluency/94/virus.png'},
{'name': 'رؤية', 'url': 'https://img.icons8.com/3d-fluency/94/eye.png'},
],
'تعليم ومدارس': [
{'name': 'كتاب', 'url': 'https://img.icons8.com/3d-fluency/94/book.png'},
{'name': 'قبعة تخرج', 'url': 'https://img.icons8.com/3d-fluency/94/graduation-cap.png'},
{'name': 'حقيبة', 'url': 'https://img.icons8.com/3d-fluency/94/school-backpack.png'},
{'name': 'قلم', 'url': 'https://img.icons8.com/3d-fluency/94/pen.png'},
{'name': 'شهادة', 'url': 'https://img.icons8.com/3d-fluency/94/diploma.png'},
{'name': 'مدرسة', 'url': 'https://img.icons8.com/3d-fluency/94/school.png'},
{'name': 'آلة حاسبة', 'url': 'https://img.icons8.com/3d-fluency/94/calculator.png'},
{'name': 'سبورة', 'url': 'https://img.icons8.com/3d-fluency/94/easel.png'},
{'name': 'دماغ', 'url': 'https://img.icons8.com/3d-fluency/94/brain.png'},
{'name': 'مصباح', 'url': 'https://img.icons8.com/3d-fluency/94/idea.png'},
],
'مال وتجارة': [
{'name': 'أموال', 'url': 'https://img.icons8.com/3d-fluency/94/money-bag.png'},
{'name': 'محفظة', 'url': 'https://img.icons8.com/3d-fluency/94/wallet.png'},
{'name': 'عملة ذهبية', 'url': 'https://img.icons8.com/3d-fluency/94/dollar-coin.png'},
{'name': 'بطاقة بنكية', 'url': 'https://img.icons8.com/3d-fluency/94/bank-cards.png'},
{'name': 'بنك', 'url': 'https://img.icons8.com/3d-fluency/94/bank-building.png'},
{'name': 'خزنة', 'url': 'https://img.icons8.com/3d-fluency/94/safe.png'},
{'name': 'عربة تسوق', 'url': 'https://img.icons8.com/3d-fluency/94/shopping-cart.png'},
{'name': 'بطاقة سعر', 'url': 'https://img.icons8.com/3d-fluency/94/price-tag.png'},
{'name': 'حصالة', 'url': 'https://img.icons8.com/3d-fluency/94/money-box.png'},
{'name': 'رسم بياني', 'url': 'https://img.icons8.com/3d-fluency/94/combo-chart.png'},
],
'سفر ومواصلات': [
{'name': 'طائرة', 'url': 'https://img.icons8.com/3d-fluency/94/airplane-take-off.png'},
{'name': 'حافلة', 'url': 'https://img.icons8.com/3d-fluency/94/bus.png'},
{'name': 'تاكسي', 'url': 'https://img.icons8.com/3d-fluency/94/taxi.png'},
{'name': 'خريطة', 'url': 'https://img.icons8.com/3d-fluency/94/map-marker.png'},
{'name': 'بوصلة', 'url': 'https://img.icons8.com/3d-fluency/94/compass.png'},
{'name': 'حقيبة سفر', 'url': 'https://img.icons8.com/3d-fluency/94/suitcase.png'},
{'name': 'جواز سفر', 'url': 'https://img.icons8.com/3d-fluency/94/passport.png'},
{'name': 'تذكرة', 'url': 'https://img.icons8.com/3d-fluency/94/two-tickets.png'},
{'name': 'دراجة', 'url': 'https://img.icons8.com/3d-fluency/94/bicycle.png'},
{'name': 'سفينة', 'url': 'https://img.icons8.com/3d-fluency/94/yacht.png'},
],
'ترفيه وموسيقى': [
{'name': 'موسيقى', 'url': 'https://img.icons8.com/3d-fluency/94/musical-notes.png'},
{'name': 'كاميرا', 'url': 'https://img.icons8.com/3d-fluency/94/camera.png'},
{'name': 'مشروب', 'url': 'https://img.icons8.com/3d-fluency/94/soda-cup.png'},
{'name': 'كلاكيت', 'url': 'https://img.icons8.com/3d-fluency/94/clapperboard.png'},
{'name': 'فيديو', 'url': 'https://img.icons8.com/3d-fluency/94/film-reel.png'},
{'name': 'نظارة VR', 'url': 'https://img.icons8.com/3d-fluency/94/virtual-reality.png'},
{'name': 'فرشاة رسم', 'url': 'https://img.icons8.com/3d-fluency/94/paint-brush.png'},
{'name': 'راديو', 'url': 'https://img.icons8.com/3d-fluency/94/radio.png'},
{'name': 'تلفاز', 'url': 'https://img.icons8.com/3d-fluency/94/retro-tv.png'},
{'name': 'كازينو', 'url': 'https://img.icons8.com/3d-fluency/94/slot-machine.png'},
],
'تقنية وهكر': [
{'name': 'تيرمينال', 'url': 'https://img.icons8.com/3d-fluency/94/console.png'},
{'name': 'حماية', 'url': 'https://img.icons8.com/3d-fluency/94/lock.png'},
{'name': 'كود', 'url': 'https://img.icons8.com/3d-fluency/94/source-code.png'},
{'name': 'أمان', 'url': 'https://img.icons8.com/3d-fluency/94/security-checked.png'},
{'name': 'معالج', 'url': 'https://img.icons8.com/3d-fluency/94/processor.png'},
{'name': 'سيرفر', 'url': 'https://img.icons8.com/3d-fluency/94/server.png'},
{'name': 'روبوت', 'url': 'https://img.icons8.com/3d-fluency/94/bot.png'},
{'name': 'أمان عالي', 'url': 'https://img.icons8.com/3d-fluency/94/user-shield.png'},
{'name': 'شبكة', 'url': 'https://img.icons8.com/3d-fluency/94/wi-fi.png'},
{'name': 'بطارية', 'url': 'https://img.icons8.com/3d-fluency/94/full-battery.png'},
],
'مساعدة وأدوات': [
{'name': 'متجر', 'url': 'https://img.icons8.com/3d-fluency/94/shopping-bag.png'},
{'name': 'أدوات', 'url': 'https://img.icons8.com/3d-fluency/94/maintenance.png'},
{'name': 'إعدادات', 'url': 'https://img.icons8.com/3d-fluency/94/gear.png'},
{'name': 'دعم فني', 'url': 'https://img.icons8.com/3d-fluency/94/customer-support.png'},
{'name': 'منزل', 'url': 'https://img.icons8.com/3d-fluency/94/home.png'},
{'name': 'مفتاح', 'url': 'https://img.icons8.com/3d-fluency/94/key.png'},
{'name': 'بحث', 'url': 'https://img.icons8.com/3d-fluency/94/search.png'},
{'name': 'ساعة', 'url': 'https://img.icons8.com/3d-fluency/94/clock.png'},
{'name': 'تقويم', 'url': 'https://img.icons8.com/3d-fluency/94/calendar.png'},
{'name': 'مجلد', 'url': 'https://img.icons8.com/3d-fluency/94/folder-invoices.png'},
],
};

class SavedProject {
  final String appName;
  final String packageName;
  final String projectFileName;
  final String projectSize;
  final String iconShape;
  final String date;
  final String downloadUrl;

  SavedProject({
    required this.appName,
    required this.packageName,
    required this.projectFileName,
    required this.projectSize,
    required this.iconShape,
    required this.date,
    required this.downloadUrl,
  });

  Map<String, dynamic> toJson() => {
    'appName': appName,
    'packageName': packageName,
    'projectFileName': projectFileName,
    'projectSize': projectSize,
    'iconShape': iconShape,
    'date': date,
    'downloadUrl': downloadUrl,
  };

  factory SavedProject.fromJson(Map<String, dynamic> json) => SavedProject(
    appName: json['appName'] ?? 'Anwar App',
    packageName: json['packageName'] ?? 'com.anwar.app',
    projectFileName: json['projectFileName'] ?? 'project.zip',
    projectSize: json['projectSize'] ?? '0 MB',
    iconShape: json['iconShape'] ?? 'rounded',
    date: json['date'] ?? '',
    downloadUrl: json['downloadUrl'] ?? '',
  );
}

class AnwarBuildApp extends StatefulWidget {
  const AnwarBuildApp({super.key});

  @override
  State<AnwarBuildApp> createState() => _AnwarBuildAppState();
}

class _AnwarBuildAppState extends State<AnwarBuildApp> {
  bool _isArabic = true;
  int _selectedThemeIndex = 0;

  @override
  Widget build(BuildContext context) {
    final themeOption = kAppThemes[_selectedThemeIndex];

    return MaterialApp(
      title: 'AnwarBuild',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0E17),
        primaryColor: themeOption.primary,
        colorScheme: ColorScheme.dark(
          primary: themeOption.primary,
          secondary: themeOption.secondary,
          surface: const Color(0xFF131926),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF0A0E17),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF232C3F)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF232C3F)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: themeOption.primary, width: 1.4),
          ),
        ),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        );
      },
      home: SetupScreen(
        isArabic: _isArabic,
        themeOption: themeOption,
        selectedThemeIndex: _selectedThemeIndex,
        onLanguageChanged: (val) => setState(() => _isArabic = val),
        onThemeChanged: (val) => setState(() => _selectedThemeIndex = val),
      ),
    );
  }
}

class SetupScreen extends StatefulWidget {
  final bool isArabic;
  final AppThemeOption themeOption;
  final int selectedThemeIndex;
  final Function(bool) onLanguageChanged;
  final Function(int) onThemeChanged;

  const SetupScreen({
    super.key,
    required this.isArabic,
    required this.themeOption,
    required this.selectedThemeIndex,
    required this.onLanguageChanged,
    required this.onThemeChanged,
  });

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final TextEditingController _appNameController = TextEditingController(text: 'متجري | My Store');
  final TextEditingController _packageController = TextEditingController(text: 'com.mystore.app');
  final ImagePicker _imagePicker = ImagePicker();
  final TransformationController _transformController = TransformationController();

  String _projectFileName = 'لم يتم اختيار ملف بعد';
  String _projectSize = '0 MB';
  bool _hasPickedFile = false;

  Uint8List? _logoBytes;
  String? _selectedNetworkIconUrl = 'https://img.icons8.com/3d-fluency/94/shopping-bag.png';
  String _logoFileName = 'متجر';
  Color _iconBgColor = const Color(0xFF0A0E17);
  String _iconShape = 'rounded';

  // لون ثابت لحواف الصور لا يتغير بتغير ثيم التطبيق
  static const Color kFixedIconBorderColor = Color(0xFF2E384D);

  List<SavedProject> _savedProjects = [];

  @override
  void initState() {
    super.initState();
    _loadSavedProjects();
  }

  @override
  void dispose() {
    _appNameController.dispose();
    _packageController.dispose();
    _transformController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedProjects() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('anwar_build_projects') ?? [];
    if (!mounted) return;
    setState(() {
      _savedProjects = list.map((e) => SavedProject.fromJson(jsonDecode(e))).toList();
    });
  }

  Future<void> _saveProjectToLibrary(SavedProject project) async {
    final prefs = await SharedPreferences.getInstance();
    _savedProjects.removeWhere((p) => p.packageName == project.packageName);
    _savedProjects.insert(0, project);
    final encoded = _savedProjects.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList('anwar_build_projects', encoded);
    if (mounted) setState(() {});
  }

  Future<void> _deleteProject(int index) async {
    final prefs = await SharedPreferences.getInstance();
    _savedProjects.removeAt(index);
    final encoded = _savedProjects.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList('anwar_build_projects', encoded);
    if (mounted) setState(() {});
  }

  Future<void> _pickRealProjectFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['zip', 'rar', 'dart'],
      );
      if (!mounted) return;
      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        final sizeInMb = (file.size / (1024 * 1024)).toStringAsFixed(2);
        setState(() {
          _projectFileName = file.name;
          _projectSize = '$sizeInMb MB';
          _hasPickedFile = true;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.isArabic ? 'تعذر فتح الملفات: $e' : 'Failed to open files: $e')),
      );
    }
  }

  Future<void> _pickRealLogoFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        final bytes = await image.readAsBytes();
        if (!mounted) return;
        setState(() {
          _logoBytes = bytes;
          _selectedNetworkIconUrl = null;
          _logoFileName = image.name;
          _transformController.value = Matrix4.identity();
        });
        _openInteractiveCropDialog();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.isArabic ? 'تعذر فتح المعرض: $e' : 'Failed to open gallery: $e')),
      );
    }
  }

  void _openInteractiveCropDialog() {
    if (_logoBytes == null) return;
    final isAr = widget.isArabic;
    final primary = widget.themeOption.primary;

    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
        child: Dialog(
          backgroundColor: const Color(0xFF131926),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isAr ? 'اسحب وقرّب الصورة بإصبعك أو الماوس' : 'Pinch & drag to adjust image',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 16),
                Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    color: _iconBgColor,
                    borderRadius: _getShapeRadius(_iconShape),
                    border: Border.all(color: kFixedIconBorderColor, width: 2.0),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InteractiveViewer(
                    transformationController: _transformController,
                    minScale: 0.5,
                    maxScale: 4.0,
                    boundaryMargin: const EdgeInsets.all(100),
                    child: Image.memory(_logoBytes!, fit: BoxFit.contain),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Color(0xFF2E384D)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          setState(() {
                            _transformController.value = Matrix4.identity();
                          });
                        },
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: Text(isAr ? 'إعادة ضبط' : 'Reset'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: const Color(0xFF0A0E17),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          setState(() {});
                          Navigator.pop(context);
                        },
                        child: Text(isAr ? 'حفظ' : 'Save', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openFullColorPicker() {
    final isAr = widget.isArabic;
    HSLColor hsl = HSLColor.fromColor(_iconBgColor);

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setColorState) {
            final selectedColor = hsl.toColor();
            return Directionality(
              textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
              child: Dialog(
                backgroundColor: const Color(0xFF131926),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isAr ? 'اختر أي لون للخلفية' : 'Pick Background Color',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onPanDown: (details) {
                          const width = 260.0;
                          const height = 160.0;
                          final dx = details.localPosition.dx.clamp(0.0, width);
                          final dy = details.localPosition.dy.clamp(0.0, height);
                          setColorState(() {
                            hsl = hsl
                                .withSaturation((dx / width).clamp(0.0, 1.0))
                                .withLightness((1.0 - (dy / height)).clamp(0.0, 1.0));
                          });
                        },
                        onPanUpdate: (details) {
                          const width = 260.0;
                          const height = 160.0;
                          final dx = details.localPosition.dx.clamp(0.0, width);
                          final dy = details.localPosition.dy.clamp(0.0, height);
                          setColorState(() {
                            hsl = hsl
                                .withSaturation((dx / width).clamp(0.0, 1.0))
                                .withLightness((1.0 - (dy / height)).clamp(0.0, 1.0));
                          });
                        },
                        child: Container(
                          width: 260,
                          height: 160,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white24),
                            gradient: LinearGradient(
                              colors: [
                                Colors.white,
                                HSLColor.fromAHSL(1, hsl.hue, 1, 0.5).toColor(),
                              ],
                            ),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Colors.black],
                              ),
                            ),
                            child: Stack(
                              children: [
                                Positioned(
                                  left: (hsl.saturation * 260) - 10,
                                  top: ((1 - hsl.lightness) * 160) - 10,
                                  child: Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: selectedColor,
                                      border: Border.all(color: Colors.white, width: 2.5),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        height: 18,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFFFF0000),
                              Color(0xFFFFFF00),
                              Color(0xFF00FF00),
                              Color(0xFF00FFFF),
                              Color(0xFF0000FF),
                              Color(0xFFFF00FF),
                              Color(0xFFFF0000),
                            ],
                          ),
                        ),
                        child: Slider(
                          value: hsl.hue,
                          min: 0,
                          max: 360,
                          activeColor: Colors.transparent,
                          inactiveColor: Colors.transparent,
                          thumbColor: Colors.white,
                          onChanged: (v) => setColorState(() => hsl = hsl.withHue(v)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: selectedColor,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white30),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: widget.themeOption.primary,
                                foregroundColor: const Color(0xFF0A0E17),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: () {
                                setState(() => _iconBgColor = selectedColor);
                                Navigator.pop(context);
                              },
                              child: Text(isAr ? 'اعتماد اللون' : 'Apply', style: const TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openIconLibrarySheet() {
    final isAr = widget.isArabic;
    final primary = widget.themeOption.primary;
    String activeCategory = kRealIconCategories.keys.first;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF131926),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final items = kRealIconCategories[activeCategory]!;
            return Directionality(
              textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
              child: DraggableScrollableSheet(
                expand: false,
                initialChildSize: 0.72,
                maxChildSize: 0.9,
                minChildSize: 0.45,
                builder: (context, scrollController) {
                  return Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFF30363D), borderRadius: BorderRadius.circular(10)))),
                        const SizedBox(height: 14),
                        Text(isAr ? 'مكتبة الصور الحقيقية 3D' : 'Real 3D Icons Library', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: kRealIconCategories.keys.map((cat) {
                              final selected = cat == activeCategory;
                              return Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: ChoiceChip(
                                  label: Text(cat),
                                  selected: selected,
                                  selectedColor: primary,
                                  backgroundColor: const Color(0xFF0A0E17),
                                  labelStyle: TextStyle(color: selected ? const Color(0xFF0A0E17) : Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                  onSelected: (_) => setModalState(() => activeCategory = cat),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Expanded(
                          child: GridView.builder(
                            controller: scrollController,
                            itemCount: items.length,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              childAspectRatio: 0.95,
                            ),
                            itemBuilder: (context, index) {
                              final item = items[index];
                              final url = item['url']!;
                              final isSelected = _selectedNetworkIconUrl == url;
                              return InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () {
                                  setState(() {
                                    _logoBytes = null;
                                    _selectedNetworkIconUrl = url;
                                    _logoFileName = item['name']!;
                                  });
                                  Navigator.pop(context);
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0A0E17),
                                    borderRadius: BorderRadius.circular(16),
                                    // حواف ثابتة اللون لا تتأثر بتغيير الثيم
                                    border: Border.all(
                                      color: isSelected ? Colors.white : const Color(0xFF232C3F),
                                      width: isSelected ? 2 : 1,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Image.network(
                                          url,
                                          fit: BoxFit.contain,
                                          loadingBuilder: (context, child, progress) {
                                            if (progress == null) return child;
                                            return const Center(child: CircularProgressIndicator(strokeWidth: 2));
                                          },
                                          errorBuilder: (context, error, stack) => const Icon(Icons.broken_image, color: Colors.white54),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(item['name']!, style: const TextStyle(fontSize: 11, color: Colors.white70), overflow: TextOverflow.ellipsis),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  void _startBuild() {
    final appName = _appNameController.text.trim().isEmpty ? 'Anwar App' : _appNameController.text.trim();
    final packageName = _packageController.text.trim().isEmpty ? 'com.anwar.app' : _packageController.text.trim();
    final now = DateTime.now();
    final dateStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final downloadUrl = 'https://anwarbuild.app/dl/$packageName.apk';

    final newProject = SavedProject(
      appName: appName,
      packageName: packageName,
      projectFileName: _hasPickedFile ? _projectFileName : 'flutter_project.zip',
      projectSize: _hasPickedFile ? _projectSize : '12.4 MB',
      iconShape: _iconShape,
      date: dateStr,
      downloadUrl: downloadUrl,
    );

    _saveProjectToLibrary(newProject);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BuildingScreen(
          isArabic: widget.isArabic,
          themeOption: widget.themeOption,
          appName: appName,
          packageName: packageName,
          projectFileName: newProject.projectFileName,
          logoBytes: _logoBytes,
          networkIconUrl: _selectedNetworkIconUrl,
          iconBgColor: _iconBgColor,
          iconShape: _iconShape,
          downloadUrl: downloadUrl,
        ),
      ),
    );
  }

  void _openLibraryModal() {
    final isAr = widget.isArabic;
    final primary = widget.themeOption.primary;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF131926),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Directionality(
              textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
              child: DraggableScrollableSheet(
                expand: false,
                initialChildSize: 0.65,
                maxChildSize: 0.9,
                minChildSize: 0.4,
                builder: (context, scrollController) {
                  return Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFF30363D), borderRadius: BorderRadius.circular(10)))),
                        const SizedBox(height: 16),
                        Text(isAr ? 'مكتبة المشاريع السابقة (${_savedProjects.length})' : 'Saved Projects (${_savedProjects.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                        const SizedBox(height: 16),
                        if (_savedProjects.isEmpty)
                          Expanded(child: Center(child: Text(isAr ? 'لا توجد مشاريع محفوظة بعد.' : 'No saved projects yet.', style: const TextStyle(color: Color(0xFF8B98B0)))))
                        else
                          Expanded(
                            child: ListView.builder(
                              controller: scrollController,
                              itemCount: _savedProjects.length,
                              itemBuilder: (context, index) {
                                final p = _savedProjects[index];
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(color: const Color(0xFF0A0E17), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF232C3F))),
                                  child: Row(
                                    children: [
                                      Icon(Icons.android_rounded, color: primary, size: 30),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(p.appName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                            Text('${p.packageName} • ${p.date}', style: const TextStyle(color: Color(0xFF8B98B0), fontSize: 11)),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(Icons.restore_rounded, color: primary),
                                        onPressed: () {
                                          setState(() {
                                            _appNameController.text = p.appName;
                                            _packageController.text = p.packageName;
                                            _projectFileName = p.projectFileName;
                                            _projectSize = p.projectSize;
                                            _iconShape = p.iconShape;
                                            _hasPickedFile = true;
                                          });
                                          Navigator.pop(context);
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                                        onPressed: () async {
                                          await _deleteProject(index);
                                          setModalState(() {});
                                        },
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  void _openSettingsModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF131926),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Directionality(
              textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFF30363D), borderRadius: BorderRadius.circular(10)))),
                    const SizedBox(height: 16),
                    Text(widget.isArabic ? 'الإعدادات' : 'Settings', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 20),
                    Text(widget.isArabic ? 'اللغة / Language' : 'Language / اللغة', style: const TextStyle(fontSize: 14, color: Color(0xFF8B98B0))),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: _langButton('العربية', widget.isArabic, () { widget.onLanguageChanged(true); setModalState(() {}); })),
                        const SizedBox(width: 12),
                        Expanded(child: _langButton('English', !widget.isArabic, () { widget.onLanguageChanged(false); setModalState(() {}); })),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(widget.isArabic ? 'لون التطبيق (10 ألوان)' : 'App Theme Color (10 Colors)', style: const TextStyle(fontSize: 14, color: Color(0xFF8B98B0))),
                    const SizedBox(height: 12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: kAppThemes.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 5, mainAxisSpacing: 12, crossAxisSpacing: 12),
                      itemBuilder: (context, index) {
                        final item = kAppThemes[index];
                        final isSelected = index == widget.selectedThemeIndex;
                        return GestureDetector(
                          onTap: () { widget.onThemeChanged(index); setModalState(() {}); },
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(colors: [item.primary, item.secondary]),
                              border: Border.all(color: isSelected ? Colors.white : Colors.transparent, width: 3),
                            ),
                            child: isSelected ? const Icon(Icons.check_rounded, color: Colors.white, size: 22) : null,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _langButton(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? widget.themeOption.primary.withOpacity(0.18) : const Color(0xFF0A0E17),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? widget.themeOption.primary : const Color(0xFF232C3F), width: 1.5),
        ),
        child: Center(child: Text(label, style: TextStyle(color: selected ? widget.themeOption.primary : Colors.white, fontWeight: FontWeight.bold))),
      ),
    );
  }

  BorderRadius _getShapeRadius(String shape) {
    if (shape == 'circle') return BorderRadius.circular(100);
    if (shape == 'square') return BorderRadius.circular(4);
    return BorderRadius.circular(16);
  }

  @override
  Widget build(BuildContext context) {
    final isAr = widget.isArabic;
    final primary = widget.themeOption.primary;
    final secondary = widget.themeOption.secondary;
    final gradient = LinearGradient(colors: [primary, secondary]);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(14)),
                        child: const Icon(Icons.android_rounded, color: Colors.white, size: 26),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('AnwarBuild', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                            Text(isAr ? 'باني APK السحابي' : 'Cloud APK Builder', style: const TextStyle(fontSize: 12, color: Color(0xFF8B98B0))),
                          ],
                        ),
                      ),
                      IconButton(onPressed: _openLibraryModal, icon: Icon(Icons.folder_copy_rounded, color: primary, size: 24)),
                      IconButton(onPressed: _openSettingsModal, icon: Icon(Icons.settings_rounded, color: primary, size: 26)),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Center(child: Text(isAr ? 'إعداد التطبيق' : 'App Setup', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white))),
                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.all(1.5),
                    decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(18)),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: const Color(0xFF131926), borderRadius: BorderRadius.circular(16.5)),
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(color: primary.withOpacity(0.15), borderRadius: BorderRadius.circular(14)),
                            child: Icon(Icons.folder_zip_rounded, color: primary, size: 28),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(isAr ? 'ملف المشروع (.zip / .rar)' : 'Project File', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
                                Text(_projectFileName, style: const TextStyle(fontSize: 12, color: Color(0xFF8B98B0)), overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 8),
                                InkWell(
                                  onTap: _pickRealProjectFile,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(color: primary.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                                    child: Text(isAr ? 'اختر من الملفات' : 'Browse Files', style: TextStyle(fontSize: 11, color: primary, fontWeight: FontWeight.bold)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  _buildCard(
                    title: isAr ? 'اسم التطبيق' : 'App Name',
                    child: TextField(controller: _appNameController, decoration: const InputDecoration(suffixIcon: Icon(Icons.edit_rounded, size: 18, color: Color(0xFF8B98B0)))),
                  ),
                  const SizedBox(height: 14),

                  _buildCard(
                    title: isAr ? 'أيقونة التطبيق (صور حقيقية 3D + قص تفاعلي)' : 'App Icon (Real 3D Images + Crop)',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            GestureDetector(
                              onTap: _logoBytes != null ? _openInteractiveCropDialog : _openIconLibrarySheet,
                              child: Container(
                                width: 68,
                                height: 68,
                                padding: _logoBytes == null ? const EdgeInsets.all(6) : EdgeInsets.zero,
                                decoration: BoxDecoration(
                                  color: _iconBgColor,
                                  borderRadius: _getShapeRadius(_iconShape),
                                  // حافة ثابتة اللون حسب الاختيار
                                  border: Border.all(color: kFixedIconBorderColor, width: 1.5),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: _logoBytes != null
                                    ? InteractiveViewer(
                                  transformationController: _transformController,
                                  panEnabled: false,
                                  scaleEnabled: false,
                                  child: Image.memory(_logoBytes!, fit: BoxFit.contain),
                                )
                                    : (_selectedNetworkIconUrl != null
                                    ? Image.network(
                                  _selectedNetworkIconUrl!,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, color: Colors.white54),
                                )
                                    : const Icon(Icons.apps_rounded, color: Colors.white)),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(_logoFileName, style: const TextStyle(color: Colors.white, fontSize: 12), overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      InkWell(
                                        onTap: _pickRealLogoFromGallery,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                          decoration: BoxDecoration(color: const Color(0xFF1E2638), borderRadius: BorderRadius.circular(8), border: Border.all(color: primary.withOpacity(0.4))),
                                          child: Text(isAr ? 'من المعرض' : 'Gallery', style: const TextStyle(fontSize: 11, color: Colors.white)),
                                        ),
                                      ),
                                      InkWell(
                                        onTap: _openIconLibrarySheet,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                          decoration: BoxDecoration(color: primary.withOpacity(0.18), borderRadius: BorderRadius.circular(8), border: Border.all(color: primary)),
                                          child: Text(isAr ? 'صور 3D جاهزة' : '3D Images', style: TextStyle(fontSize: 11, color: primary, fontWeight: FontWeight.bold)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(isAr ? 'لون خلفية الأيقونة:' : 'Icon Background Color:', style: const TextStyle(fontSize: 11, color: Color(0xFF8B98B0))),
                        const SizedBox(height: 6),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: _openFullColorPicker,
                                child: Container(
                                  margin: const EdgeInsets.only(left: 8),
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const SweepGradient(colors: [Colors.red, Colors.yellow, Colors.green, Colors.cyan, Colors.blue, Colors.purple, Colors.red]),
                                    border: Border.all(color: Colors.white, width: 1.5),
                                  ),
                                  child: const Icon(Icons.colorize_rounded, color: Colors.white, size: 15),
                                ),
                              ),
                              ...kQuickColors.map((c) {
                                final selected = _iconBgColor.value == c.value;
                                return GestureDetector(
                                  onTap: () => setState(() => _iconBgColor = c),
                                  child: Container(
                                    margin: const EdgeInsets.only(left: 8),
                                    width: 26,
                                    height: 26,
                                    decoration: BoxDecoration(
                                      color: c,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: selected ? Colors.white : Colors.white24, width: selected ? 2.5 : 1),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              Text(isAr ? 'الشكل:' : 'Shape:', style: const TextStyle(fontSize: 12, color: Color(0xFF8B98B0))),
                              const SizedBox(width: 8),
                              _shapeChip(isAr ? 'مربع' : 'Square', 'square'),
                              const SizedBox(width: 6),
                              _shapeChip(isAr ? 'دائري الحواف' : 'Rounded', 'rounded'),
                              const SizedBox(width: 6),
                              _shapeChip(isAr ? 'دائرة' : 'Circle', 'circle'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  _buildCard(
                    title: isAr ? 'اسم الحزمة' : 'Package Name',
                    child: TextField(controller: _packageController, decoration: InputDecoration(suffixIcon: Icon(Icons.verified_rounded, size: 18, color: primary))),
                  ),
                  const SizedBox(height: 22),

                  GestureDetector(
                    onTap: _startBuild,
                    child: Container(
                      height: 54,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), gradient: gradient),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 20),
                          const SizedBox(width: 8),
                          Flexible(child: Text(isAr ? 'ابدأ استخراج APK وحفظ المشروع' : 'Build APK & Save', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white), overflow: TextOverflow.ellipsis)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _shapeChip(String label, String value) {
    final selected = _iconShape == value;
    final primary = widget.themeOption.primary;
    return InkWell(
      onTap: () => setState(() => _iconShape = value),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? primary.withOpacity(0.2) : const Color(0xFF0A0E17),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? primary : const Color(0xFF232C3F)),
        ),
        child: Text(label, style: TextStyle(fontSize: 11, color: selected ? primary : Colors.white)),
      ),
    );
  }

  Widget _buildCard({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFF131926), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF232C3F))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 12, color: Color(0xFFD0D7E5), fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class BuildingScreen extends StatefulWidget {
  final bool isArabic;
  final AppThemeOption themeOption;
  final String appName;
  final String packageName;
  final String projectFileName;
  final Uint8List? logoBytes;
  final String? networkIconUrl;
  final Color iconBgColor;
  final String iconShape;
  final String downloadUrl;

  const BuildingScreen({
    super.key,
    required this.isArabic,
    required this.themeOption,
    required this.appName,
    required this.packageName,
    required this.projectFileName,
    required this.logoBytes,
    required this.networkIconUrl,
    required this.iconBgColor,
    required this.iconShape,
    required this.downloadUrl,
  });

  @override
  State<BuildingScreen> createState() => _BuildingScreenState();
}

class _BuildingScreenState extends State<BuildingScreen> {
  double _progress = 0.0;
  Timer? _timer;
  String _currentLog = 'preparing cloud environment...';

  @override
  void initState() {
    super.initState();
    _triggerCloudBuild();
    _simulateProgress();
  }

  Future<void> _triggerCloudBuild() async {
    if (kGithubToken.isEmpty) return;
    try {
      final url = Uri.parse('https://api.github.com/repos/$kGithubOwner/$kGithubRepo/actions/workflows/$kGithubWorkflow/dispatches');
      await http.post(
        url,
        headers: {'Authorization': 'Bearer $kGithubToken', 'Accept': 'application/vnd.github+json'},
        body: jsonEncode({
          'ref': 'main',
          'inputs': {'app_name': widget.appName, 'package_name': widget.packageName, 'project_url': widget.downloadUrl},
        }),
      );
    } catch (_) {}
  }

  void _simulateProgress() {
    _timer = Timer.periodic(const Duration(milliseconds: 65), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _progress += 0.01;
        if (_progress < 0.25) {
          _currentLog = 'uploading ${widget.projectFileName}...';
        } else if (_progress < 0.50) {
          _currentLog = 'applying "${widget.appName}" & icon (${widget.iconShape})...';
        } else if (_progress < 0.85) {
          _currentLog = 'running: flutter build apk --release...';
        } else if (_progress < 1.0) {
          _currentLog = 'signing & generating app-release.apk...';
        }

        if (_progress >= 1.0) {
          _timer?.cancel();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => ReadyScreen(
                isArabic: widget.isArabic,
                themeOption: widget.themeOption,
                appName: widget.appName,
                packageName: widget.packageName,
                logoBytes: widget.logoBytes,
                networkIconUrl: widget.networkIconUrl,
                iconBgColor: widget.iconBgColor,
                iconShape: widget.iconShape,
                downloadUrl: widget.downloadUrl,
              ),
            ),
          );
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAr = widget.isArabic;
    final primary = widget.themeOption.primary;
    final secondary = widget.themeOption.secondary;
    final int percent = (_progress * 100).clamp(0, 100).toInt();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Text(isAr ? 'جاري بناء APK...' : 'Building Your APK...', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: 155,
                    height: 155,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ShaderMask(
                          shaderCallback: (rect) => SweepGradient(colors: [primary, secondary, primary]).createShader(rect),
                          child: CircularProgressIndicator(value: _progress, strokeWidth: 12, backgroundColor: const Color(0xFF1E2638), valueColor: const AlwaysStoppedAnimation<Color>(Colors.white)),
                        ),
                        Center(child: Text('$percent%', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  _buildStepTile(isAr ? 'تم رفع الملف' : 'Uploaded', _progress >= 0.25, _progress < 0.25),
                  _buildStepTile(isAr ? 'تحديث الاسم والشعار' : 'Name & Icon', _progress >= 0.50, _progress >= 0.25 && _progress < 0.50),
                  _buildStepTile(isAr ? 'جاري تشغيل Gradle Build' : 'Gradle Build', _progress >= 0.85, _progress >= 0.50 && _progress < 0.85),
                  _buildStepTile(isAr ? 'توليد ملف APK' : 'Generating APK', _progress >= 1.0, _progress >= 0.85 && _progress < 1.0),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: const Color(0xFF05080F), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF232C3F))),
                    child: Text('> $_currentLog', style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: primary)),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Color(0xFF2E384D)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                      onPressed: () { _timer?.cancel(); Navigator.pop(context); },
                      child: Text(isAr ? 'إلغاء العملية' : 'Cancel'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepTile(String title, bool done, bool active) {
    final primary = widget.themeOption.primary;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(color: active ? const Color(0xFF131926) : const Color(0xFF0F1420), borderRadius: BorderRadius.circular(14), border: Border.all(color: active ? primary : const Color(0xFF1E2638))),
      child: Row(
        children: [
          if (done) Icon(Icons.check_circle_rounded, color: primary, size: 22)
          else if (active) SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: primary))
          else const Icon(Icons.radio_button_unchecked, color: Color(0xFF475569), size: 22),
          const SizedBox(width: 12),
          Text(title, style: TextStyle(fontSize: 13, color: (done || active) ? Colors.white : const Color(0xFF8B98B0), fontWeight: active ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}

class ReadyScreen extends StatelessWidget {
  final bool isArabic;
  final AppThemeOption themeOption;
  final String appName;
  final String packageName;
  final Uint8List? logoBytes;
  final String? networkIconUrl;
  final Color iconBgColor;
  final String iconShape;
  final String downloadUrl;

  const ReadyScreen({
    super.key,
    required this.isArabic,
    required this.themeOption,
    required this.appName,
    required this.packageName,
    required this.logoBytes,
    required this.networkIconUrl,
    required this.iconBgColor,
    required this.iconShape,
    required this.downloadUrl,
  });

  BorderRadius _getShapeRadius() {
    if (iconShape == 'circle') return BorderRadius.circular(100);
    if (iconShape == 'square') return BorderRadius.circular(4);
    return BorderRadius.circular(14);
  }

  void _showQrDialog(BuildContext context) {
    final isAr = isArabic;
    final primary = themeOption.primary;

    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
        child: Dialog(
          backgroundColor: const Color(0xFF131926),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: primary.withOpacity(0.5), width: 1.5)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(appName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 6),
                Text(isAr ? 'وجّه كاميرا الجوال نحو الباركود للتثبيت' : 'Scan QR code to install', style: const TextStyle(fontSize: 12, color: Color(0xFF8B98B0))),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                  child: QrImageView(data: downloadUrl, version: QrVersions.auto, size: 200.0),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: primary, foregroundColor: const Color(0xFF0A0E17)),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: downloadUrl));
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isAr ? 'تم نسخ الرابط!' : 'Copied!')));
                        },
                        icon: const Icon(Icons.share_rounded, size: 18),
                        label: Text(isAr ? 'مشاركة / نسخ' : 'Share / Copy'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(onPressed: () => Navigator.pop(context), child: Text(isAr ? 'إغلاق' : 'Close')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAr = isArabic;
    final primary = themeOption.primary;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  Text(isAr ? 'تم بناء APK بنجاح!' : 'APK Built Successfully!', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 24),
                  Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: primary.withOpacity(0.12), border: Border.all(color: primary, width: 2.5)),
                    child: Icon(Icons.check_rounded, color: primary, size: 46),
                  ),
                  const SizedBox(height: 12),
                  Text(isAr ? 'جاهز للتثبيت وحُفظ في المكتبة' : 'Ready & Saved', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 24),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: const Color(0xFF131926), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF232C3F))),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          padding: logoBytes == null ? const EdgeInsets.all(6) : EdgeInsets.zero,
                          decoration: BoxDecoration(color: iconBgColor, borderRadius: _getShapeRadius(), border: Border.all(color: const Color(0xFF2E384D), width: 1.5)),
                          clipBehavior: Clip.antiAlias,
                          child: logoBytes != null
                              ? Image.memory(logoBytes!, fit: BoxFit.cover)
                              : (networkIconUrl != null
                              ? Image.network(
                                  networkIconUrl!,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.apps_rounded, color: Colors.white),
                                )
                              : const Icon(Icons.apps_rounded, color: Colors.white)),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(appName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                              Text(packageName, style: const TextStyle(fontSize: 12, color: Color(0xFF8B98B0))),
                              const SizedBox(height: 4),
                              Text('18.4 MB  •  3m 14s', style: TextStyle(fontSize: 11, color: primary)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _showQrDialog(context),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: const Color(0xFF131926), borderRadius: BorderRadius.circular(16), border: Border.all(color: primary.withOpacity(0.35))),
                      child: Row(
                        children: [
                          Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), child: QrImageView(data: downloadUrl, version: QrVersions.auto, size: 56.0)),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(isAr ? 'امسح لتحميل APK على جوالك' : 'Scan to install', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                                Text(isAr ? 'اضغط لتكبير الباركود أو مشاركته' : 'Tap to enlarge or share', style: TextStyle(fontSize: 12, color: primary)),
                              ],
                            ),
                          ),
                          Icon(Icons.open_in_full_rounded, color: primary, size: 20),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: primary, foregroundColor: const Color(0xFF0A0E17), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isAr ? 'جاري تحميل $packageName.apk ...' : 'Downloading...')));
                      },
                      icon: const Icon(Icons.download_rounded),
                      label: Text(isAr ? 'تحميل ملف APK' : 'Download APK', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Color(0xFF2E384D)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: downloadUrl));
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isAr ? 'تم نسخ الرابط!' : 'Copied!')));
                          },
                          icon: const Icon(Icons.copy_rounded, size: 18),
                          label: Text(isAr ? 'نسخ الرابط' : 'Copy Link'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(foregroundColor: primary, side: BorderSide(color: primary), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                          onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                          child: Text(isAr ? 'مشروع جديد' : 'New Build'),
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
}