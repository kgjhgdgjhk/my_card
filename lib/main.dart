import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:excel/excel.dart' as ex;
import 'ai_input_assistant.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AppState())],
      child: const MyCardApp(),
    ),
  );
}

class AppState extends ChangeNotifier {
  // حالة التطبيق
  File? _templateImage;
  List<Map<String, dynamic>> _fields = [];
  List<Map<String, dynamic>> _cardsData = [];
  bool _darkMode = false;
  double _storageUsed = 0.0;
  int _templatesCount = 0;
  int _cardsCount = 0;

  // Getters
  File? get templateImage => _templateImage;
  List<Map<String, dynamic>> get fields => _fields;
  List<Map<String, dynamic>> get cardsData => _cardsData;
  bool get darkMode => _darkMode;
  double get storageUsed => _storageUsed;
  int get templatesCount => _templatesCount;
  int get cardsCount => _cardsCount;

  // Setters
  void setTemplateImage(File? image) {
    _templateImage = image;
    if (image != null) {
      _templatesCount = 1;
    }
    notifyListeners();
  }

  void addField(Map<String, dynamic> field) {
    _fields.add(field);
    notifyListeners();
  }

  void updateField(int index, Map<String, dynamic> field) {
    if (index >= 0 && index < _fields.length) {
      _fields[index] = field;
      notifyListeners();
    }
  }

  void removeField(int index) {
    if (index >= 0 && index < _fields.length) {
      _fields.removeAt(index);
      notifyListeners();
    }
  }

  void addCard(dynamic card) {
    print('========= بدء إضافة بطاقة =========');
    print('نوع البيانات المدخلة: ${card.runtimeType}');

    Map<String, dynamic> safeCard;

    if (card is Map<String, dynamic>) {
      print('البيانات هي Map<String, dynamic> بالفعل');
      safeCard = Map<String, dynamic>.from(card); // إنشاء نسخة جديدة
    } else if (card is Map) {
  print('تحويل Map إلى Map<String, dynamic>');
  safeCard = _convertToSafeMap(card as Map<dynamic, dynamic>);
} else {
      print('البيانات ليست خريطة، تخزينها تحت مفتاح "value"');
      safeCard = {'value': card};
    }

    // طباعة البيانات المحولة
    print('البيانات المحولة:');
    safeCard.forEach((key, value) {
      print('  $key: $value (نوع: ${value.runtimeType})');
    });

    _cardsData.add(safeCard);
    _cardsCount = _cardsData.length;
    _storageUsed = _cardsData.length * 0.1;

    print('تمت الإضافة بنجاح - إجمالي البطاقات: $_cardsCount');
    print('========= انتهاء إضافة بطاقة =========');

    notifyListeners();
  }

  void removeCard(int index) {
    if (index >= 0 && index < _cardsData.length) {
      _cardsData.removeAt(index);
      _cardsCount = _cardsData.length;
      _storageUsed = _cardsData.length * 0.1;
      notifyListeners();
    }
  }

  void toggleDarkMode() {
    _darkMode = !_darkMode;
    notifyListeners();
  }

  void clearAll() {
    _templateImage = null;
    _fields.clear();
    _cardsData.clear();
    _templatesCount = 0;
    _cardsCount = 0;
    _storageUsed = 0.0;
    notifyListeners();
  }

  // دالة أبسط وأكثر أماناً
Map<String, dynamic> _convertToSafeMap(Map<dynamic, dynamic> map) {
  final Map<String, dynamic> result = {};
  
  for (final entry in map.entries) {
    final key = entry.key.toString();
    final value = entry.value;
    
    if (value is Map) {
      // تحويل خريطة داخلية
      try {
        final Map<dynamic, dynamic> innerMap = value as Map<dynamic, dynamic>;
        result[key] = _convertToSafeMap(innerMap);
      } catch (e) {
        print('خطأ في تحويل الخريطة الداخلية للمفتاح $key: $e');
        result[key] = value.toString();
      }
    } else if (value is List) {
      // معالجة القائمة
      final List<dynamic> convertedList = [];
      for (final item in value) {
        if (item is Map) {
          try {
            final Map<dynamic, dynamic> itemMap = item as Map<dynamic, dynamic>;
            convertedList.add(_convertToSafeMap(itemMap));
          } catch (e) {
            convertedList.add(item.toString());
          }
        } else {
          convertedList.add(item);
        }
      }
      result[key] = convertedList;
    } else {
      // القيم الأساسية
      result[key] = value;
    }
  }
  
  return result;
}
}

