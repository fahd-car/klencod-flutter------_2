import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const YemeniWallets());
}

class YemeniWallets extends StatelessWidget {
  const YemeniWallets({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'المحافظ اليمنية',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF087E78),
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  bool isArabic = true;
  bool isLoading = true;
  int selectedIndex = 0;

  late SharedPreferences prefs;

  List<Map<String, dynamic>> wallets = [];

  final List<Map<String, dynamic>> defaultWallets = [
    {
      'name': 'جيب',
      'balance': 0.0,
      'icon': Icons.account_balance_wallet.codePoint,
    },
    {
      'name': 'جوالي',
      'balance': 0.0,
      'icon': Icons.wallet.codePoint,
    },
    {
      'name': 'محفظتي',
      'balance': 0.0,
      'icon': Icons.account_balance.codePoint,
    },
    {
      'name': 'كاك بنك',
      'balance': 0.0,
      'icon': Icons.business.codePoint,
    },
  ];

  String text(String ar, String en) {
    return isArabic ? ar : en;
  }

  double get totalBalance {
    return wallets.fold(
      0.0,
      (sum, wallet) =>
          sum + (wallet['balance'] as num).toDouble(),
    );
  }

  @override
  void initState() {
    super.initState();
    initializeDatabase();
  }

  // تهيئة قاعدة البيانات

  Future<void> initializeDatabase() async {

    prefs = await SharedPreferences.getInstance();

    final savedWallets = prefs.getString('wallets_data');

    if (savedWallets != null) {

      final List decoded = jsonDecode(savedWallets);

      wallets = decoded.map((item) {

        return Map<String, dynamic>.from(item);

      }).toList();

    } else {

      wallets = defaultWallets
          .map((wallet) => Map<String, dynamic>.from(wallet))
          .toList();

      await saveWallets();
    }

    isArabic = prefs.getBool('app_language_ar') ?? true;

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  // حفظ المحافظ

  Future<void> saveWallets() async {

    await prefs.setString(
      'wallets_data',
      jsonEncode(wallets),
    );

  }

  // حفظ اللغة

  Future<void> saveLanguage() async {

    await prefs.setBool(
      'app_language_ar',
      isArabic,
    );

  }

  @override
  Widget build(BuildContext context) {

    return Directionality(

      textDirection:
          isArabic ? TextDirection.rtl : TextDirection.ltr,

      child: Scaffold(

        backgroundColor: const Color(0xFFF4F7F8),

        appBar: AppBar(

          backgroundColor: const Color(0xFF087E78),
          foregroundColor: Colors.white,

          title: Text(
            text('المحافظ اليمنية', 'Yemeni Wallets'),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          actions: [

            IconButton(
              icon: const Icon(Icons.language),

              onPressed: () async {

                setState(() {
                  isArabic = !isArabic;
                });

                await saveLanguage();

              },
            ),

            IconButton(
              icon: const Icon(Icons.notifications_none),
              onPressed: () {
                showMessage(
                  text('لا توجد إشعارات', 'No notifications'),
                );
              },
            ),

          ],
        ),

        body: isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : selectedIndex == 0
                ? homePage()
                : selectedIndex == 1
                    ? walletsPage()
                    : selectedIndex == 2
                        ? historyPage()
                        : accountPage(),

        floatingActionButton: !isLoading &&
                (selectedIndex == 0 || selectedIndex == 1)
            ? FloatingActionButton.extended(

                backgroundColor: const Color(0xFF087E78),
                foregroundColor: Colors.white,

                onPressed: addWallet,

                icon: const Icon(Icons.add),

                label: Text(
                  text('إضافة محفظة', 'Add Wallet'),
                ),

              )
            : null,

        bottomNavigationBar: NavigationBar(

          selectedIndex: selectedIndex,

          onDestinationSelected: (index) {

            setState(() {
              selectedIndex = index;
            });

          },

          destinations: [

            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              label: text('الرئيسية', 'Home'),
            ),

            NavigationDestination(
              icon: const Icon(Icons.account_balance_wallet_outlined),
              label: text('محافظي', 'Wallets'),
            ),

            NavigationDestination(
              icon: const Icon(Icons.history),
              label: text('العمليات', 'History'),
            ),

            NavigationDestination(
              icon: const Icon(Icons.person_outline),
              label: text('حسابي', 'Account'),
            ),

          ],
        ),
      ),
    );
  }

  // الصفحة الرئيسية

  Widget homePage() {

    return ListView(

      padding: const EdgeInsets.all(16),

      children: [

        balanceCard(),

        const SizedBox(height: 25),

        Text(
          text('محافظي', 'My Wallets'),
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 15),

        ...wallets.map(walletCard),

        const SizedBox(height: 15),

        noticeCard(),

      ],
    );
  }

  // إجمالي الأرصدة

  Widget balanceCard() {

    return Container(

      padding: const EdgeInsets.all(22),

      decoration: BoxDecoration(

        gradient: const LinearGradient(
          colors: [
            Color(0xFF087E78),
            Color(0xFF123D52),
          ],
        ),

        borderRadius: BorderRadius.circular(22),

      ),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          Text(
            text('إجمالي أرصدتك', 'Total Balance'),
            style: const TextStyle(
              color: Colors.white70,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            '${totalBalance.toStringAsFixed(0)} '
            '${text('ريال يمني', 'YER')}',

            style: const TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            text(
              'الأرصدة المدخلة يدوياً',
              'Manually entered balances',
            ),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),

        ],
      ),
    );
  }

  // بطاقة المحفظة

  Widget walletCard(Map<String, dynamic> wallet) {

    return Card(

      elevation: 0,

      margin: const EdgeInsets.only(bottom: 12),

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
      ),

      child: ListTile(

        contentPadding: const EdgeInsets.all(12),

        leading: CircleAvatar(

          backgroundColor: const Color(0xFFE0F1EF),

          child: Icon(
            IconData(
              wallet['icon'] as int,
              fontFamily: 'MaterialIcons',
            ),
            color: const Color(0xFF087E78),
          ),
        ),

        title: Text(
          wallet['name'],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Text(
          '${(wallet['balance'] as num).toStringAsFixed(0)} '
          '${text('ريال', 'YER')}',
        ),

        trailing: PopupMenuButton<String>(

          onSelected: (value) {

            if (value == 'edit') {
              editBalance(wallet);
            }

            if (value == 'delete') {
              deleteWallet(wallet);
            }

          },

          itemBuilder: (context) => [

            PopupMenuItem(
              value: 'edit',
              child: Text(
                text('تعديل الرصيد', 'Edit Balance'),
              ),
            ),

            PopupMenuItem(
              value: 'delete',
              child: Text(
                text('حذف المحفظة', 'Delete Wallet'),
              ),
            ),

          ],
        ),
      ),
    );
  }

  // صفحة المحافظ

  Widget walletsPage() {

    return ListView(

      padding: const EdgeInsets.all(16),

      children: [

        Text(
          text('إدارة المحافظ', 'Wallet Management'),
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 20),

        ...wallets.map(walletCard),

      ],
    );
  }

  // العمليات

  Widget historyPage() {

    return Center(

      child: Column(

        mainAxisAlignment: MainAxisAlignment.center,

        children: [

          const Icon(
            Icons.history,
            size: 65,
            color: Color(0xFF087E78),
          ),

          const SizedBox(height: 15),

          Text(
            text(
              'لا توجد عمليات مسجلة',
              'No transactions recorded',
            ),
          ),

        ],
      ),
    );
  }

  // الحساب

  Widget accountPage() {

    return ListView(

      padding: const EdgeInsets.all(16),

      children: [

        const CircleAvatar(
          radius: 45,
          child: Icon(Icons.person, size: 45),
        ),

        const SizedBox(height: 20),

        Center(
          child: Text(
            text('حساب المستخدم', 'User Account'),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(height: 20),

        ListTile(
          leading: const Icon(Icons.language),
          title: Text(text('لغة التطبيق', 'App Language')),
          onTap: () async {

            setState(() {
              isArabic = !isArabic;
            });

            await saveLanguage();

          },
        ),

        ListTile(
          leading: const Icon(Icons.info_outline),
          title: Text(text('حول التطبيق', 'About App')),
          subtitle: const Text('Yemeni Wallets v0.3'),
        ),

      ],
    );
  }

  // إضافة محفظة

  Future<void> addWallet() async {

    final controller = TextEditingController();

    await showDialog(

      context: context,

      builder: (context) {

        return AlertDialog(

          title: Text(
            text('إضافة محفظة جديدة', 'Add New Wallet'),
          ),

          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: text('اسم المحفظة', 'Wallet Name'),
              border: const OutlineInputBorder(),
            ),
          ),

          actions: [

            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(text('إلغاء', 'Cancel')),
            ),

            FilledButton(

              onPressed: () async {

                final name = controller.text.trim();

                if (name.isEmpty) return;

                final exists = wallets.any(
                  (wallet) =>
                      (wallet['name'] as String).toLowerCase() ==
                      name.toLowerCase(),
                );

                if (exists) {

                  showMessage(
                    text('المحفظة موجودة بالفعل',
                        'Wallet already exists'),
                  );

                  return;
                }

                setState(() {

                  wallets.add({
                    'name': name,
                    'balance': 0.0,
                    'icon': Icons.account_balance_wallet.codePoint,
                  });

                });

                await saveWallets();

                if (!mounted) return;

                Navigator.pop(context);

                showMessage(
                  text('تمت إضافة المحفظة',
                      'Wallet added successfully'),
                );

              },

              child: Text(text('إضافة', 'Add')),

            ),

          ],
        );
      },
    );

    controller.dispose();
  }

