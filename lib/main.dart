import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supaUrl = 'https://hzzqcwijjcakzsqobnva.supabase.co';
const supaKey = 'sb_publishable_9Tvtu5UKqeK94DI4BnNOJg_TS3hqR7x';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supaUrl, anonKey: supaKey);
  runApp(const ShifaApp());
}

final db = Supabase.instance.client;

void toast(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

String errText(Object e) {
  if (e is AuthException) return e.message;
  if (e is PostgrestException) return e.message;
  return e.toString();
}

typedef Rows = List<Map<String, dynamic>>;

class ShifaApp extends StatelessWidget {
  const ShifaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'شفاء',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: const Color(0xFF0E8F8F), useMaterial3: true),
        builder: (c, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
        home: StreamBuilder<AuthState>(
          stream: db.auth.onAuthStateChange,
          builder: (c, s) => db.auth.currentSession == null ? const AuthPage() : const HomePage(),
        ),
      );
}

// ---------------- تسجيل الدخول / إنشاء حساب ----------------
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
  bool _register = false, _busy = false;

  Future<void> _go() async {
    if (_register && (_name.text.trim().isEmpty || _phone.text.trim().isEmpty)) {
      toast(context, 'اكتب الاسم ورقم الجوال');
      return;
    }
    setState(() => _busy = true);
    try {
      if (_register) {
        final r = await db.auth.signUp(
            email: _email.text.trim(), password: _pass.text, data: {'full_name': _name.text.trim()});
        if (r.session != null) {
          await db.from('profiles').update({
            'full_name': _name.text.trim(),
            'phone': _phone.text.trim(),
          }).eq('id', r.user!.id);
        } else if (mounted) {
          toast(context, 'تحقق من بريدك لتأكيد الحساب ثم سجّل الدخول');
        }
      } else {
        await db.auth.signInWithPassword(email: _email.text.trim(), password: _pass.text);
      }
    } catch (e) {
      if (mounted) toast(context, errText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              const Icon(Icons.local_hospital, size: 72, color: Color(0xFF0E8F8F)),
              const Text('منصة شفاء', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              if (_register) ...[
                TextField(controller: _name, decoration: const InputDecoration(labelText: 'الاسم الكامل', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                TextField(controller: _phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الجوال', border: OutlineInputBorder())),
                const SizedBox(height: 12),
              ],
              TextField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'الإيميل', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: _pass, obscureText: true, decoration: const InputDecoration(labelText: 'كلمة المرور', border: OutlineInputBorder())),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: _busy ? null : _go,
                  child: Text(_busy ? '...' : (_register ? 'إنشاء حساب' : 'دخول')),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _register = !_register),
                child: Text(_register ? 'لدي حساب، تسجيل الدخول' : 'مريض جديد؟ أنشئ حساباً'),
              ),
            ]),
          ),
        ),
      );
}

// ---------------- حجوزاتي ----------------
const statusAr = {
  'pending': 'بانتظار موافقة المستشفى',
  'approved': 'تمت الموافقة، يرجى الحضور',
  'rejected': 'مرفوض',
  'cancelled': 'ملغي',
  'attended': 'تمت المعاينة',
  'no_show': 'لم يتم الحضور',
};

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<Rows> _f = _load();

  Future<Rows> _load() async {
    final r = await db
        .from('appointments')
        .select('*, hospitals(name_ar), clinics(name_ar), doctors(full_name)')
        .order('appointment_date', ascending: false);
    return Rows.from(r);
  }

  void _reload() => setState(() {
        _f = _load();
      });

  Future<void> _cancel(String id) async {
    try {
      await db.rpc('cancel_appointment', params: {'p_id': id});
      _reload();
    } catch (e) {
      if (mounted) toast(context, errText(e));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('حجوزاتي'),
          actions: [IconButton(icon: const Icon(Icons.logout), onPressed: () => db.auth.signOut())],
        ),
        floatingActionButton: FloatingActionButton.extended(
          icon: const Icon(Icons.add),
          label: const Text('حجز جديد'),
          onPressed: () async {
            final ok = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const BookPage()));
            if (ok == true) _reload();
          },
        ),
        body: FutureBuilder<Rows>(
          future: _f,
          builder: (c, s) {
            if (s.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
            if (s.hasError) return Center(child: Text(errText(s.error!)));
            final list = s.data!;
            if (list.isEmpty) return const Center(child: Text('لا توجد حجوزات بعد'));
            return RefreshIndicator(
              onRefresh: () async => _reload(),
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: list.length,
                itemBuilder: (c, i) {
                  final a = list[i];
                  final st = a['status'] as String;
                  final canCancel = st == 'pending' || st == 'approved';
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${a['hospitals']?['name_ar'] ?? ''}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text('${a['clinics']?['name_ar'] ?? ''} — د. ${a['doctors']?['full_name'] ?? ''}'),
                        Text('التاريخ: ${a['appointment_date']}   |   رقمك: ${a['queue_number']}'),
                        Text('المريض: ${a['patient_name']}${a['case_type'] == 'chronic' ? '  (حالة مزمنة)' : ''}'),
                        const SizedBox(height: 6),
                        Chip(label: Text(statusAr[st] ?? st)),
                        if (a['payment_status'] == 'pending')
                          Text('رسوم الحجز ${a['fee_amount']} ريال بانتظار الدفع', style: const TextStyle(color: Colors.orange)),
                        if (st == 'rejected' && a['reject_reason'] != null) Text('السبب: ${a['reject_reason']}'),
                        if (canCancel)
                          TextButton.icon(
                            icon: const Icon(Icons.cancel_outlined),
                            label: const Text('إلغاء الحجز'),
                            onPressed: () => _cancel(a['id'] as String),
                          ),
                      ]),
                    ),
                  );
                },
              ),
            );
          },
        ),
      );
}