class MyCardApp extends StatelessWidget {
  const MyCardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar', 'SA'),
          title: 'بطاقتي',
          theme: appState.darkMode ? _darkTheme() : _lightTheme(),
          home: const HomePage(),
        );
      },
    );
  }

  ThemeData _lightTheme() {
    return ThemeData(
      useMaterial3: true,
      fontFamily: GoogleFonts.cairo().fontFamily,
      textTheme: GoogleFonts.cairoTextTheme(),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF2E7D32),
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: Colors.grey[50],
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 2,
      ),
    );
  }

  ThemeData _darkTheme() {
    return ThemeData(
      useMaterial3: true,
      fontFamily: GoogleFonts.cairo().fontFamily,
      textTheme: GoogleFonts.cairoTextTheme(),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF4CAF50),
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: Colors.grey[900],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.grey[800],
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 2,
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentPage = 0;
  final PageController _pageController = PageController();

  final List<String> _pageTitles = [
    'الرئيسية',
    'رفع النموذج',
    'إعدادات النموذج',
    'إدخال البيانات',
    'معاينة البطاقات',
    'تصدير البطاقات',
    'المساعدة',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_pageTitles[_currentPage]),
        // أيقونة الوضع الليلي على اليسار
        leading: IconButton(
          icon: const Icon(Icons.dark_mode),
          onPressed: () {
            Provider.of<AppState>(context, listen: false).toggleDarkMode();
          },
        ),
        // أيقونة القائمة الجانبية على اليمين
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(
                context,
              ).openEndDrawer(), // openEndDrawer() للجانب الأيمن
            ),
          ),
        ],
      ),
      endDrawer: _buildDrawer(context), // استخدم endDrawer للجانب الأيمن
      body: Directionality(
        textDirection: TextDirection.rtl, // اتجاه النص من اليمين لليسار
        child: PageView(
          controller: _pageController,
          onPageChanged: (index) {
            setState(() {
              _currentPage = index;
            });
          },
          children: const [
            DashboardPage(),
            UploadPage(),
            SettingsPage(),
            DataPage(),
            PreviewPage(),
            ExportPage(),
            HelpPage(),
          ],
        ),
      ),
      // تم إزالة bottomNavigationBar تماماً
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl, // يجعل الـ Drawer يبدأ من اليمين
      child: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, size: 40, color: Colors.green),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'بطاقتي 📇',
                    style: GoogleFonts.cairo(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Consumer<AppState>(
                    builder: (context, appState, child) {
                      return Text(
                        '${appState.cardsCount} بطاقة',
                        style: const TextStyle(color: Colors.white70),
                      );
                    },
                  ),
                ],
              ),
            ),
            // باقي عناصر الـ Drawer...
            ..._buildDrawerItems(context),
            const Divider(),
            Consumer<AppState>(
              builder: (context, appState, child) {
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'مساحة التخزين',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: appState.storageUsed / 100,
                        backgroundColor: Colors.grey[300],
                        color: Colors.green,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${appState.storageUsed.toStringAsFixed(1)}% مستخدم',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: OutlinedButton.icon(
                onPressed: () {
                  _showConfirmationDialog(context);
                },
                icon: const Icon(Icons.delete),
                label: const Text('مسح الكل'),
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildDrawerItems(BuildContext context) {
    final List<Map<String, dynamic>> drawerItems = [
      {'icon': Icons.home, 'title': 'الرئيسية', 'page': 0},
      {'icon': Icons.cloud_upload, 'title': 'رفع النموذج', 'page': 1},
      {'icon': Icons.settings, 'title': 'إعدادات النموذج', 'page': 2},
      {'icon': Icons.storage, 'title': 'إدخال البيانات', 'page': 3},
      {'icon': Icons.preview, 'title': 'معاينة البطاقات', 'page': 4},
      {'icon': Icons.file_download, 'title': 'تصدير', 'page': 5},
      {'icon': Icons.help, 'title': 'المساعدة', 'page': 6},
    ];

    return drawerItems.map((item) {
      return ListTile(
        leading: Icon(item['icon']),
        title: Text(item['title']),
        selected: _currentPage == item['page'],
        selectedTileColor: Theme.of(
          context,
        ).colorScheme.primary.withOpacity(0.1),
        onTap: () {
          setState(() {
            _currentPage = item['page'];
            _pageController.animateToPage(
              item['page'],
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          });
          Navigator.pop(context);
        },
      );
    }).toList();
  }

  void _showConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl, // جعل dialog يبدأ من اليمين
        child: AlertDialog(
          title: const Text('تأكيد المسح'),
          content: const Text(
            'هل أنت متأكد من رغبتك في مسح جميع البيانات؟ لا يمكن التراجع عن هذا الإجراء.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                Provider.of<AppState>(context, listen: false).clearAll();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم مسح جميع البيانات بنجاح'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('مسح الكل'),
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeCard(),
            const SizedBox(height: 20),
            _buildQuickStats(appState),
            const SizedBox(height: 40),
            _buildMainActions(context), // الأزرار الرئيسية
            const SizedBox(height: 40),
            _buildFeaturesCard(),
          ],
        ),
      ),
    );
  }

  // -------------------------------
  Widget _buildWelcomeCard() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'مرحبًا بك في بطاقتي! 👋',
              style: GoogleFonts.cairo(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'تطبيق لإنشاء البطاقات باحترافية على هاتفك',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------
  Widget _buildQuickStats(AppState appState) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem(
              icon: Icons.file_copy,
              label: 'نماذج محفوظة',
              value: appState.templatesCount.toString(),
            ),
            _buildStatItem(
              icon: Icons.credit_card,
              label: 'بطاقات منشأة',
              value: appState.cardsCount.toString(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, size: 30, color: Colors.green),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(
          value,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  // -------------------------------
  Widget _buildMainActions(BuildContext context) {
    final List<Map<String, dynamic>> actions = [
      {'icon': Icons.cloud_upload, 'label': 'رفع نموذج', 'pageIndex': 1},
      {'icon': Icons.settings, 'label': 'إعدادات', 'pageIndex': 2},
      {'icon': Icons.edit, 'label': 'إدخال', 'pageIndex': 3},
      {'icon': Icons.preview, 'label': 'معاينة', 'pageIndex': 4},
      {'icon': Icons.download, 'label': 'تصدير', 'pageIndex': 5},
      {'icon': Icons.help, 'label': 'مساعدة', 'pageIndex': 6},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'التنقل السريع',
          style: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),

        // الصف الأول: 4 أزرار
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: actions
              .take(4)
              .map<Widget>((a) => _buildActionCard(context, a))
              .toList(),
        ),

        const SizedBox(height: 16),

        // الصف الثاني: 2 أزرار على يمين زر "رفع نموذج"
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: actions
              .skip(4)
              .map<Widget>(
                (a) => Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: _buildActionCard(context, a),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  // -------------------------------
  Widget _buildActionCard(BuildContext context, Map<String, dynamic> action) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        final homeState = context.findAncestorStateOfType<_HomePageState>();
        homeState?._pageController.animateToPage(
          action['pageIndex'],
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      },
      child: Container(
        width: 350, // حجم ثابت مشابه HTML
        height: 100,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            width: 2,
          ),
          color: Theme.of(context).colorScheme.surface,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              action['icon'],
              size: 28,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 6),
            Text(
              action['label'],
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------
  Widget _buildFeaturesCard() {
    final List<String> features = [
      'يعمل بدون إنترنت',
      'ذكاء اصطناعي محلي',
      'تصدير PDF عالي الجودة',
      'دعم ملفات Excel',
      'واجهة باللمس',
      'مجاني تمامًا',
    ];

    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.star, color: Colors.amber),
                const SizedBox(width: 8),
                Text(
                  'مميزات التطبيق',
                  style: GoogleFonts.cairo(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...features.map(
              (feature) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 16),
                    const SizedBox(width: 8),
                    Text(feature),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class UploadPage extends StatefulWidget {
  const UploadPage({super.key});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  File? _selectedImage;
  bool _autoDetectEnabled = true;
  bool _colorSuggestEnabled = true;

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Directionality(
      textDirection: TextDirection.rtl, // جعل محتوى الصفحة يبدأ من اليمين
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPageHeader(
              icon: Icons.cloud_upload,
              title: 'رفع نموذج البطاقة',
              subtitle: 'ارفع صورة البطاقة الفارغة (خلفية)',
            ),
            const SizedBox(height: 20),
            _buildUploadArea(),
            if (_selectedImage != null) ...[
              const SizedBox(height: 20),
              _buildPreviewSection(),
            ],
            const SizedBox(height: 20),
            _buildAISection(),
          ],
        ),
      ),
    );
  }

  Widget _buildPageHeader({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              title,
              style: GoogleFonts.cairo(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: TextStyle(color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildUploadArea() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[300]!, width: 2),
      ),
      child: InkWell(
        onTap: _pickImage,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            children: [
              Icon(Icons.image, size: 60, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                'اسحب وأفلت الصورة هنا',
                style: TextStyle(fontSize: 18, color: Colors.grey[600]),
              ),
              const SizedBox(height: 8),
              Text(
                'أو انقر لاختيار ملف',
                style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.folder_open),
                label: const Text('اختر ملف'),
              ),
              const SizedBox(height: 8),
              Text(
                'يدعم: JPG, PNG, SVG (يفضل 300DPI)',
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewSection() {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'معاينة النموذج',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  _selectedImage!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error, color: Colors.red),
                          const SizedBox(height: 8),
                          const Text('خطأ في تحميل الصورة'),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _saveTemplate,
                    icon: const Icon(Icons.save),
                    label: const Text('حفظ النموذج'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        _selectedImage = null;
                      });
                    },
                    icon: const Icon(Icons.sync),
                    label: const Text('تغيير النموذج'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAISection() {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.psychology, color: Colors.purple),
                const SizedBox(width: 8),
                Text(
                  'الذكاء الاصطناعي المحلي',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildAIFeature(
              icon: Icons.auto_awesome,
              title: 'كشف تلقائي للحقول',
              description: 'يحلل النموذج ويقترح أماكن الحقول',
              value: _autoDetectEnabled,
              onChanged: (value) {
                setState(() {
                  _autoDetectEnabled = value ?? true;
                });
              },
            ),
            const SizedBox(height: 12),
            _buildAIFeature(
              icon: Icons.color_lens,
              title: 'اقتراح ألوان وخطوط',
              description: 'يختار الألوان المناسبة تلقائيًا',
              value: _colorSuggestEnabled,
              onChanged: (value) {
                setState(() {
                  _colorSuggestEnabled = value ?? true;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAIFeature({
    required IconData icon,
    required String title,
    required String description,
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return Row(
      children: [
        Icon(icon, color: Colors.purple),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(
                description,
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ],
          ),
        ),
        Switch(value: value, onChanged: onChanged),
      ],
    );
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'svg'],
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _selectedImage = File(result.files.single.path!);
      });
    }
  }

  void _saveTemplate() {
    if (_selectedImage != null) {
      Provider.of<AppState>(
        context,
        listen: false,
      ).setTemplateImage(_selectedImage);

      // اقتراح حقول تلقائية إذا كان مفعلاً
      if (_autoDetectEnabled) {
        final suggestedFields = _suggestFields();
        for (final field in suggestedFields) {
          Provider.of<AppState>(context, listen: false).addField(field);
        }
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حفظ النموذج بنجاح'),
          backgroundColor: Colors.green,
        ),
      );

      // الانتقال إلى صفحة الإعدادات
    }
  }

  List<Map<String, dynamic>> _suggestFields() {
    return [
      {
        'name': 'الاسم',
        'type': 'text',
        'x': 50.0,
        'y': 100.0,
        'fontSize': 16.0,
      },
      {
        'name': 'الوظيفة',
        'type': 'text',
        'x': 50.0,
        'y': 140.0,
        'fontSize': 14.0,
      },
      {
        'name': 'القسم',
        'type': 'text',
        'x': 50.0,
        'y': 180.0,
        'fontSize': 12.0,
      },
      {'name': 'الصورة الشخصية', 'type': 'image', 'x': 200.0, 'y': 50.0},
      {'name': '', 'type': 'barcode', 'x': 50.0, 'y': 220.0},
    ];
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String _selectedTool = 'select';
  double _zoomLevel = 1.0;
  int? _selectedFieldIndex;

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      body: Column(
        children: [
          _buildCanvasHeader(context),
          Expanded(
            child: Row(
              children: [
                Expanded(flex: 3, child: _buildCanvasArea(context, appState)),
                const VerticalDivider(width: 1),
                Expanded(flex: 2, child: _buildFieldsPanel(context, appState)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCanvasHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Row(
        children: [
          const Text(
            'منطقة تحديد الحقول',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          Wrap(
            spacing: 8,
            children: [
              _buildToolButton(
                icon: Icons.mouse,
                label: 'تحديد',
                tool: 'select',
              ),
              _buildToolButton(
                icon: Icons.rectangle_outlined,
                label: 'مستطيل',
                tool: 'rectangle',
              ),
              _buildToolButton(
                icon: Icons.text_fields,
                label: 'نص',
                tool: 'text',
              ),
              _buildToolButton(icon: Icons.image, label: 'صورة', tool: 'image'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToolButton({
    required IconData icon,
    required String label,
    required String tool,
  }) {
    final isSelected = _selectedTool == tool;

    return OutlinedButton.icon(
      onPressed: () {
        setState(() {
          _selectedTool = tool;
        });
      },
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: isSelected ? Colors.white : null,
        backgroundColor: isSelected
            ? Theme.of(context).colorScheme.primary
            : null,
      ),
    );
  }

  Widget _buildCanvasArea(BuildContext context, AppState appState) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Stack(
        children: [
          if (appState.templateImage != null)
            InteractiveViewer(
              maxScale: 4.0,
              minScale: 0.5,
              child: Image.file(appState.templateImage!),
            )
          else
            const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.image, size: 60, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('لم يتم رفع نموذج بعد'),
                  SizedBox(height: 8),
                  Text('يرجى رفع نموذج من صفحة "رفع النموذج"'),
                ],
              ),
            ),

          // عرض الحقول
          ...appState.fields.asMap().entries.map((entry) {
            final index = entry.key;
            final field = entry.value;

            return Positioned(
              left: field['x'] ?? 0.0,
              top: field['y'] ?? 0.0,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedFieldIndex = index;
                  });
                  _showFieldEditor(context, field, index);
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: field['type'] == 'image'
                        ? Colors.blue.withOpacity(0.3)
                        : Colors.green.withOpacity(0.3),
                    border: Border.all(
                      color: _selectedFieldIndex == index
                          ? Colors.orange
                          : Colors.blue,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    field['name'],
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildFieldsPanel(BuildContext context, AppState appState) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'الحقول المحددة',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: appState.fields.length,
              itemBuilder: (context, index) {
                final field = appState.fields[index];
                return _buildFieldItem(context, field, index);
              },
            ),
          ),
          const Divider(),
          _buildAddFieldForm(context),
        ],
      ),
    );
  }

  Widget _buildFieldItem(
    BuildContext context,
    Map<String, dynamic> field,
    int index,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          field['type'] == 'image' ? Icons.image : Icons.text_fields,
          color: field['type'] == 'image' ? Colors.blue : Colors.green,
        ),
        title: Text(field['name']),
        subtitle: Text(
          '${field['type']} - (${field['x']?.toStringAsFixed(0)}, ${field['y']?.toStringAsFixed(0)})',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, size: 20),
              onPressed: () {
                _showFieldEditor(context, field, index);
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete, size: 20, color: Colors.red),
              onPressed: () {
                Provider.of<AppState>(
                  context,
                  listen: false,
                ).removeField(index);
                setState(() {
                  if (_selectedFieldIndex == index) {
                    _selectedFieldIndex = null;
                  }
                });
              },
            ),
          ],
        ),
        selected: _selectedFieldIndex == index,
        selectedTileColor: Theme.of(
          context,
        ).colorScheme.primary.withOpacity(0.1),
        onTap: () {
          setState(() {
            _selectedFieldIndex = index;
          });
        },
      ),
    );
  }

  Widget _buildAddFieldForm(BuildContext context) {
    final TextEditingController nameController = TextEditingController();
    String selectedType = 'text';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'إضافة حقل جديد',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'اسم الحقل',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: selectedType,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          items: const [
            DropdownMenuItem(value: 'text', child: Text('نص')),
            DropdownMenuItem(value: 'number', child: Text('رقم')),
            DropdownMenuItem(value: 'date', child: Text('تاريخ')),
            DropdownMenuItem(value: 'image', child: Text('صورة')),
            DropdownMenuItem(value: 'barcode', child: Text('باركود')),
          ],
          onChanged: (value) {
            selectedType = value ?? 'text';
          },
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: () {
            if (nameController.text.isNotEmpty) {
              final newField = {
                'name': nameController.text,
                'type': selectedType,
                'x': 50.0,
                'y':
                    50.0 +
                    Provider.of<AppState>(
                          context,
                          listen: false,
                        ).fields.length *
                        30,
              };
              Provider.of<AppState>(context, listen: false).addField(newField);
              nameController.clear();
            }
          },
          icon: const Icon(Icons.add),
          label: const Text('إضافة حقل'),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 48),
          ),
        ),
      ],
    );
  }

  void _showFieldEditor(
    BuildContext context,
    Map<String, dynamic> field,
    int index,
  ) {
    final TextEditingController nameController = TextEditingController(
      text: field['name'],
    );
    final TextEditingController xController = TextEditingController(
      text: field['x']?.toString() ?? '50',
    );
    final TextEditingController yController = TextEditingController(
      text: field['y']?.toString() ?? '50',
    );
    String selectedType = field['type'] ?? 'text';
    double fontSize = field['fontSize']?.toDouble() ?? 16.0;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, dialogSetState) {
          return AlertDialog(
            title: const Text('تعديل الحقل'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'اسم الحقل'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedType,
                    decoration: const InputDecoration(labelText: 'نوع الحقل'),
                    items: const [
                      DropdownMenuItem(value: 'text', child: Text('نص')),
                      DropdownMenuItem(value: 'image', child: Text('صورة')),
                      DropdownMenuItem(value: 'date', child: Text('تاريخ')),
                      DropdownMenuItem(value: 'number', child: Text('رقم')),
                      DropdownMenuItem(value: 'barcode', child: Text('باركود')),
                    ],
                    onChanged: (value) {
                      dialogSetState(() {
                        selectedType = value ?? 'text';
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: xController,
                          decoration: const InputDecoration(
                            labelText: 'موقع X',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: yController,
                          decoration: const InputDecoration(
                            labelText: 'موقع Y',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  if (selectedType == 'text') ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('حجم الخط:'),
                        Expanded(
                          child: Slider(
                            value: fontSize,
                            min: 8,
                            max: 36,
                            divisions: 28,
                            onChanged: (value) {
                              dialogSetState(() {
                                fontSize = value;
                              });
                            },
                          ),
                        ),
                        Text('${fontSize.toInt()}'),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: () {
                  final updatedField = {
                    'name': nameController.text,
                    'type': selectedType,
                    'x': double.tryParse(xController.text) ?? 50.0,
                    'y': double.tryParse(yController.text) ?? 50.0,
                    'fontSize': fontSize,
                  };
                  Provider.of<AppState>(
                    context,
                    listen: false,
                  ).updateField(index, updatedField);
                  Navigator.pop(context);
                },
                child: const Text('حفظ التغييرات'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class DataPage extends StatefulWidget {
  const DataPage({super.key});

  @override
  State<DataPage> createState() => _DataPageState();
}

class _DataPageState extends State<DataPage> {
  String _selectedMode = 'manual';
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, File?> _selectedImages = {};
  final Map<String, String?> _genderForImageFields = {};

  // إضافة متغيرات الذكاء الاصطناعي
  final AIInputAssistant _aiAssistant = AIInputAssistant();
  final Map<String, Map<String, dynamic>> _aiResults = {};
  final Map<String, bool> _showAIResults = {};
  final Map<String, GlobalKey> _fieldKeys = {};

  // قائمة الحقول المطلوبة
  final List<Map<String, dynamic>> _requiredFields = [
    {
      'name': 'الاسم الرباعي',
      'type': 'text',
      'icon': Icons.person,
      'hint': 'أدخل الاسم الرباعي',
      'isRequired': true,
    },
    {
      'name': 'الدولة & المحافظة',
      'type': 'text',
      'icon': Icons.location_on,
      'hint': 'مثال: اليمن - صنعاء',
      'isRequired': true,
    },
    {
      'name': 'الدور في الفريق',
      'type': 'text',
      'icon': Icons.work,
      'hint': 'أدخل الدور/الوظيفة',
      'isRequired': true,
    },
    {
      'name': 'الرقم المميز (ID)',
      'type': 'text',
      'icon': Icons.fingerprint,
      'hint': 'أدخل الرقم التعريفي',
      'isRequired': false,
    },
    // {
    //   'name': 'الباركود',
    //   'type': 'barcode',
    //   'icon': Icons.qr_code,
    //   'hint': 'أدخل رقم الباركود',
    //   'isRequired': true,
    // },
    {
      'name': 'الصورة الشخصية',
      'type': 'image',
      'icon': Icons.camera_alt,
      'hint': 'اختر صورة شخصية',
      'isRequired': false,
    },
  ];

  @override
  void initState() {
    super.initState();
    // تهيئة الكونترولرز لكل حقل
    for (final field in _requiredFields) {
      _controllers[field['name']] = TextEditingController();
      _fieldKeys[field['name']] = GlobalKey();
    }
  }

  @override
  void dispose() {
    _controllers.forEach((key, controller) => controller.dispose());
    _aiAssistant.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageHeader(
            context,
            icon: Icons.storage,
            title: 'إدخال البيانات',
            subtitle: 'أدخل بيانات البطاقات مطابقة لنموذج البطاقة',
          ),
          const SizedBox(height: 20),
          _buildModeSelector(),
          const SizedBox(height: 20),
          if (_selectedMode == 'auto') _buildAutoMode(context, appState),
          if (_selectedMode == 'manual') _buildManualMode(context, appState),
          if (_selectedMode == 'import') _buildImportMode(context),
        ],
      ),
    );
  }

  Widget _buildPageHeader(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              title,
              style: GoogleFonts.cairo(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            // زر تفعيل/إيقاف الذكاء الاصطناعي
            Tooltip(
              message: 'تفعيل/إيقاف الذكاء الاصطناعي',
              child: Switch(
                value: true,
                onChanged: (value) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        value
                            ? 'تم تفعيل الذكاء الاصطناعي'
                            : 'تم إيقاف الذكاء الاصطناعي',
                      ),
                    ),
                  );
                },
                activeColor: Colors.purple,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: TextStyle(color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildModeSelector() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            // Expanded(
            //   child: _buildModeButton(
            //     label: 'بطاقة واحدة',
            //     icon: Icons.add_circle,
            //     mode: 'auto',
            //   ),
            // ),
            Expanded(
              child: _buildModeButton(
                label: 'يدوي + ذكاء',
                icon: Icons.psychology,
                mode: 'manual',
              ),
            ),
            Expanded(
              child: _buildModeButton(
                label: 'استيراد',
                icon: Icons.file_upload,
                mode: 'import',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeButton({
    required String label,
    required IconData icon,
    required String mode,
  }) {
    final isSelected = _selectedMode == mode;

    return OutlinedButton.icon(
      onPressed: () {
        setState(() {
          _selectedMode = mode;
        });
      },
      icon: Icon(icon, size: 16),
      label: Text(label, textAlign: TextAlign.center),
      style: OutlinedButton.styleFrom(
        foregroundColor: isSelected ? Colors.white : null,
        backgroundColor: isSelected
            ? Theme.of(context).colorScheme.primary
            : null,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      ),
    );
  }

  Widget _buildAutoMode(BuildContext context, AppState appState) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // const Text(
            //   'إدخال بطاقة واحدة',
            //   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            // ),
            // const SizedBox(height: 8),
            // Text(
            //   'املأ الحقول المطلوبة لإدخال بطاقة واحدة بسرعة',
            //   style: TextStyle(color: Colors.grey[600]),
            // ),
            // const SizedBox(height: 20),

            // حقل الاسم الرباعي
            // _buildFieldInput(
            //   field: _requiredFields[0],
            //   controller: _controllers['الاسم الرباعي']!,
            // ),

            // const SizedBox(height: 16),

            // حقل الدولة والمحافظة
            // _buildFieldInput(
            //   field: _requiredFields[1],
            //   controller: _controllers['الدولة & المحافظة']!,
            // ),

            // const SizedBox(height: 16),

            // حقل الدور في الفريق
            // _buildFieldInput(
            //   field: _requiredFields[2],
            //   controller: _controllers['الدور في الفريق']!,
            // ),

            // const SizedBox(height: 16),

            // // حقل الباركود
            // Row(
            //   children: [
            //     Expanded(
            //       flex: 3,
            //       child: _buildFieldInput(
            //         field: _requiredFields[4],
            //         controller: _controllers['الباركود']!,
            //       ),
            //     ),
            //     const SizedBox(width: 12),
            //     Expanded(
            //       flex: 1,
            //       child: ElevatedButton.icon(
            //         onPressed: _generateBarcode,
            //         icon: const Icon(Icons.qr_code_scanner),
            //         label: const Text('توليد'),
            //         style: ElevatedButton.styleFrom(
            //           padding: const EdgeInsets.symmetric(vertical: 15),
            //         ),
            //       ),
            //     ),
            //   ],
            // ),

            // const SizedBox(height: 16),

            // حقل الصورة الشخصية
            // _buildImageFieldInput(_requiredFields[5]),

            const SizedBox(height: 20),
            // ElevatedButton.icon(
            //   onPressed: () => _saveCardData(context),
            //   icon: const Icon(Icons.save),
            //   label: const Text('حفظ البطاقة'),
            //   style: ElevatedButton.styleFrom(
            //     minimumSize: const Size(double.infinity, 50),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildManualMode(BuildContext context, AppState appState) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'إدخال يدوي + ذكاء اصطناعي',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                Icon(Icons.psychology, color: Colors.purple, size: 20),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'املأ جميع الحقول المطلوبة مع اقتراحات الذكاء الاصطناعي',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 20),

            Column(
              children: _requiredFields.map((field) {
                if (field['type'] == 'image') {
                  return Column(
                    children: [
                      _buildImageFieldInput(field),
                      const SizedBox(height: 16),
                    ],
                  );
                } else if (field['type'] == 'barcode') {
                  return Column(
                    children: [
                      _buildBarcodeField(field),
                      const SizedBox(height: 16),
                    ],
                  );
                } else {
                  return Column(
                    children: [
                      _buildFieldInput(
                        field: field,
                        controller: _controllers[field['name']]!,
                      ),
                      const SizedBox(height: 16),
                    ],
                  );
                }
              }).toList(),
            ),

            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => _saveCardData(context),
              icon: const Icon(Icons.save),
              label: const Text('حفظ البطاقة'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldInput({
    required Map<String, dynamic> field,
    required TextEditingController controller,
  }) {
    final String fieldName = field['name'];
    final bool showAI = _showAIResults[fieldName] ?? false;
    final Map<String, dynamic> aiResult = _aiResults[fieldName] ?? {};

    return Container(
      key: _fieldKeys[fieldName],
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // اسم الحقل على اليسار
              Container(
                width: 150,
                padding: const EdgeInsets.only(top: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      field['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.right,
                    ),
                    // مؤشر الذكاء الاصطناعي
                    if (aiResult.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.purple.shade50,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: Colors.purple.shade200,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.auto_awesome,
                              size: 12,
                              color: Colors.purple.shade700,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              'ذكاء',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.purple.shade700,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              // حقل الإدخال
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: controller,
                      decoration: InputDecoration(
                        hintText: field['hint'],
                        border: const OutlineInputBorder(),
                        prefixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(field['icon'], color: Colors.blue.shade600),
                            if (controller.text.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _showAIResults[fieldName] =
                                          !(_showAIResults[fieldName] ?? false);
                                    });
                                  },
                                  child: Icon(
                                    _showAIResults[fieldName] ?? false
                                        ? Icons.auto_awesome
                                        : Icons.auto_awesome_outlined,
                                    color: _showAIResults[fieldName] ?? false
                                        ? Colors.purple
                                        : Colors.purple.shade400,
                                    size: 20,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        suffixIcon: controller.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  controller.clear();
                                  setState(() {
                                    _aiResults.remove(fieldName);
                                    _showAIResults[fieldName] = false;
                                  });
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.grey[50],
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      onChanged: (value) {
                        // تحليل ذكي عند الكتابة
                        if (value.isNotEmpty) {
                          _aiAssistant.analyzeWithDebounce(value, fieldName, (
                            result,
                          ) {
                            setState(() {
                              _aiResults[fieldName] = result;
                              // عرض الاقتراحات تلقائياً إذا كانت هناك تصحيحات مهمة
                              if (result['corrections'].isNotEmpty ||
                                  result['warnings'].isNotEmpty) {
                                _showAIResults[fieldName] = true;
                              }
                            });
                          });
                        } else {
                          setState(() {
                            _aiResults.remove(fieldName);
                            _showAIResults[fieldName] = false;
                          });
                        }
                      },
                    ),

                    // عرض اقتراحات الذكاء الاصطناعي
                    if (showAI && aiResult.isNotEmpty)
                      _buildAISuggestions(fieldName, aiResult, controller),

                    // عرض التنبؤات تلقائياً
                    if (!showAI &&
                        aiResult['predictions'] != null &&
                        aiResult['predictions'].isNotEmpty)
                      _buildPredictions(
                        fieldName,
                        aiResult['predictions'],
                        controller,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAISuggestions(
    String fieldName,
    Map<String, dynamic> aiResult,
    TextEditingController controller,
  ) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.purple.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.purple.shade200, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // عنوان قسم الذكاء الاصطناعي
          Row(
            children: [
              Icon(Icons.psychology, size: 16, color: Colors.purple.shade700),
              const SizedBox(width: 6),
              Text(
                'اقتراحات الذكاء الاصطناعي',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.purple.shade700,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: Icon(
                  Icons.close,
                  size: 16,
                  color: Colors.purple.shade700,
                ),
                onPressed: () {
                  setState(() {
                    _showAIResults[fieldName] = false;
                  });
                },
              ),
            ],
          ),

          const SizedBox(height: 8),

          // التحذيرات (باللون البرتقالي)
          if (aiResult['warnings'] != null && aiResult['warnings'].isNotEmpty)
            ...aiResult['warnings']
                .map<Widget>(
                  (warning) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.warning_amber,
                          size: 14,
                          color: Colors.orange.shade700,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            warning,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.orange.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),

          // التصحيحات (باللون الأزرق)
          if (aiResult['corrections'] != null &&
              aiResult['corrections'].isNotEmpty)
            ...aiResult['corrections']
                .map<Widget>(
                  (correction) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.autorenew,
                          size: 14,
                          color: Colors.blue.shade700,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            correction,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),

          // الاقتراحات (باللون الأخضر)
          if (aiResult['suggestions'] != null &&
              aiResult['suggestions'].isNotEmpty)
            ...aiResult['suggestions']
                .map<Widget>(
                  (suggestion) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.lightbulb,
                          size: 14,
                          color: Colors.green.shade700,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            suggestion,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),

          // أزرار التطبيق التلقائي
          if (aiResult['autoFill'] != null && aiResult['autoFill'].isNotEmpty)
            _buildAutoFillButtons(fieldName, aiResult['autoFill'], controller),
        ],
      ),
    );
  }

  Widget _buildPredictions(
    String fieldName,
    List<dynamic> predictions,
    TextEditingController controller,
  ) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: predictions.map<Widget>((prediction) {
          return ActionChip(
            label: Text(
              prediction.toString(),
              style: const TextStyle(fontSize: 12),
            ),
            onPressed: () {
              controller.text = prediction.toString();
              _analyzeField(fieldName, prediction.toString());
            },
            backgroundColor: Colors.blue.shade50,
            labelStyle: TextStyle(color: Colors.blue.shade700),
            avatar: Icon(
              Icons.arrow_left,
              size: 16,
              color: Colors.blue.shade700,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAutoFillButtons(
    String fieldName,
    Map<String, dynamic> autoFill,
    TextEditingController controller,
  ) {
    List<Widget> buttons = [];

    if (autoFill['cleaned'] != null) {
      buttons.add(
        ElevatedButton.icon(
          onPressed: () {
            controller.text = autoFill['cleaned'];
            _analyzeField(fieldName, autoFill['cleaned']);
          },
          icon: const Icon(Icons.cleaning_services, size: 14),
          label: const Text('تنظيف'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            backgroundColor: Colors.blue.shade100,
            foregroundColor: Colors.blue.shade800,
          ),
        ),
      );
    }

    if (autoFill['titleCase'] != null) {
      buttons.add(
        ElevatedButton.icon(
          onPressed: () {
            controller.text = autoFill['titleCase'];
            _analyzeField(fieldName, autoFill['titleCase']);
          },
          icon: const Icon(Icons.text_format, size: 14),
          label: const Text('تنسيق'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            backgroundColor: Colors.green.shade100,
            foregroundColor: Colors.green.shade800,
          ),
        ),
      );
    }

    if (autoFill['formatted'] != null) {
      buttons.add(
        ElevatedButton.icon(
          onPressed: () {
            controller.text = autoFill['formatted'];
            _analyzeField(fieldName, autoFill['formatted']);
          },
          icon: const Icon(Icons.format_align_center, size: 14),
          label: const Text('ترتيب'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            backgroundColor: Colors.purple.shade100,
            foregroundColor: Colors.purple.shade800,
          ),
        ),
      );
    }

    if (autoFill['gender'] != null) {
      buttons.add(
        ElevatedButton.icon(
          onPressed: () {
            _applySuggestedGender(autoFill['gender']);
          },
          icon: Icon(
            autoFill['gender'] == 'ذكر' ? Icons.male : Icons.female,
            size: 14,
          ),
          label: Text(autoFill['gender']),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            backgroundColor: autoFill['gender'] == 'ذكر'
                ? Colors.blue.shade100
                : Colors.pink.shade100,
            foregroundColor: autoFill['gender'] == 'ذكر'
                ? Colors.blue.shade800
                : Colors.pink.shade800,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(spacing: 8, runSpacing: 8, children: buttons),
    );
  }

  Widget _buildImageFieldInput(Map<String, dynamic> field) {
    final String fieldName = field['name'];
    final File? selectedImage = _selectedImages[fieldName];
    final String? selectedGender = _genderForImageFields[fieldName];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // اسم الحقل
          Container(
            width: 150,
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  fieldName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color.fromARGB(255, 33, 150, 243),
                  ),
                  textAlign: TextAlign.right,
                ),
                // مؤشر الذكاء الاصطناعي للصورة
                if (selectedGender != null)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.purple.shade50,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: Colors.purple.shade200,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          size: 12,
                          color: Colors.purple.shade700,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          'ذكاء',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.purple.shade700,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // محتوى حقل الصورة
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (selectedImage != null)
                  Row(
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.green, width: 2),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(selectedImage, fit: BoxFit.cover),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => _pickImageForField(fieldName),
                            icon: const Icon(Icons.camera_alt),
                            label: const Text('تغيير'),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: () {
                              setState(() {
                                _selectedImages.remove(fieldName);
                              });
                            },
                            icon: const Icon(Icons.delete, size: 16),
                            label: const Text('إزالة'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _pickImageForField(fieldName),
                        icon: const Icon(Icons.photo_library),
                        label: const Text('اختيار صورة'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(200, 48),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'أو اختر جنساً لصورة افتراضية:',
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                setState(() {
                                  _genderForImageFields[fieldName] = 'ذكر';
                                });
                              },
                              icon: const Icon(Icons.male),
                              label: const Text('ذكر'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: selectedGender == 'ذكر'
                                    ? Colors.white
                                    : Colors.blue,
                                backgroundColor: selectedGender == 'ذكر'
                                    ? Colors.blue
                                    : null,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                setState(() {
                                  _genderForImageFields[fieldName] = 'أنثى';
                                });
                              },
                              icon: const Icon(Icons.female),
                              label: const Text('أنثى'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: selectedGender == 'أنثى'
                                    ? Colors.white
                                    : Colors.pink,
                                backgroundColor: selectedGender == 'أنثى'
                                    ? Colors.pink
                                    : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBarcodeField(Map<String, dynamic> field) {
    final String fieldName = field['name'];
    final Map<String, dynamic> aiResult = _aiResults[fieldName] ?? {};
    final bool showAI = _showAIResults[fieldName] ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 150,
              padding: const EdgeInsets.only(top: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    field['name'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  if (aiResult.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.purple.shade50,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: Colors.purple.shade200,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.auto_awesome,
                            size: 12,
                            color: Colors.purple.shade700,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            'ذكاء',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.purple.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controllers[field['name']]!,
                          decoration: InputDecoration(
                            hintText: field['hint'],
                            border: const OutlineInputBorder(),
                            prefixIcon: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  field['icon'],
                                  color: Colors.blue.shade600,
                                ),
                                if (_controllers[field['name']]!
                                    .text
                                    .isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 8),
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _showAIResults[fieldName] =
                                              !(_showAIResults[fieldName] ??
                                                  false);
                                        });
                                      },
                                      child: Icon(
                                        _showAIResults[fieldName] ?? false
                                            ? Icons.auto_awesome
                                            : Icons.auto_awesome_outlined,
                                        color:
                                            _showAIResults[fieldName] ?? false
                                            ? Colors.purple
                                            : Colors.purple.shade400,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            filled: true,
                            fillColor: Colors.grey[50],
                          ),
                          onChanged: (value) {
                            if (value.isNotEmpty) {
                              _aiAssistant.analyzeWithDebounce(
                                value,
                                fieldName,
                                (result) {
                                  setState(() {
                                    _aiResults[fieldName] = result;
                                  });
                                },
                              );
                            } else {
                              setState(() {
                                _aiResults.remove(fieldName);
                                _showAIResults[fieldName] = false;
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: _generateBarcode,
                        icon: const Icon(Icons.qr_code_scanner),
                        label: const Text('توليد'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            vertical: 15,
                            horizontal: 20,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // عرض اقتراحات الذكاء الاصطناعي للباركود
                  if (showAI && aiResult.isNotEmpty)
                    _buildAISuggestions(
                      fieldName,
                      aiResult,
                      _controllers[field['name']]!,
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildImportMode(BuildContext context) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'استيراد من ملف Excel',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // نموذج تخطيط الملف
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'تأكد أن ملف Excel يحتوي على الأعمدة التالية:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ..._requiredFields.map((field) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: Colors.green.shade600,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(field['name']),
                          if (field['isRequired']) ...[
                            const SizedBox(width: 4),
                            Text(
                              '(مطلوب)',
                              style: TextStyle(
                                color: Colors.red.shade600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey[300]!),
              ),
              child: InkWell(
                onTap: () => _pickExcelFile(context),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    children: [
                      Icon(
                        Icons.file_present,
                        size: 60,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'اسحب ملف Excel هنا',
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'أو انقر لاختيار ملف',
                        style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => _pickExcelFile(context),
                        icon: const Icon(Icons.folder_open),
                        label: const Text('اختر ملف Excel'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // الدوال المساعدة
  void _analyzeField(String fieldName, String value) {
    final result = _aiAssistant.analyzeText(value, fieldName);
    setState(() {
      _aiResults[fieldName] = result;
      _showAIResults[fieldName] = true;
    });
  }

  void _applySuggestedGender(String gender) {
    setState(() {
      _genderForImageFields['الصورة الشخصية'] = gender;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم تطبيق الجنس: $gender'),
        backgroundColor: Colors.purple,
      ),
    );
  }

  Future<void> _pickImageForField(String fieldName) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'gif'],
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _selectedImages[fieldName] = File(result.files.single.path!);
        _genderForImageFields.remove(fieldName);
      });
    }
  }

  List<Map<String, dynamic>> _importedCards = [];
  Future<void> _pickExcelFile(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx', 'csv'],
    );

    if (result != null) {
      try {
        final file = File(result.files.single.path!);
        final bytes = file.readAsBytesSync();
        final excel = ex.Excel.decodeBytes(bytes);

        List<Map<String, dynamic>> importedCards = [];

        for (var table in excel.tables.keys) {
          final sheet = excel.tables[table];
          if (sheet == null) continue;

          // استخراج العناوين من الصف الأول
          final headers = <String>[];
          for (var cell in sheet.rows.first) {
            headers.add(cell?.value.toString() ?? '');
          }

          // معالجة كل صف من البيانات
          for (int rowIndex = 1; rowIndex < sheet.rows.length; rowIndex++) {
            final row = sheet.rows[rowIndex];
            final cardData = <String, dynamic>{};

            for (int colIndex = 0; colIndex < headers.length; colIndex++) {
              final key = headers[colIndex];
              if (key.isNotEmpty) {
                final cellValue = row[colIndex]?.value;
                final value = cellValue?.toString() ?? '';
                cardData[key] = value;
              }
            }

            // فقط أضف البطاقة إذا كانت تحتوي على بيانات
            if (cardData.isNotEmpty) {
              // إضافة تاريخ الإنشاء والمعلومات الأخرى
              cardData['date'] = DateTime.now().toIso8601String();
              cardData['card_type'] = 'Team Out Put';

              // التحقق من الصورة
              final String? gender = _extractGenderFromExcel(cardData);

              // إنشاء خريطة آمنة للصورة
              final Map<String, dynamic> imageData = {};
              imageData['type'] = 'default_image';
              imageData['path'] = gender == 'أنثى'
                  ? 'assets/images/female.jpg'
                  : 'assets/images/male.jpg';
              imageData['has_image'] = false;
              imageData['gender'] = gender ?? 'ذكر';

              cardData['الصورة الشخصية'] = imageData;

              importedCards.add(cardData);
            }
          }
        }

        final appState = Provider.of<AppState>(context, listen: false);
        for (var card in importedCards) {
          appState.addCard(card);
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم استيراد ${importedCards.length} بطاقة'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        print('خطأ في استيراد ملف Excel: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في قراءة الملف: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // دالة مساعدة لاستخراج الجنس من بيانات Excel
  String? _extractGenderFromExcel(Map<String, dynamic> cardData) {
    // البحث في المفاتيح المختلفة للجنس
    final genderKeys = ['الجنس', 'جنس', 'gender', 'sex', 'النوع'];

    for (final key in genderKeys) {
      final value = cardData[key];
      if (value != null && value is String) {
        final lowerValue = value.toLowerCase();
        if (lowerValue.contains('أنثى') ||
            lowerValue.contains('انثى') ||
            lowerValue.contains('female') ||
            lowerValue == 'f') {
          return 'أنثى';
        } else if (lowerValue.contains('ذكر') ||
            lowerValue.contains('male') ||
            lowerValue == 'm') {
          return 'ذكر';
        }
      }
    }

    return null;
  }

  void _generateBarcode() {
    final now = DateTime.now();
    final barcode =
        'OUT-${now.year}${now.month}${now.day}${now.hour}${now.minute}${now.second}';
    final controller = _controllers['الباركود'];
    if (controller != null) {
      controller.text = barcode;
      _analyzeField('الباركود', barcode);
    }
  }

  void _saveCardData(BuildContext context) {
    try {
      // التحقق من الحقول المطلوبة
      final requiredFields = _requiredFields
          .where((field) => field['isRequired'] == true)
          .toList();

      final missingFields = <String>[];

      for (final field in requiredFields) {
        final fieldName = field['name'];
        final fieldType = field['type'];

        if (fieldType == 'image') {
          final hasImage =
              _selectedImages[fieldName] != null ||
              _genderForImageFields[fieldName] != null;
          if (!hasImage) {
            missingFields.add(fieldName);
          }
        } else {
          final controller = _controllers[fieldName];
          if (controller == null || controller.text.trim().isEmpty) {
            missingFields.add(fieldName);
          }
        }
      }

      if (missingFields.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'يرجى ملء الحقول التالية: ${missingFields.join('، ')}',
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
        return;
      }

      // تجميع البيانات بشكل آمن
      final Map<String, dynamic> finalCardData = {};

      // معالجة كل حقل بشكل آمن
      for (final field in _requiredFields) {
        final fieldName = field['name'];
        final fieldType = field['type'];

        if (fieldType == 'image') {
          final File? selectedImage = _selectedImages[fieldName];
          final String? selectedGender = _genderForImageFields[fieldName];

          if (selectedImage != null) {
            // تخزين مسار الصورة فقط كـ String
            finalCardData[fieldName] = selectedImage.path;
          } else if (selectedGender != null) {
            // تخزين الجنس فقط
            finalCardData[fieldName] = selectedGender;
          }
        } else {
          final controller = _controllers[fieldName];
          if (controller != null && controller.text.trim().isNotEmpty) {
            // تخزين النص مباشرة
            finalCardData[fieldName] = controller.text.trim();
          }
        }
      }

      // إضافة معلومات إضافية بشكل آمن
      final DateTime now = DateTime.now();
      finalCardData['date'] = now.toIso8601String();
      finalCardData['card_type'] = 'Team Out Put';
      finalCardData['created_at'] = now.millisecondsSinceEpoch;
      finalCardData['batch_id'] = 'batch_${now.year}${now.month}${now.day}';
      finalCardData['version'] = '1.0';

      // طباعة البيانات للتأكد
      print('بيانات البطاقة قبل الحفظ:');
      finalCardData.forEach((key, value) {
        print('$key: $value (نوع: ${value.runtimeType})');
      });

      // حفظ البطاقة
      final appState = Provider.of<AppState>(context, listen: false);

      try {
        appState.addCard(finalCardData);

        // تسجيل الحفظ
        print(
          'تم حفظ بطاقة جديدة بنجاح: ${finalCardData['الاسم الرباعي'] ?? 'بدون اسم'}',
        );
        print('إجمالي البطاقات: ${appState.cardsCount}');

        // مسح الحقول
        _clearFields();

        // إظهار رسالة نجاح
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حفظ البطاقة بنجاح'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      } catch (e) {
        print('خطأ في حفظ البطاقة في AppState: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في حفظ البطاقة: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      print('خطأ في حفظ البطاقة: $e');
      print('Stack trace: ${e.toString()}');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ أثناء الحفظ: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  void _clearFields() {
    // مسح جميع الحقول
    for (var controller in _controllers.values) {
      controller.clear();
    }

    // مسح الصور المحددة
    _selectedImages.clear();
    _genderForImageFields.clear();

    // مسح نتائج الذكاء الاصطناعي
    _aiResults.clear();
    _showAIResults.clear();

    // تحديث الواجهة
    if (mounted) {
      setState(() {});
    }
  }
}

class PreviewPage extends StatelessWidget {
  const PreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Column(
          children: [
            _buildPreviewHeader(context),
            Expanded(
              child: appState.cardsData.isEmpty
                  ? _buildEmptyState(context)
                  : _buildCardsGrid(context, appState),
            ),
            if (appState.cardsData.isNotEmpty) _buildBatchActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.preview, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              const Text(
                'معاينة البطاقات',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'عرض وتعديل البطاقات قبل التصدير',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'بحث في البطاقات...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.filter_list),
                tooltip: 'تصفية',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.credit_card, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 20),
            const Text(
              'لا توجد بطاقات لعرضها',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              'قم بإدخال بيانات البطاقات أولاً',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                final homeState = context
                    .findAncestorStateOfType<_HomePageState>();
                if (homeState != null) {
                  homeState._pageController.animateToPage(
                    3,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                }
              },
              icon: const Icon(Icons.add),
              label: const Text('إضافة بطاقات'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardsGrid(BuildContext context, AppState appState) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // بطاقتين في كل صف
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.7, // نسبة العرض إلى الطول (تعديل حسب الحاجة)
      ),
      itemCount: appState.cardsData.length,
      itemBuilder: (context, index) {
        final card = appState.cardsData[index];
        return _buildCardItem(context, card, index);
      },
    );
  }

  Widget _buildCardItem(
    BuildContext context,
    Map<String, dynamic> card,
    int index,
  ) {
    // استخراج البيانات من البطاقة
    final String fullName = _extractFullName(card);
    final String countryCity = _extractCountryCity(card);
    final String teamRole = _extractTeamRole(card);
    final String id = _extractId(card);

    // استخراج معلومات الصورة بطريقة مبسطة
    final String? gender = _extractGender(card);

    // تحديد مسار الصورة بناءً على الجنس
    String? displayImagePath;
    if (gender != null) {
      displayImagePath = gender == 'أنثى'
          ? 'assets/images/female.jpg'
          : 'assets/images/male.jpg';
    }

    final bool hasImage = displayImagePath != null;

    return Card(
      elevation: 5,
      margin: const EdgeInsets.all(4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Colors.grey.shade100],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          children: [
            // خلفية زخرفية
            Positioned(
              top: -20,
              right: -20,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.green.shade100.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            Positioned(
              bottom: -30,
              left: -30,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.blue.shade100.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            // محتوى البطاقة
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Column(
                      children: [
                        Text(
                          'OUT PUT',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade900,
                            letterSpacing: 2,
                          ),
                        ),
                        Text(
                          'للمأوم التقنية والحلول البرمجية',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade700,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // البيانات على اليمين
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildDataField(
                                label: 'الاسم الرباعي',
                                value: fullName,
                                icon: Icons.person,
                                isMain: true,
                              ),

                              const SizedBox(height: 6),

                              _buildDataField(
                                label: 'الدولة & المحافظة',
                                value: countryCity,
                                icon: Icons.location_on,
                              ),

                              const SizedBox(height: 6),

                              _buildDataField(
                                label: 'الدور في الفريق',
                                value: teamRole,
                                icon: Icons.work,
                              ),

                              const SizedBox(height: 6),
                              // عرض الرقم المميز (ID)
                              if (id.isNotEmpty)
                                _buildDataField(
                                  label: 'الرقم المميز',
                                  value: id,
                                  icon: Icons.fingerprint,
                                  valueColor: Colors.red.shade700,
                                ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 8),
                        // الصورة على اليسار
                        Expanded(
                          flex: 3,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),

                              Container(
                                width: 110,
                                height: 120,
                                decoration: BoxDecoration(
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.3),
                                      blurRadius: 5,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: _buildCardImage(
                                  displayImagePath,
                                  hasImage,
                                  gender,
                                ),
                              ),

                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: Colors.blue.shade200,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      'عضوية',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue.shade800,
                                      ),
                                    ),
                                    Text(
                                      'Team Out Put',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.blue.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataField({
    required String label,
    required String value,
    required IconData icon,
    bool isMain = false,
    Color? valueColor,
  }) {
    final isSpecialField =
        label.contains('الاسم الرباعي') ||
        label.contains('الدولة & المحافظة') ||
        label.contains('الدور في الفريق');
    final isIdField = label.contains('الرقم المميز');

    Color labelColor = Colors.red;
    Color valueTextColor;

    if (isIdField) {
      valueTextColor = Colors.blue;
    } else if (isSpecialField) {
      valueTextColor = Colors.blue.shade800;
    } else {
      valueTextColor = Colors.grey.shade900;
    }

    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300, width: 0.5),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 14, color: labelColor),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      color: labelColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value.isNotEmpty ? value : 'غير محدد',
                    style: TextStyle(
                      fontSize: isSpecialField || isIdField ? 13 : 11,
                      color: valueTextColor,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardImage(String? imagePath, bool hasImage, String? gender) {
    if (!hasImage) {
      return Container(
        color: Colors.grey.shade200,
        child: Center(
          child: Icon(Icons.person, size: 30, color: Colors.grey.shade400),
        ),
      );
    }

    if (imagePath == null) {
      // إذا لم تكن هناك صورة، نعرض أيقونة حسب الجنس
      return Container(
        color: gender == 'ذكر' ? Colors.blue.shade50 : Colors.pink.shade50,
        child: Center(
          child: Icon(
            gender == 'ذكر' ? Icons.male : Icons.female,
            size: 30,
            color: gender == 'ذكر' ? Colors.blue : Colors.pink,
          ),
        ),
      );
    }

    try {
      // محاولة تحميل الصورة
      if (imagePath.startsWith('assets/')) {
        return Image.asset(
          imagePath,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            // إذا فشل تحميل صورة الأصول، نعرض أيقونة
            return Container(
              color: gender == 'ذكر'
                  ? Colors.blue.shade50
                  : Colors.pink.shade50,
              child: Center(
                child: Icon(
                  gender == 'ذكر' ? Icons.male : Icons.female,
                  size: 30,
                  color: gender == 'ذكر' ? Colors.blue : Colors.pink,
                ),
              ),
            );
          },
        );
      } else {
        try {
          // محاولة تحميل صورة من الملف
          return Image.file(
            File(imagePath),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              // إذا فشل تحميل صورة الملف، نعرض أيقونة
              return Container(
                color: gender == 'ذكر'
                    ? Colors.blue.shade50
                    : Colors.pink.shade50,
                child: Center(
                  child: Icon(
                    gender == 'ذكر' ? Icons.male : Icons.female,
                    size: 30,
                    color: gender == 'ذكر' ? Colors.blue : Colors.pink,
                  ),
                ),
              );
            },
          );
        } catch (e) {
          // إذا فشل تحميل الملف، نعرض أيقونة
          return Container(
            color: gender == 'ذكر' ? Colors.blue.shade50 : Colors.pink.shade50,
            child: Center(
              child: Icon(
                gender == 'ذكر' ? Icons.male : Icons.female,
                size: 30,
                color: gender == 'ذكر' ? Colors.blue : Colors.pink,
              ),
            ),
          );
        }
      }
    } catch (e) {
      // في حالة أي خطأ، نعرض أيقونة حسب الجنس
      return Container(
        color: gender == 'ذكر' ? Colors.blue.shade50 : Colors.pink.shade50,
        child: Center(
          child: Icon(
            gender == 'ذكر' ? Icons.male : Icons.female,
            size: 30,
            color: gender == 'ذكر' ? Colors.blue : Colors.pink,
          ),
        ),
      );
    }
  }
  // الدوال المساعدة لاستخراج البيانات - مع التصحيحات

  String _extractFullName(Map<String, dynamic> card) {
    try {
      // البحث عن الاسم الرباعي
      final keys = [
        'الاسم الرباعي',
        'الاسم',
        'اسم',
        'full_name',
        'name',
        'الاسم الرابع',
      ];

      for (final key in keys) {
        if (card.containsKey(key)) {
          final value = card[key];
          if (value is String && value.isNotEmpty) {
            return value;
          } else if (value is Map) {
            try {
              final Map<String, dynamic> mapValue = {};
              value.forEach((k, v) {
                mapValue[k.toString()] = v;
              });

              if (mapValue['value'] != null) {
                return mapValue['value'].toString();
              } else if (mapValue['type'] != null) {
                return mapValue['type'].toString();
              }
            } catch (e) {
              continue;
            }
          }
        }
      }

      // البحث في جميع المفاتيح
      for (final entry in card.entries) {
        final key = entry.key.toString().toLowerCase();
        final value = entry.value;

        if (key.contains('اسم') || key.contains('name')) {
          if (value is String && value.isNotEmpty) {
            return value;
          }
        }
      }

      return 'غير محدد';
    } catch (e) {
      return 'غير محدد';
    }
  }

  String _extractCountryCity(Map<String, dynamic> card) {
    // البحث عن الدولة والمحافظة
    final keys = [
      'الدولة & المحافظة',
      'الدولة والمحافظة',
      'الدولة',
      'المحافظة',
      'البلد',
      'country',
      'city',
    ];

    String value = '';
    for (final key in keys) {
      final val = card[key];
      if (val != null &&
          val.toString().isNotEmpty &&
          val.toString() != 'ذكر' &&
          val.toString() != 'أنثى') {
        if (val is String) {
          value = val;
          break;
        } else if (val is Map && val['value'] != null) {
          value = val['value'].toString();
          break;
        }
      }
    }

    if (value.isEmpty) {
      String country = '';
      String city = '';

      for (final entry in card.entries) {
        final key = entry.key.toString().toLowerCase();
        final val = entry.value;

        if (key.contains('دولة') ||
            key.contains('بلد') ||
            key.contains('country')) {
          if (val is String &&
              val.isNotEmpty &&
              val != 'ذكر' &&
              val != 'أنثى') {
            country = val;
          } else if (val is Map && val['value'] != null) {
            country = val['value'].toString();
          }
        } else if (key.contains('محافظة') ||
            key.contains('مدينة') ||
            key.contains('city')) {
          if (val is String &&
              val.isNotEmpty &&
              val != 'ذكر' &&
              val != 'أنثى') {
            city = val;
          } else if (val is Map && val['value'] != null) {
            city = val['value'].toString();
          }
        }
      }

      if (country.isNotEmpty && city.isNotEmpty) {
        value = '$country - $city';
      } else if (country.isNotEmpty) {
        value = country;
      } else if (city.isNotEmpty) {
        value = city;
      }
    }

    return value.isNotEmpty ? value : 'غير محدد';
  }

  String _extractTeamRole(Map<String, dynamic> card) {
    // البحث عن الدور في الفريق
    final keys = [
      'الدور في الفريق',
      'الدور',
      'الوظيفة',
      'role',
      'position',
      'team_role',
      'وظيفة',
    ];

    for (final key in keys) {
      final value = card[key];
      if (value != null &&
          value.toString().isNotEmpty &&
          value.toString() != 'ذكر' &&
          value.toString() != 'أنثى') {
        if (value is String) return value;
        if (value is Map) {
          if (value['value'] != null) return value['value'].toString();
          if (value['type'] != null) return value['type'].toString();
        }
      }
    }

    return 'غير محدد';
  }

  String _extractId(Map<String, dynamic> card) {
    // البحث عن الرقم المميز - مع كل الاحتمالات
    final keys = [
      'الرقم المميز',
      'الرقم المميز (ID)',
      'ID',
      'id',
      'الرقم التعريفي',
      'رقم',
      'رقم الهوية',
      
      'barcode',
    ];

    for (final key in keys) {
      final value = card[key];
      if (value != null && value.toString().isNotEmpty) {
        if (value is String) return value;
        if (value is Map) {
          if (value['value'] != null) return value['value'].toString();
          return value.toString();
        }
        return value.toString();
      }
    }

    // البحث في جميع المفاتيح
    for (final entry in card.entries) {
      final key = entry.key.toString().toLowerCase();
      final value = entry.value;

      if (key.contains('رقم') ||
          key.contains('id') ||
          key.contains('باركود') ||
          key.contains('barcode')) {
        if (value is String &&
            value.isNotEmpty &&
            value != 'ذكر' &&
            value != 'أنثى') {
          return value;
        }
      }
    }

    return '';
  }

  String? _extractImagePath(Map<String, dynamic> card) {
    try {
      // البحث المباشر في المفاتيح المعروفة
      final knownKeys = [
        'الصورة الشخصية',
        'صورة شخصية',
        'personal_image',
        'image',
      ];

      for (final key in knownKeys) {
        if (card.containsKey(key)) {
          final value = card[key];
          if (value is String && value.isNotEmpty) {
            return value;
          }
        }
      }

      return null;
    } catch (e) {
      print('خطأ في استخراج مسار الصورة: $e');
      return null;
    }
  }

  String? _extractGender(Map<String, dynamic> card) {
    try {
      // البحث عن الجنس
      for (final entry in card.entries) {
        final key = entry.key.toString().toLowerCase();
        final value = entry.value;

        if (key.contains('جنس') ||
            key.contains('gender') ||
            key.contains('sex')) {
          if (value is String) {
            if (value == 'ذكر' || value == 'أنثى') {
              return value;
            }
          } else if (value is Map) {
            try {
              final Map<String, dynamic> mapValue = {};
              value.forEach((k, v) {
                mapValue[k.toString()] = v;
              });

              if (mapValue['gender'] != null) {
                return mapValue['gender'].toString();
              }
            } catch (e) {
              continue;
            }
          }
        }
      }

      // البحث في حقول الصورة
      for (final entry in card.entries) {
        final value = entry.value;

        if (value is Map) {
          try {
            final Map<String, dynamic> mapValue = {};
            value.forEach((k, v) {
              mapValue[k.toString()] = v;
            });

            if (mapValue['gender'] != null) {
              return mapValue['gender'].toString();
            }
          } catch (e) {
            continue;
          }
        }
      }

      // البحث في القيم
      for (final value in card.values) {
        if (value is String) {
          if (value == 'ذكر' || value == 'أنثى') {
            return value;
          }
        }
      }

      return null;
    } catch (e) {
      print('خطأ في استخراج الجنس: $e');
      return null;
    }
  }

  Widget _buildBatchActions(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.check_box, size: 16),
              label: const Text('تحديد الكل'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.delete, size: 16),
              label: const Text('حذف المحدد'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                final homeState = context
                    .findAncestorStateOfType<_HomePageState>();
                if (homeState != null) {
                  homeState._pageController.animateToPage(
                    5,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                }
              },
              icon: const Icon(Icons.download, size: 16),
              label: const Text('تصدير'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ExportPage extends StatefulWidget {
  const ExportPage({super.key});

  @override
  State<ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends State<ExportPage> {
  String _selectedFormat = 'pdf';
  bool _highQuality = true;
  bool _addWatermark = true;
  bool _includeMetadata = false;
  String _paperSize = 'A4';
  String _cardsPerPage = '4';
  bool _isExporting = false;
  double _exportProgress = 0.0;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageHeader(
            icon: Icons.file_download,
            title: 'تصدير البطاقات',
            subtitle: 'اختر طريقة التصدير والإعدادات',
          ),
          const SizedBox(height: 20),
          _buildFormatSelector(),
          const SizedBox(height: 20),
          _buildExportSettings(),
          const SizedBox(height: 20),
          if (_isExporting) _buildExportProgress(),
          const SizedBox(height: 20),
          _buildExportActions(context),
        ],
      ),
    );
  }

  Widget _buildPageHeader({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              title,
              style: GoogleFonts.cairo(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: TextStyle(color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildFormatSelector() {
    final List<Map<String, dynamic>> formats = [
      {
        'icon': Icons.picture_as_pdf,
        'title': 'PDF',
        'subtitle': 'ملف واحد بجميع البطاقات',
        'format': 'pdf',
      },
      {
        'icon': Icons.image,
        'title': 'صور',
        'subtitle': 'كل بطاقة كصورة منفصلة',
        'format': 'images',
      },
      {
        'icon': Icons.archive,
        'title': 'ZIP',
        'subtitle': 'حزمة مضغوطة',
        'format': 'zip',
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.9,
      ),
      itemCount: formats.length,
      itemBuilder: (context, index) {
        final format = formats[index];
        final isSelected = _selectedFormat == format['format'];

        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedFormat = format['format'];
            });
          },
          child: Card(
            elevation: isSelected ? 4 : 2,
            color: isSelected
                ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                : null,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    format['icon'],
                    size: 32,
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    format['title'],
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    format['subtitle'],
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildExportSettings() {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'إعدادات التصدير',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Column(
              children: [
                _buildSettingCheckbox(
                  label: 'جودة عالية (300 DPI)',
                  value: _highQuality,
                  onChanged: (value) {
                    setState(() {
                      _highQuality = value ?? true;
                    });
                  },
                ),
                _buildSettingCheckbox(
                  label: 'إضافة شعار التطبيق',
                  value: _addWatermark,
                  onChanged: (value) {
                    setState(() {
                      _addWatermark = value ?? true;
                    });
                  },
                ),
                _buildSettingCheckbox(
                  label: 'تضمين معلومات البطاقة',
                  value: _includeMetadata,
                  onChanged: (value) {
                    setState(() {
                      _includeMetadata = value ?? false;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSettingDropdown(
              label: 'حجم الورق:',
              value: _paperSize,
              items: const ['A4', 'A5', 'Letter', 'مخصص'],
              onChanged: (value) {
                setState(() {
                  _paperSize = value ?? 'A4';
                });
              },
            ),
            const SizedBox(height: 12),
            _buildSettingDropdown(
              label: 'بطاقات في كل صفحة:',
              value: _cardsPerPage,
              items: const ['1', '2', '4', '9'],
              onChanged: (value) {
                setState(() {
                  _cardsPerPage = value ?? '4';
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingCheckbox({
    required String label,
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return CheckboxListTile(
      title: Text(label),
      value: value,
      onChanged: onChanged,
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      dense: true,
    );
  }

  Widget _buildSettingDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Row(
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(width: 12),
        Expanded(
          child: DropdownButtonFormField<String>(
            value: value,
            items: items.map((item) {
              return DropdownMenuItem(value: item, child: Text(item));
            }).toList(),
            onChanged: onChanged,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExportProgress() {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'جاري التصدير...',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: _exportProgress,
              backgroundColor: Colors.grey[300],
              color: Colors.green,
            ),
            const SizedBox(height: 8),
            Text('${(_exportProgress * 100).toInt()}%'),
          ],
        ),
      ),
    );
  }

  Widget _buildExportActions(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final hasCards = appState.cardsCount > 0;

    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: hasCards && !_isExporting ? _startExport : null,
          icon: const Icon(Icons.play_arrow),
          label: const Text('بدء التصدير'),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 50),
          ),
        ),
        if (!hasCards) ...[
          const SizedBox(height: 12),
          Text('لا توجد بطاقات للتصدير', style: TextStyle(color: Colors.red)),
        ],
      ],
    );
  }

  Future<void> _startExport() async {
    setState(() {
      _isExporting = true;
      _exportProgress = 0.0;
    });

    // محاكاة عملية التصدير
    for (int i = 0; i <= 100; i += 10) {
      await Future.delayed(const Duration(milliseconds: 200));
      setState(() {
        _exportProgress = i / 100;
      });
    }

    setState(() {
      _isExporting = false;
    });

    // عرض خيارات بعد التصدير
    _showExportCompleteDialog();
  }

  void _showExportCompleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text('تم التصدير بنجاح'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('تم تصدير البطاقات بصيغة ${_selectedFormat.toUpperCase()}'),
            const SizedBox(height: 8),
            const Text('يمكنك الآن مشاركة الملف أو حفظه على هاتفك.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('مشاركة الملف'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حفظ على الهاتف'),
          ),
        ],
      ),
    );
  }
}

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageHeader(
            context,
            icon: Icons.help,
            title: 'المساعدة',
            subtitle: 'دليل استخدام التطبيق',
          ),
          const SizedBox(height: 20),
          _buildHelpSection(
            context,
            title: 'بداية سريعة',
            icon: Icons.play_arrow,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('1. ارفع صورة البطاقة الفارغة من صفحة "رفع النموذج"'),
                Text('2. حدد أماكن الحقول في صفحة "إعدادات النموذج"'),
                Text('3. أدخل البيانات في صفحة "إدخال البيانات"'),
                Text('4. قم بمعاينة البطاقات في صفحة "معاينة البطاقات"'),
                Text('5. صدر البطاقات بصيغة PDF أو صور من صفحة "تصدير"'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildHelpSection(
            context,
            title: 'الذكاء الاصطناعي المحلي',
            icon: Icons.psychology,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('• كشف تلقائي للحقول في النماذج'),
                Text('• فحص البيانات لاكتشاف الأخطاء والمكررات'),
                Text('• اقتراح ألوان وخطوط متناسقة'),
                Text('• ضبط تلقائي لحجم الصور'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildHelpSection(
            context,
            title: 'استكشاف الأخطاء',
            icon: Icons.error_outline,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFAQItem(
                  question: 'التطبيق لا يحفظ البيانات؟',
                  answer:
                      'تأكد من أن التطبيق لديه صلاحية تخزين البيانات في المتصفح.',
                ),
                _buildFAQItem(
                  question: 'ملفات Excel لا تعمل؟',
                  answer:
                      'تأكد من أن الملف بصيغة .xlsx أو .csv وأن الصف الأول يحتوي العناوين.',
                ),
                _buildFAQItem(
                  question: 'جودة الصور منخفضة؟',
                  answer: 'تفعيل خيار "جودة عالية" في صفحة التصدير.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildAppInfo(context, appState),
        ],
      ),
    );
  }

  Widget _buildPageHeader(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              title,
              style: GoogleFonts.cairo(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: TextStyle(color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildHelpSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Widget content,
  }) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            content,
          ],
        ),
      ),
    );
  }

  Widget _buildFAQItem({required String question, required String answer}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(answer, style: TextStyle(color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildAppInfo(BuildContext context, AppState appState) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'معلومات التطبيق',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 3,
              children: [
                _buildInfoItem(label: 'الإصدار:', value: '1.0.0'),
                _buildInfoItem(
                  label: 'التخزين المستخدم:',
                  value: '${appState.storageUsed.toStringAsFixed(1)}%',
                ),
                _buildInfoItem(
                  label: 'البطاقات المحفوظة:',
                  value: appState.cardsCount.toString(),
                ),
                _buildInfoItem(
                  label: 'النماذج المحفوظة:',
                  value: appState.templatesCount.toString(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () {
                _showResetDialog(context);
              },
              icon: const Icon(Icons.restart_alt),
              label: const Text('إعادة تعيين التطبيق'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(value),
      ],
    );
  }

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إعادة تعيين التطبيق'),
        content: const Text(
          'هل أنت متأكد من رغبتك في إعادة تعيين التطبيق؟ ستفقد جميع البيانات المحفوظة.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Provider.of<AppState>(context, listen: false).clearAll();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تم إعادة تعيين التطبيق بنجاح'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('إعادة تعيين'),
          ),
        ],
      ),
    );
  }
}
