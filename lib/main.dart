import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// =====================================================
// 1) إعدادات Supabase والثيم
// =====================================================
const String supaUrl = 'https://hzzqcwijjcakzsqobnva.supabase.co';
const String supaKey = 'sb_publishable_9Tvtu5UKqeK94DI4BnNOJg_TS3hqR7x';

const Color shifaGreen = Color(0xFF0F5132);
const Color shifaGold = Color(0xFF9A7B3C);
const Color shifaBg = Color(0xFFF8F9FA);
const Color shifaPale = Color(0xFFE8F1EC);

final SupabaseClient db = Supabase.instance.client;
typedef Rows = List<Map<String, dynamic>>;

const Map<String, String> statusAr = {
  'pending': 'بانتظار موافقة المستشفى',
  'approved': 'تمت الموافقة، يرجى الحضور',
  'rejected': 'مرفوض',
  'cancelled': 'ملغي',
  'attended': 'تمت المعاينة',
  'no_show': 'لم يتم الحضور',
};

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supaUrl, anonKey: supaKey);
  runApp(const ShifaApp());
}

void toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
  );
}

String errText(Object error) {
  if (error is AuthException) return error.message;
  if (error is PostgrestException) return error.message;
  if (error is StorageException) return error.message;
  return error.toString();
}

String imageExtension(XFile file) {
  final name = file.name.toLowerCase();
  final dot = name.lastIndexOf('.');
  if (dot >= 0) {
    final ext = name.substring(dot + 1);
    if (['jpg', 'jpeg', 'png', 'webp', 'heic'].contains(ext)) {
      return ext == 'jpeg' ? 'jpg' : ext;
    }
  }
  return 'jpg';
}

String imageMime(String extension) {
  switch (extension) {
    case 'png':
      return 'image/png';
    case 'webp':
      return 'image/webp';
    case 'heic':
      return 'image/heic';
    default:
      return 'image/jpeg';
  }
}