// ---------------- حجز جديد ----------------
class BookPage extends StatefulWidget {
  const BookPage({super.key});
  @override
  State<BookPage> createState() => _BookPageState();
}

class _BookPageState extends State<BookPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _residence = TextEditingController();
  final _reason = TextEditingController();
  final _diagnosis = TextEditingController();
  Rows _hospitals = [], _clinics = [], _doctors = [];
  String? _hospital, _clinic, _doctor;
  DateTime? _date;
  String _case = 'normal';
  XFile? _front, _back;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadHospitals();
  }

  Future<void> _loadHospitals() async {
    try {
      final r = await db.from('hospitals').select('id,name_ar,type,booking_fee').eq('is_active', true).order('name_ar');
      if (mounted) setState(() => _hospitals = Rows.from(r));
    } catch (e) {
      if (mounted) toast(context, errText(e));
    }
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
    final r = await db.from('clinics').select('id,name_ar').eq('hospital_id', id).eq('is_active', true);
    if (mounted) setState(() => _clinics = Rows.from(r));
  }

  Future<void> _pickClinic(String? id) async {
    setState(() {
      _clinic = id;
      _doctor = null;
      _doctors = [];
    });
    if (id == null) return;
    final r = await db.from('doctors').select('id,full_name,specialty').eq('clinic_id', id).eq('is_active', true);
    if (mounted) setState(() => _doctors = Rows.from(r));
  }

  Future<void> _pickImage(bool front) async {
    final f = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 70, maxWidth: 1600);
    if (f == null) return;
    setState(() => front ? _front = f : _back = f);
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (_doctor == null || _date == null) {
      toast(context, 'اختر المستشفى والعيادة والطبيب والتاريخ');
      return;
    }
    if (_front == null || _back == null) {
      toast(context, 'ارفع صورتي البطاقة (الأمامية والخلفية)');
      return;
    }
    setState(() => _busy = true);
    try {
      final uid = db.auth.currentUser!.id;
      final ts = DateTime.now().millisecondsSinceEpoch;
      final fp = '$uid/${ts}_front.jpg';
      final bp = '$uid/${ts}_back.jpg';
      const opt = FileOptions(contentType: 'image/jpeg');
      await db.storage.from('id-cards').uploadBinary(fp, await _front!.readAsBytes(), fileOptions: opt);
      await db.storage.from('id-cards').uploadBinary(bp, await _back!.readAsBytes(), fileOptions: opt);
      await db.rpc('book_appointment', params: {
        'p_doctor': _doctor,
        'p_date': _date!.toIso8601String().substring(0, 10),
        'p_patient_name': _name.text.trim(),
        'p_phone': _phone.text.trim(),
        'p_residence': _residence.text.trim(),
        'p_case': _case,
        'p_reason': _reason.text.trim(),
        'p_diagnosis': _diagnosis.text.trim(),
        'p_id_front': fp,
        'p_id_back': bp,
      });
      if (!mounted) return;
      toast(context, 'تم إرسال طلب الحجز بنجاح');
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) toast(context, errText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _gap() => const SizedBox(height: 12);

  InputDecoration _dec(String l) => InputDecoration(labelText: l, border: const OutlineInputBorder());

  @override
  Widget build(BuildContext context) {
    final h = _hospital == null ? null : _hospitals.firstWhere((x) => x['id'] == _hospital);
    final isPrivate = h != null && h['type'] == 'private';
    return Scaffold(
      appBar: AppBar(title: const Text('حجز موعد')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          DropdownButtonFormField<String>(
            value: _hospital,
            decoration: _dec('المستشفى'),
            items: _hospitals
                .map((x) => DropdownMenuItem<String>(
                    value: x['id'] as String,
                    child: Text('${x['name_ar']} (${x['type'] == 'private' ? 'خاص' : 'حكومي'})')))
                .toList(),
            onChanged: _pickHospital,
          ),
          if (h != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                isPrivate ? 'رسوم الحجز: ${h['booking_fee']} ريال تُدفع عبر المحفظة الإلكترونية' : 'الحجز مجاني في المستشفى الحكومي',
                style: TextStyle(color: isPrivate ? Colors.orange.shade800 : Colors.green.shade700),
              ),
            ),
          _gap(),
          DropdownButtonFormField<String>(
            value: _clinic,
            decoration: _dec('العيادة'),
            items: _clinics.map((x) => DropdownMenuItem<String>(value: x['id'] as String, child: Text('${x['name_ar']}'))).toList(),
            onChanged: _pickClinic,
          ),
          _gap(),
          DropdownButtonFormField<String>(
            value: _doctor,
            decoration: _dec('الطبيب'),
            items: _doctors
                .map((x) => DropdownMenuItem<String>(value: x['id'] as String, child: Text('د. ${x['full_name']}')))
                .toList(),
            onChanged: (v) => setState(() => _doctor = v),
          ),
          _gap(),
          OutlinedButton.icon(
            icon: const Icon(Icons.calendar_month),
            label: Text(_date == null ? 'اختر تاريخ الزيارة' : _date!.toIso8601String().substring(0, 10)),
            onPressed: () async {
              final now = DateTime.now();
              final d = await showDatePicker(
                  context: context, initialDate: now, firstDate: now, lastDate: now.add(const Duration(days: 60)));
              if (d != null) setState(() => _date = d);
            },
          ),
          _gap(),
          TextFormField(controller: _name, decoration: _dec('اسم المريض'), validator: (v) => (v ?? '').trim().isEmpty ? 'مطلوب' : null),
          _gap(),
          TextFormField(controller: _phone, keyboardType: TextInputType.phone, decoration: _dec('رقم الجوال'), validator: (v) => (v ?? '').trim().isEmpty ? 'مطلوب' : null),
          _gap(),
          TextFormField(controller: _residence, decoration: _dec('اسم السكن أو موقع المريض'), validator: (v) => (v ?? '').trim().isEmpty ? 'مطلوب' : null),
          _gap(),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'normal', label: Text('حالة عادية')),
              ButtonSegment(value: 'chronic', label: Text('مرض مزمن (أولوية)')),
            ],
            selected: {_case},
            onSelectionChanged: (s) => setState(() => _case = s.first),
          ),
          _gap(),
          TextFormField(controller: _reason, maxLines: 2, decoration: _dec('سبب الزيارة')),
          _gap(),
          TextFormField(controller: _diagnosis, maxLines: 2, decoration: _dec('التشخيص المبدئي')),
          _gap(),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: Icon(_front == null ? Icons.badge_outlined : Icons.check_circle, color: _front == null ? null : Colors.green),
                label: const Text('البطاقة (أمام)'),
                onPressed: () => _pickImage(true),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                icon: Icon(_back == null ? Icons.badge_outlined : Icons.check_circle, color: _back == null ? null : Colors.green),
                label: const Text('البطاقة (خلف)'),
                onPressed: () => _pickImage(false),
              ),
            ),
          ]),
          const SizedBox(height: 20),
          SizedBox(
            height: 50,
            child: FilledButton(onPressed: _busy ? null : _submit, child: Text(_busy ? 'جارٍ الإرسال...' : 'إرسال طلب الحجز')),
          ),
        ]),
      ),
    );
  }
}