  // تعديل الرصيد

  Future<void> editBalance(Map<String, dynamic> wallet) async {

    final controller = TextEditingController(
      text: wallet['balance'].toString(),
    );

    await showDialog(

      context: context,

      builder: (context) {

        return AlertDialog(

          title: Text(
            text(
              'تعديل رصيد ${wallet['name']}',
              'Edit ${wallet['name']} Balance',
            ),
          ),

          content: TextField(

            controller: controller,

            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),

            decoration: InputDecoration(
              labelText: text(
                'الرصيد بالريال اليمني',
                'Balance in YER',
              ),
              border: const OutlineInputBorder(),
            ),
          ),

          actions: [

            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(text('إلغاء', 'Cancel')),
            ),

            FilledButton(

              onPressed: () async {

                final value =
                    double.tryParse(controller.text.trim());

                if (value == null || !value.isFinite || value < 0) {

                  showMessage(
                    text('أدخل رصيداً صحيحاً',
                        'Enter a valid balance'),
                  );

                  return;
                }

                setState(() {
                  wallet['balance'] = value;
                });

                await saveWallets();

                if (!mounted) return;

                Navigator.pop(context);

                showMessage(
                  text('تم حفظ الرصيد',
                      'Balance saved'),
                );

              },

              child: Text(text('حفظ', 'Save')),

            ),

          ],
        );
      },
    );

    controller.dispose();
  }

  // حذف محفظة

  Future<void> deleteWallet(Map<String, dynamic> wallet) async {

    final confirm = await showDialog<bool>(

      context: context,

      builder: (context) {

        return AlertDialog(

          title: Text(
            text('حذف المحفظة', 'Delete Wallet'),
          ),

          content: Text(
            text(
              'هل تريد حذف ${wallet['name']}؟',
              'Delete ${wallet['name']}?',
            ),
          ),

          actions: [

            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(text('إلغاء', 'Cancel')),
            ),

            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),

              onPressed: () => Navigator.pop(context, true),

              child: Text(text('حذف', 'Delete')),

            ),

          ],
        );
      },
    );

    if (confirm == true) {

      setState(() {
        wallets.remove(wallet);
      });

      await saveWallets();

      showMessage(
        text('تم حذف المحفظة',
            'Wallet deleted'),
      );

    }
  }

  // تنبيه

  Widget noticeCard() {

    return Container(

      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: const Color(0xFFFFF3DC),
        borderRadius: BorderRadius.circular(15),
      ),

      child: Text(
        text(
          'تنبيه: الأرصدة مدخلة يدوياً وليست أرصدة مباشرة من شركات المحافظ.',
          'Notice: Balances are manually entered, not live wallet balances.',
        ),
      ),
    );
  }

  // رسائل

  void showMessage(String message) {

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );

  }
}