class ShifaApp extends StatelessWidget {
  const ShifaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'منصة شفاء',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: shifaBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: shifaGreen,
          primary: shifaGreen,
          secondary: shifaGold,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: shifaBg,
          foregroundColor: shifaGreen,
          centerTitle: false,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 17,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(
              color: shifaGreen,
              width: 1.6,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Colors.red),
          ),
        ),
      ),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const SplashPage(),
    );
  }
}

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _startApp();
  }

  Future<void> _startApp() async {
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    final nextPage = db.auth.currentSession == null
        ? const AuthPage()
        : const HomePage();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => nextPage),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: shifaGreen,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/shifa_logo.png',
                  width: 230,
                  height: 230,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 25),
                const Text(
                  'SHIFA – شفاء',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: shifaGold,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  'النظام الوطني الذكي لحجز وتوزيع المواعيد الطبية',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'وزارة الصحة العامة والسكان – الجمهورية اليمنية',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 55),
                const Text(
                  'جاري التحميل...',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 15),
                const SizedBox(
                  width: 260,
                  child: LinearProgressIndicator(
                    backgroundColor: Colors.white30,
                    valueColor: AlwaysStoppedAnimation<Color>(shifaGold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
// =====================================================
// 2) تسجيل الدخول وإنشاء الحساب
// =====================================================
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();

  bool _register = false;
  bool _busy = false;

  Future<void> _go() async {
    if (_email.text.trim().isEmpty || _pass.text.isEmpty) {
      toast(context, 'اكتب البريد الإلكتروني وكلمة المرور');
      return;
    }
    if (_register &&
        (_name.text.trim().isEmpty || _phone.text.trim().isEmpty)) {
      toast(context, 'اكتب الاسم ورقم الجوال');
      return;
    }

    setState(() => _busy = true);
    try {
      if (_register) {
        final result = await db.auth.signUp(
          email: _email.text.trim(),
          password: _pass.text,
          data: {
            'full_name': _name.text.trim(),
            'phone': _phone.text.trim(),
          },
        );

        if (!mounted) return;
        if (result.session != null && result.user != null) {
          await db.from('profiles').upsert({
            'id': result.user!.id,
            'full_name': _name.text.trim(),
            'phone': _phone.text.trim(),
          });
          if (mounted) toast(context, 'تم إنشاء الحساب بنجاح');
        } else {
          toast(
            context,
            'تم إنشاء الحساب. افتح بريدك لتأكيد الحساب ثم سجّل الدخول',
          );
        }
      } else {
        await db.auth.signInWithPassword(
          email: _email.text.trim(),
          password: _pass.text,
        );
      }
    } catch (e) {
      if (mounted) toast(context, errText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 44,
                  backgroundColor: shifaGreen,
                  child: Icon(
                    Icons.local_hospital,
                    color: Colors.white,
                    size: 48,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'منصة شفاء',
                  style: TextStyle(
                    color: shifaGreen,
                    fontSize: 29,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'رعايتك الصحية أقرب إليك',
                  style: TextStyle(color: shifaGold),
                ),
                const SizedBox(height: 30),
                if (_register) ...[
                  TextField(
                    controller: _name,
                    decoration: const InputDecoration(
                      labelText: 'الاسم الكامل',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'رقم الجوال',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'البريد الإلكتروني',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _pass,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'كلمة المرور',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: _busy ? null : _go,
                    child: Text(
                      _busy
                          ? 'يرجى الانتظار...'
                          : (_register ? 'إنشاء حساب' : 'تسجيل الدخول'),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => setState(() => _register = !_register),
                  child: Text(
                    _register
                        ? 'لدي حساب، تسجيل الدخول'
                        : 'مريض جديد؟ أنشئ حساباً',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================
// 3) التطبيق والتنقل السفلي
// =====================================================
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int index = 0;
  final GlobalKey<BookingsTabState> _bookingsKey =
      GlobalKey<BookingsTabState>();

  Future<void> _openBook() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(builder: (_) => const BookPage()),
    );
    if (result == true && mounted) {
      await _bookingsKey.currentState?.reload();
      if (mounted) setState(() => index = 2);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeTab(
        onBook: _openBook,
        onBookings: () => setState(() => index = 2),
        onSections: () => setState(() => index = 1),
      ),
      const SectionsTab(),
      BookingsTab(key: _bookingsKey, onBook: _openBook),
      const HospitalsTab(),
      const AccountTab(),
    ];

    return Scaffold(
      body: SafeArea(child: IndexedStack(index: index, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        backgroundColor: Colors.white,
        indicatorColor: shifaGreen.withOpacity(0.12),
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: shifaGreen),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view, color: shifaGreen),
            label: 'الأقسام',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month, color: shifaGreen),
            label: 'حجوزاتي',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_hospital_outlined),
            selectedIcon: Icon(Icons.local_hospital, color: shifaGreen),
            label: 'المستشفيات',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: shifaGreen),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }
}

// =====================================================
// 4) الصفحة الرئيسية
// =====================================================
class HomeTab extends StatefulWidget {
  final VoidCallback onBook;
  final VoidCallback onBookings;
  final VoidCallback onSections;

  const HomeTab({
    super.key,
    required this.onBook,
    required this.onBookings,
    required this.onSections,
  });

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  Rows doctors = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadDoctors();
  }

  Future<void> _loadDoctors() async {
    if (mounted) setState(() => loading = true);
    try {
      final result = await db
          .from('doctors')
          .select('id,full_name,specialty')
          .eq('is_active', true)
          .limit(6);
      if (mounted) {
        setState(() {
          doctors = List<Map<String, dynamic>>.from(result);
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => loading = false);
        toast(context, errText(e));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userName =
        db.auth.currentUser?.userMetadata?['full_name'] ?? 'مريضنا العزيز';

    return RefreshIndicator(
      onRefresh: _loadDoctors,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: shifaGreen,
                child: Icon(Icons.local_hospital, color: Colors.white),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'شفاء | SHIFA',
                  style: TextStyle(
                    color: shifaGreen,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: widget.onBookings,
                icon: const Icon(Icons.notifications_none),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'مرحباً، $userName',
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const Text(
            'نتمنى لك دوام الصحة والعافية',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),
          Container(
            height: 205,
            decoration: BoxDecoration(
              color: shifaGreen,
              borderRadius: BorderRadius.circular(22),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.network(
                    'https://images.unsplash.com/photo-1612349317150-e413f6a5b16d?w=900',
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: shifaGreen,
                      child: const Icon(
                        Icons.medical_services,
                        color: Colors.white,
                        size: 75,
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                        colors: [
                          shifaGreen.withOpacity(0.97),
                          shifaGreen.withOpacity(0.78),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 16,
                  top: 20,
                  bottom: 18,
                  width: 190,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'صحتك أولويتنا',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'احجز موعدك الطبي بسهولة مع الأطباء والمستشفيات',
                        style: TextStyle(color: Colors.white),
                      ),
                      const Spacer(),
                      FilledButton(
                        onPressed: widget.onBook,
                        style: FilledButton.styleFrom(
                          backgroundColor: shifaGold,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('احجز الآن'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'الأقسام الطبية',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                onPressed: widget.onSections,
                child: const Text('عرض الكل'),
              ),
            ],
          ),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 0.85,
            children: const [
              SectionIcon(Icons.favorite, 'القلب'),
              SectionIcon(Icons.child_care, 'الأطفال'),
              SectionIcon(Icons.visibility, 'العيون'),
              SectionIcon(Icons.healing, 'العظام'),
              SectionIcon(Icons.medical_services, 'الباطنية'),
              SectionIcon(Icons.psychology, 'الأعصاب'),
              SectionIcon(Icons.pregnant_woman, 'النساء'),
              SectionIcon(Icons.more_horiz, 'المزيد'),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'الأطباء المتاحون',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          if (loading)
            const Center(child: CircularProgressIndicator())
          else if (doctors.isEmpty)
            const Text('لا يوجد أطباء متاحون حالياً')
          else
            ...doctors.map(
              (doctor) => Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: shifaPale,
                    child: Icon(Icons.person, color: shifaGreen),
                  ),
                  title: Text('د. ${doctor['full_name']}'),
                  subtitle: Text('${doctor['specialty'] ?? 'طبيب'}'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: widget.onBook,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class SectionIcon extends StatelessWidget {
  final IconData icon;
  final String label;

  const SectionIcon(this.icon, this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 25,
          backgroundColor: shifaPale,
          child: Icon(icon, color: shifaGreen),
        ),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}

// =====================================================
// 5) صفحة الأقسام مع البحث
// =====================================================
class SectionsTab extends StatefulWidget {
  const SectionsTab({super.key});

  @override
  State<SectionsTab> createState() => _SectionsTabState();
}

class _SectionsTabState extends State<SectionsTab> {
  final TextEditingController _search = TextEditingController();

  final List<Map<String, dynamic>> _allSections = [
    {'name': 'القلب', 'icon': Icons.favorite},
    {'name': 'الأطفال', 'icon': Icons.child_care},
    {'name': 'العيون', 'icon': Icons.visibility},
    {'name': 'العظام', 'icon': Icons.healing},
    {'name': 'الباطنية', 'icon': Icons.medical_services},
    {'name': 'الأعصاب', 'icon': Icons.psychology},
    {'name': 'النساء والولادة', 'icon': Icons.pregnant_woman},
    {'name': 'الجلدية', 'icon': Icons.face},
    {'name': 'الأنف والأذن والحنجرة', 'icon': Icons.hearing},
    {'name': 'المسالك البولية', 'icon': Icons.water_drop},
    {'name': 'الأسنان', 'icon': Icons.mood},
    {'name': 'الطوارئ', 'icon': Icons.emergency},
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim();
    final filtered = _allSections
        .where((item) => (item['name'] as String).contains(query))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('الأقسام الطبية')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'ابحث عن القسم الطبي...',
                prefixIcon: Icon(Icons.search, color: shifaGreen),
                suffixIcon: Icon(Icons.tune),
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('لا توجد أقسام مطابقة للبحث'))
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.35,
                    ),
                    itemBuilder: (context, i) {
                      final item = filtered[i];
                      return Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => toast(
                            context,
                            'اختر هذا القسم عند إنشاء الحجز',
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircleAvatar(
                                radius: 27,
                                backgroundColor: shifaPale,
                                child: Icon(
                                  item['icon'] as IconData,
                                  size: 30,
                                  color: shifaGreen,
                                ),
                              ),
                              const SizedBox(height: 9),
                              Text(
                                item['name'] as String,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: shifaGreen,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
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
  }
}

// =====================================================
// 6) صور البطاقة من Supabase Storage
// =====================================================
class IdCardImages extends StatefulWidget {
  final String? frontPath;
  final String? backPath;

  const IdCardImages({super.key, this.frontPath, this.backPath});

  @override
  State<IdCardImages> createState() => _IdCardImagesState();
}

class _IdCardImagesState extends State<IdCardImages> {
  late Future<List<String?>> _imagesFuture;

  @override
  void initState() {
    super.initState();
    _imagesFuture = _loadImages();
  }

  @override
  void didUpdateWidget(covariant IdCardImages oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.frontPath != widget.frontPath ||
        oldWidget.backPath != widget.backPath) {
      _imagesFuture = _loadImages();
    }
  }

  Future<List<String?>> _loadImages() async {
    Future<String?> signedUrl(String? path) async {
      if (path == null || path.trim().isEmpty) return null;
      try {
        return await db.storage.from('id-cards').createSignedUrl(path, 3600);
      } catch (_) {
        return null;
      }
    }

    return Future.wait([
      signedUrl(widget.frontPath),
      signedUrl(widget.backPath),
    ]);
  }

  void showImage(String url, String title) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              InteractiveViewer(
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Padding(
                    padding: EdgeInsets.all(30),
                    child: Text('تعذر عرض الصورة'),
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إغلاق'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imageTile(String? url, String title) {
    return Expanded(
      child: InkWell(
        onTap: url == null ? null : () => showImage(url, title),
        child: Column(
          children: [
            Container(
              height: 105,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              clipBehavior: Clip.antiAlias,
              child: url == null
                  ? const Icon(Icons.image_not_supported, size: 32)
                  : Image.network(
                      url,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.broken_image, size: 35),
                    ),
            ),
            const SizedBox(height: 5),
            Text(url == null ? '$title غير متوفرة' : title),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if ((widget.frontPath == null || widget.frontPath!.isEmpty) &&
        (widget.backPath == null || widget.backPath!.isEmpty)) {
      return const Text(
        'لم يتم إرفاق صور البطاقة بهذا الحجز',
        style: TextStyle(color: Colors.orange),
      );
    }

    return FutureBuilder<List<String?>>(
      future: _imagesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(12),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (!snapshot.hasData) {
          return const Text('تعذر تحميل صور البطاقة');
        }
        final images = snapshot.data!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'صور البطاقة الشخصية',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _imageTile(images[0], 'الوجه الأمامي'),
                const SizedBox(width: 10),
                _imageTile(images[1], 'الوجه الخلفي'),
              ],
            ),
          ],
        );
      },
    );
  }
}

// =====================================================
// 7) حجوزاتي والدفع الافتراضي
// =====================================================
class BookingsTab extends StatefulWidget {
  final VoidCallback onBook;

  const BookingsTab({super.key, required this.onBook});

  @override
  BookingsTabState createState() => BookingsTabState();
}

class BookingsTabState extends State<BookingsTab> {
  late Future<Rows> _future = _load();
  String? _payingId;

  Future<Rows> _load() async {
    final user = db.auth.currentUser;
    if (user == null) return [];

    final result = await db
        .from('appointments')
        .select('*, hospitals(name_ar), clinics(name_ar), doctors(full_name)')
        .eq('patient_id', user.id)
        .order('appointment_date', ascending: false);

    return List<Map<String, dynamic>>.from(result);
  }

  Future<void> reload() async {
    final future = _load();
    if (mounted) setState(() => _future = future);
    await future;
  }

  Future<void> _cancel(String id) async {
    try {
      await db.rpc('cancel_appointment', params: {'p_id': id});
      await reload();
      if (mounted) toast(context, 'تم إلغاء الحجز');
    } catch (e) {
      if (mounted) toast(context, errText(e));
    }
  }

  Future<void> _virtualPay(String id) async {
    setState(() => _payingId = id);
    try {
      final result = await db.rpc(
        'confirm_virtual_payment',
        params: {'p_appointment': id},
      );
      if (!mounted) return;
      await reload();
      if (mounted) {
        toast(context, 'تم الدفع الافتراضي بنجاح. رقم العملية: $result');
      }
    } catch (e) {
      if (mounted) toast(context, errText(e));
    } finally {
      if (mounted) setState(() => _payingId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('حجوزاتي'),
        actions: [
          IconButton(onPressed: reload, icon: const Icon(Icons.refresh)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: shifaGreen,
        foregroundColor: Colors.white,
        onPressed: widget.onBook,
        icon: const Icon(Icons.add),
        label: const Text('حجز جديد'),
      ),
      body: FutureBuilder<Rows>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(errText(snapshot.error!)));
          }
          final list = snapshot.data ?? [];
          if (list.isEmpty) {
            return const Center(child: Text('لا توجد حجوزات بعد'));
          }

          return RefreshIndicator(
            onRefresh: reload,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: list.length,
              itemBuilder: (context, i) {
                final a = list[i];
                final id = a['id'].toString();
                final st = '${a['status']}';
                final payment = '${a['payment_status']}';
                final fee = num.tryParse('${a['fee_amount']}') ?? 0;
                final canCancel = st == 'pending' || st == 'approved';
                final canPay = fee > 0 &&
                    payment == 'pending' &&
                    (st == 'pending' || st == 'approved');

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${a['hospitals']?['name_ar'] ?? ''}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: shifaGreen,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${a['clinics']?['name_ar'] ?? ''} — '
                          'د. ${a['doctors']?['full_name'] ?? ''}',
                        ),
                        Text('التاريخ: ${a['appointment_date']}'),
                        Text('رقم الدور: ${a['queue_number'] ?? '-'}'),
                        Text('المريض: ${a['patient_name'] ?? '-'}'),
                        const SizedBox(height: 8),
                        Chip(label: Text(statusAr[st] ?? st)),
                        const Divider(),
                        IdCardImages(
                          frontPath: a['id_card_front_path']?.toString(),
                          backPath: a['id_card_back_path']?.toString(),
                        ),
                        const Divider(),
                        if (fee <= 0)
                          const Text(
                            'الحجز مجاني',
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        if (canPay) ...[
                          Text(
                            'رسوم الحجز: $fee ريال',
                            style: const TextStyle(
                              color: shifaGold,
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: shifaGreen,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: _payingId == id
                                  ? null
                                  : () => _virtualPay(id),
                              icon: const Icon(Icons.wallet),
                              label: Text(
                                _payingId == id
                                    ? 'جارٍ تأكيد الدفع...'
                                    : 'الدفع الافتراضي',
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'عملية تجريبية فقط، لا يتم خصم أموال حقيقية.',
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                        ],
                        if (payment == 'paid') ...[
                          const Row(
                            children: [
                              Icon(Icons.check_circle, color: Colors.green),
                              SizedBox(width: 6),
                              Text(
                                'تم الدفع الافتراضي',
                                style: TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'رقم العملية: ${a['payment_reference'] ?? ''}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                        if (payment == 'pending' && fee > 0 && !canPay)
                          const Text(
                            'الدفع غير متاح لهذه الحالة حالياً',
                            style: TextStyle(color: Colors.orange),
                          ),
                        if (st == 'rejected' && a['reject_reason'] != null)
                          Text('سبب الرفض: ${a['reject_reason']}'),
                        if (canCancel)
                          TextButton.icon(
                            onPressed: () => _cancel(id),
                            icon: const Icon(Icons.cancel_outlined),
                            label: const Text('إلغاء الحجز'),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// =====================================================
// 8) صفحة المستشفيات
// =====================================================
class HospitalsTab extends StatefulWidget {
  const HospitalsTab({super.key});

  @override
  State<HospitalsTab> createState() => _HospitalsTabState();
}

class _HospitalsTabState extends State<HospitalsTab> {
  late Future<Rows> _future = _load();

  Future<Rows> _load() async {
    final result = await db
        .from('hospitals')
        .select('id,name_ar,type,address,phone')
        .eq('is_active', true)
        .order('name_ar');
    return List<Map<String, dynamic>>.from(result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المستشفيات')),
      body: FutureBuilder<Rows>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(errText(snapshot.error!)));
          }
          final hospitals = snapshot.data ?? [];
          if (hospitals.isEmpty) {
            return const Center(child: Text('لا توجد مستشفيات حالياً'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: hospitals.length,
            itemBuilder: (context, i) {
              final hospital = hospitals[i];
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: shifaPale,
                    child: Icon(Icons.local_hospital, color: shifaGreen),
                  ),
                  title: Text('${hospital['name_ar']}'),
                  subtitle: Text(
                    '${hospital['type'] == 'private' ? 'خاص' : 'حكومي'}\n'
                    '${hospital['address'] ?? ''}',
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// =====================================================
// 9) صفحة حسابي
// =====================================================
class AccountTab extends StatelessWidget {
  const AccountTab({super.key});

  @override
  Widget build(BuildContext context) {
    final user = db.auth.currentUser;
    final name = user?.userMetadata?['full_name'] ?? 'مستخدم شفاء';

    return Scaffold(
      appBar: AppBar(title: const Text('حسابي')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const CircleAvatar(
            radius: 43,
            backgroundColor: shifaPale,
            child: Icon(Icons.person, color: shifaGreen, size: 48),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              '$name',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
          Center(
            child: Text(
              user?.email ?? '',
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          const SizedBox(height: 25),
          const ListTile(
            leading: Icon(Icons.person_outline, color: shifaGreen),
            title: Text('الملف الشخصي'),
          ),
          const ListTile(
            leading: Icon(Icons.receipt_long, color: shifaGreen),
            title: Text('عمليات الدفع الافتراضي'),
            subtitle: Text('يمكنك مراجعة أرقام العمليات من تفاصيل حجوزاتك'),
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('تسجيل الخروج'),
            onTap: () async => db.auth.signOut(),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// 10) الحجز على خطوتين
// =====================================================
class BookPage extends StatefulWidget {
  const BookPage({super.key});

  @override
  State<BookPage> createState() => _BookPageState();
}

class _BookPageState extends State<BookPage> {
  final GlobalKey<FormState> _formOne = GlobalKey<FormState>();
  final GlobalKey<FormState> _formTwo = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _residence = TextEditingController();
  final _reason = TextEditingController();
  final _diagnosis = TextEditingController();

  Rows _hospitals = [];
  Rows _clinics = [];
  Rows _doctors = [];

  String? _hospital;
  String? _clinic;
  String? _doctor;
  String? _hospitalType;

  DateTime? _date;
  String _case = 'normal';
  int _step = 0;

  XFile? _front;
  XFile? _back;
  bool _busy = false;
  bool _loadingHospitals = true;

  @override
  void initState() {
    super.initState();
    _loadHospitals();
  }

  Future<void> _loadHospitals() async {
    try {
      final result = await db
          .from('hospitals')
          .select('id,name_ar,type,booking_fee')
          .eq('is_active', true)
          .order('name_ar');
      if (mounted) {
        setState(() {
          _hospitals = List<Map<String, dynamic>>.from(result);
          _loadingHospitals = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingHospitals = false);
        toast(context, errText(e));
      }
    }
  }

  Future<void> _pickHospitalType(String? type) async {
    setState(() {
      _hospitalType = type;
      _hospital = null;
      _clinic = null;
      _doctor = null;
      _clinics = [];
      _doctors = [];
    });
  }

  Future<void> _pickHospital(String? id) async {
    setState(() {
      _hospital = id;
      _clinic = null;
      _doctor = null;
      _clinics = [];
      _doctors = [];
    });
    if (id == null) return;

    try {
      final result = await db
          .from('clinics')
          .select('id,name_ar')
          .eq('hospital_id', id)
          .eq('is_active', true);
      if (mounted) {
        setState(() => _clinics = List<Map<String, dynamic>>.from(result));
      }
    } catch (e) {
      if (mounted) toast(context, errText(e));
    }
  }

  Future<void> _pickClinic(String? id) async {
    setState(() {
      _clinic = id;
      _doctor = null;
      _doctors = [];
    });
    if (id == null) return;

    try {
      final result = await db
          .from('doctors')
          .select('id,full_name,specialty')
          .eq('clinic_id', id)
          .eq('is_active', true);
      if (mounted) {
        setState(() => _doctors = List<Map<String, dynamic>>.from(result));
      }
    } catch (e) {
      if (mounted) toast(context, errText(e));
    }
  }

  Future<void> _pickImage(bool front) async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 75,
        maxWidth: 1600,
      );
      if (file == null || !mounted) return;
      setState(() {
        if (front) {
          _front = file;
        } else {
          _back = file;
        }
      });
    } catch (e) {
      if (mounted) toast(context, errText(e));
    }
  }

  Future<String> _uploadIdImage(
    XFile file,
    String side,
    String uid,
    int timestamp,
  ) async {
    final extension = imageExtension(file);
    final path = '$uid/${timestamp}_$side.$extension';
    await db.storage.from('id-cards').uploadBinary(
          path,
          await file.readAsBytes(),
          fileOptions: FileOptions(
            contentType: imageMime(extension),
            upsert: false,
          ),
        );
    return path;
  }

  void _nextStep() {
    if (!_formOne.currentState!.validate()) return;
    if (_front == null || _back == null) {
      toast(context, 'اختر صورة البطاقة الأمامية والخلفية');
      return;
    }
    setState(() => _step = 1);
  }

  void _previousStep() {
    if (!_busy) setState(() => _step = 0);
  }

  Future<void> _submit() async {
    if (!_formTwo.currentState!.validate()) return;
    if (_hospitalType == null ||
        _hospital == null ||
        _clinic == null ||
        _doctor == null ||
        _date == null) {
      toast(
        context,
        'أكمل اختيار نوع المستشفى والمستشفى والقسم والطبيب والتاريخ',
      );
      return;
    }

    final user = db.auth.currentUser;
    if (user == null) {
      toast(context, 'انتهت جلسة الدخول. سجّل الدخول مرة أخرى');
      return;
    }

    setState(() => _busy = true);
    String? frontPath;
    String? backPath;

    try {
      final uid = user.id;
      final timestamp = DateTime.now().microsecondsSinceEpoch;

      frontPath = await _uploadIdImage(_front!, 'front', uid, timestamp);
      backPath = await _uploadIdImage(_back!, 'back', uid, timestamp);

      await db.rpc(
        'book_appointment',
        params: {
          'p_doctor': _doctor,
          'p_date': _date!.toIso8601String().substring(0, 10),
          'p_patient_name': _name.text.trim(),
          'p_phone': _phone.text.trim(),
          'p_residence': _residence.text.trim(),
          'p_case': _case,
          'p_reason': _reason.text.trim(),
          'p_diagnosis': _diagnosis.text.trim(),
          'p_id_front': frontPath,
          'p_id_back': backPath,
        },
      );

      if (!mounted) return;
      toast(context, 'تم إرسال طلب الحجز بنجاح');
      Navigator.pop(context, true);
    } catch (e) {
      try {
        final paths = <String>[
          if (frontPath != null) frontPath,
          if (backPath != null) backPath,
        ];
        if (paths.isNotEmpty) {
          await db.storage.from('id-cards').remove(paths);
        }
      } catch (_) {
        // نحتفظ برسالة الخطأ الأصلية.
      }
      if (mounted) toast(context, errText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  InputDecoration _dec(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: shifaGreen),
    );
  }

  Widget _stepHeader() {
    return Row(
      children: [
        _stepCircle(0, 'بيانات المريض'),
        Expanded(
          child: Container(
            height: 2,
            color: _step == 1 ? shifaGreen : Colors.grey.shade300,
          ),
        ),
        _stepCircle(1, 'تفاصيل الموعد'),
      ],
    );
  }

  Widget _stepCircle(int number, String label) {
    final active = _step == number;
    final completed = _step > number;
    return Column(
      children: [
        CircleAvatar(
          radius: 19,
          backgroundColor:
              active || completed ? shifaGreen : Colors.grey.shade300,
          child: Icon(
            completed
                ? Icons.check
                : (number == 0 ? Icons.person : Icons.event_note),
            color: Colors.white,
            size: 20,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: active ? shifaGreen : Colors.grey.shade700,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _imagePickerCard({required bool front, required XFile? file}) {
    final title = front ? 'الوجه الأمامي' : 'الوجه الخلفي';
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: _busy ? null : () => _pickImage(front),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(
              color: file == null ? Colors.grey.shade300 : shifaGreen,
              width: file == null ? 1 : 1.5,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Container(
                height: 105,
                width: double.infinity,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: shifaPale,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: file == null
                    ? const Icon(
                        Icons.add_a_photo_outlined,
                        color: shifaGreen,
                        size: 34,
                      )
                    : Image.file(
                        File(file.path),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.badge, size: 35),
                      ),
              ),
              const SizedBox(height: 8),
              Text(
                file == null ? 'إرفاق $title' : 'تم اختيار $title',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (file != null)
                const Icon(Icons.check_circle, color: Colors.green, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _residence.dispose();
    _reason.dispose();
    _diagnosis.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Map<String, dynamic>? hospitalData;
    for (final item in _hospitals) {
      if (item['id'].toString() == _hospital) {
        hospitalData = item;
        break;
      }
    }

    final isPrivate =
        hospitalData != null && hospitalData['type'] == 'private';
    final fee = hospitalData == null
        ? 0
        : num.tryParse('${hospitalData['booking_fee']}') ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('حجز موعد'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_step == 1) {
              _previousStep();
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
            child: _stepHeader(),
          ),
          Expanded(
            child: _step == 0
                ? _patientStep()
                : _appointmentStep(
                    hospitalData: hospitalData,
                    isPrivate: isPrivate,
                    fee: fee,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _patientStep() {
    return Form(
      key: _formOne,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        children: [
          const Text(
            'بيانات المريض',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: shifaGreen,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'أدخل بياناتك وارفق صور البطاقة الشخصية للمتابعة.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: _name,
            decoration: _dec('اسم المريض الكامل', Icons.person_outline),
            validator: (value) => (value ?? '').trim().isEmpty
                ? 'اكتب اسم المريض'
                : null,
          ),
          const SizedBox(height: 13),
          TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: _dec('رقم الهاتف', Icons.phone_outlined),
            validator: (value) => (value ?? '').trim().isEmpty
                ? 'اكتب رقم الهاتف'
                : null,
          ),
          const SizedBox(height: 13),
          TextFormField(
            controller: _residence,
            decoration: _dec('مكان السكن / المنطقة', Icons.location_on_outlined),
            validator: (value) => (value ?? '').trim().isEmpty
                ? 'اكتب مكان السكن'
                : null,
          ),
          const SizedBox(height: 20),
          const Text(
            'البطاقة الشخصية',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 5),
          const Text(
            'صوّر البطاقة بوضوح؛ يجب إرفاق الوجه الأمامي والخلفي.',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _imagePickerCard(front: true, file: _front),
              const SizedBox(width: 10),
              _imagePickerCard(front: false, file: _back),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: _nextStep,
              icon: const Icon(Icons.arrow_back),
              label: const Text('التالي: اختيار المستشفى'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _appointmentStep({
    required Map<String, dynamic>? hospitalData,
    required bool isPrivate,
    required num fee,
  }) {
    final filteredHospitals = _hospitalType == null
        ? <Map<String, dynamic>>[]
        : _hospitals.where((h) => h['type'] == _hospitalType).toList();

    return Form(
      key: _formTwo,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        children: [
          const Text(
            'تفاصيل الموعد الطبي',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: shifaGreen,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'اختر المستشفى والقسم والطبيب وحدد تفاصيل الزيارة.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 18),
          const Text('نوع المستشفى', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _typeChoice(
                  title: 'حكومي',
                  subtitle: 'الحجز مجاني',
                  icon: Icons.account_balance,
                  selected: _hospitalType == 'government',
                  onTap: _busy ? null : () => _pickHospitalType('government'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _typeChoice(
                  title: 'خاص',
                  subtitle: 'قد توجد رسوم',
                  icon: Icons.local_hospital,
                  selected: _hospitalType == 'private',
                  onTap: _busy ? null : () => _pickHospitalType('private'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_loadingHospitals)
            const Center(child: CircularProgressIndicator())
          else
            DropdownButtonFormField<String>(
              value: _hospital,
              isExpanded: true,
              decoration: _dec('اختر المستشفى', Icons.local_hospital_outlined),
              items: filteredHospitals.map((item) {
                return DropdownMenuItem<String>(
                  value: item['id'].toString(),
                  child: Text('${item['name_ar']}'),
                );
              }).toList(),
              onChanged: _busy || _hospitalType == null ? null : _pickHospital,
              validator: (value) => value == null ? 'اختر المستشفى' : null,
            ),
          if (_hospitalType != null &&
              filteredHospitals.isEmpty &&
              !_loadingHospitals)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'لا توجد مستشفيات مضافة من هذا النوع حالياً',
                style: TextStyle(color: Colors.orange),
              ),
            ),
          if (hospitalData != null)
            Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isPrivate ? const Color(0xFFFFF5E5) : shifaPale,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                isPrivate
                    ? 'رسوم الحجز: $fee ريال. الدفع المعروض تجريبي ولا يخصم أموالاً حقيقية.'
                    : 'الحجز مجاني في المستشفى الحكومي.',
                style: TextStyle(
                  color: isPrivate ? shifaGold : shifaGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          const SizedBox(height: 13),
          DropdownButtonFormField<String>(
            value: _clinic,
            isExpanded: true,
            decoration: _dec('القسم / العيادة', Icons.medical_services_outlined),
            items: _clinics.map((item) {
              return DropdownMenuItem<String>(
                value: item['id'].toString(),
                child: Text('${item['name_ar']}'),
              );
            }).toList(),
            onChanged: _busy || _hospital == null ? null : _pickClinic,
            validator: (value) => value == null ? 'اختر القسم' : null,
          ),
          const SizedBox(height: 13),
          DropdownButtonFormField<String>(
            value: _doctor,
            isExpanded: true,
            decoration: _dec('اختر الطبيب', Icons.person_search_outlined),
            items: _doctors.map((item) {
              return DropdownMenuItem<String>(
                value: item['id'].toString(),
                child: Text('د. ${item['full_name']}'),
              );
            }).toList(),
            onChanged: _busy || _clinic == null
                ? null
                : (value) => setState(() => _doctor = value),
            validator: (value) => value == null ? 'اختر الطبيب' : null,
          ),
          const SizedBox(height: 13),
          OutlinedButton.icon(
            icon: const Icon(Icons.calendar_month),
            label: Text(
              _date == null
                  ? 'اختر تاريخ الزيارة'
                  : 'تاريخ الزيارة: ${_date!.toIso8601String().substring(0, 10)}',
            ),
            onPressed: _busy
                ? null
                : () async {
                    final now = DateTime.now();
                    final selected = await showDatePicker(
                      context: context,
                      initialDate: now,
                      firstDate: DateTime(now.year, now.month, now.day),
                      lastDate: now.add(const Duration(days: 60)),
                    );
                    if (selected != null && mounted) {
                      setState(() => _date = selected);
                    }
                  },
          ),
          const SizedBox(height: 13),
          const Text('نوع الحالة', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'normal', label: Text('حالة عادية')),
              ButtonSegment(value: 'chronic', label: Text('مرض مزمن (أولوية)')),
            ],
            selected: {_case},
            onSelectionChanged: _busy
                ? null
                : (selection) => setState(() => _case = selection.first),
          ),
          const SizedBox(height: 13),
          TextFormField(
            controller: _reason,
            maxLines: 2,
            decoration: _dec('سبب الزيارة', Icons.edit_note),
          ),
          const SizedBox(height: 13),
          TextFormField(
            controller: _diagnosis,
            maxLines: 2,
            decoration: _dec(
              'التشخيص المبدئي (إن وجد)',
              Icons.health_and_safety_outlined,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : _previousStep,
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('السابق'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    foregroundColor: shifaGreen,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: _busy ? null : _submit,
                  icon: _busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send),
                  label: Text(_busy ? 'جارٍ إرسال الطلب...' : 'إرسال طلب الحجز'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    backgroundColor: shifaGreen,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _typeChoice({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool selected,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? shifaPale : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? shifaGreen : Colors.grey.shade300,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: shifaGreen, size: 28),
            const SizedBox(height: 6),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: shifaGreen,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
