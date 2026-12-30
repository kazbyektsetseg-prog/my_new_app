import 'dart:math';
import 'package:flutter/material.dart';

const green = Color(0xFF008F70);
const soft = Color(0xFFF1F2F2);

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Спорт дэлгүүр',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: green, primary: green),
          scaffoldBackgroundColor: Colors.white,
        ),
        home: const LoginPage(),
      );
}

class Product {
  final String name, category, emoji, tags;
  final int price;
  const Product(this.name, this.category, this.emoji, this.price, this.tags);
}

const products = [
  Product('Хөлс шингээгч майк', 'Фитнесс', '🎽', 59000, 'Агааржилттай'),
  Product('Гүйлтийн пүүз', 'Гутал', '👟', 189000, 'Хөнгөн, уян'),
  Product('Өргөлтийн бээлий', 'Фитнесс', '🧤', 45000, 'Гулсдаггүй'),
  Product('Сагсны бөмбөг', 'Сагс', '🏀', 75000, 'Дотор, гадна'),
  Product('Иогийн дэвсгэр', 'Иог', '🧘', 52000, 'Зөөлөн'),
  Product('Уулын дугуй', 'Гадаа', '🚲', 890000, '21 араатай'),
  Product('Спорт шорт', 'Фитнесс', '🩳', 39000, 'Сунадаг'),
  Product('Малгай', 'Гадаа', '🧢', 25000, 'Нарнаас хамгаална'),
];

const categories = {
  'Бүгд': '🛍️',
  'Сагс': '🏀',
  'Гутал': '👟',
  'Фитнесс': '🏋️',
  'Иог': '🧘',
  'Гадаа': '🚲',
};

String money(int v) =>
    '${v.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',')}₮';

Widget bigButton(String text, VoidCallback? onTap) => SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(onPressed: onTap, child: Text(text, style: const TextStyle(fontSize: 16))),
    );

Widget line(String a, String b, {bool bold = false}) {
  final style = TextStyle(fontSize: 15, fontWeight: bold ? FontWeight.bold : FontWeight.normal);
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(children: [
      Text(a, style: style),
      const SizedBox(width: 12),
      Expanded(child: Text(b, style: style, textAlign: TextAlign.right)),
    ]),
  );
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final name = TextEditingController();
  String? error;

  void login() {
    final n = name.text.trim();
    if (n.isEmpty) {
      setState(() => error = 'Нэрээ бичнэ үү');
      return;
    }
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ShopPage(user: n)));
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(children: [
                const Text('🛍️', style: TextStyle(fontSize: 72)),
                const Text('Спорт дэлгүүр', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 28),
                TextField(
                  controller: name,
                  onSubmitted: (_) => login(),
                  decoration: InputDecoration(
                    labelText: 'Таны нэр',
                    errorText: error,
                    prefixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
                const SizedBox(height: 16),
                bigButton('Нэвтрэх', login),
              ]),
            ),
          ),
        ),
      );
}


class ShopPage extends StatefulWidget {
  final String user;
  const ShopPage({super.key, required this.user});
  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  int tab = 0;
  String category = 'Бүгд', query = '';
  final Map<Product, int> cart = {};

  int get count => cart.values.fold(0, (a, b) => a + b);
  int get total => cart.entries.fold(0, (s, e) => s + e.key.price * e.value);

  void change(Product p, int d) => setState(() {
        final n = (cart[p] ?? 0) + d;
        n <= 0 ? cart.remove(p) : cart[p] = n;
      });

  Future<void> checkout() async {
    final paid = await Navigator.push<bool>(
        context, MaterialPageRoute(builder: (_) => PaymentPage(amount: total)));
    if (paid != true || !mounted) return;
    final items = Map<Product, int>.of(cart);
    final sum = total;
    setState(() {
      cart.clear();
      tab = 0;
    });
    Navigator.push(context, MaterialPageRoute(builder: (_) => OrderPage(items: items, total: sum)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(child: [home(), cartView(), profile()][tab]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: [
            const NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Нүүр'),
            NavigationDestination(
              icon: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  child: const Icon(Icons.shopping_cart_outlined)),
              label: 'Сагс',
            ),
            const NavigationDestination(icon: Icon(Icons.person_outline), label: 'Профайл'),
          ],
        ),
      );

  Widget home() {
    final list = products
        .where((p) =>
            (category == 'Бүгд' || p.category == category) &&
            p.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('Сайн уу, ${widget.user} 👋',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 14),
      TextFormField(
        initialValue: query,
        onChanged: (v) => setState(() => query = v),
        decoration: InputDecoration(
          hintText: 'Бараа хайх',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: soft,
          border: OutlineInputBorder(
              borderSide: BorderSide.none, borderRadius: BorderRadius.circular(30)),
        ),
      ),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(color: green, borderRadius: BorderRadius.circular(20)),
        child: const Text('Шинэ түвшинд гар 💪\nШилдэг спорт хэрэгслүүд',
            style: TextStyle(color: Colors.white, fontSize: 19, height: 1.5)),
      ),
      const SizedBox(height: 16),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          for (final c in categories.entries)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text('${c.value} ${c.key}'),
                selected: category == c.key,
                onSelected: (_) => setState(() => category = c.key),
              ),
            ),
        ]),
      ),
      const SizedBox(height: 14),
      if (list.isEmpty) const Center(child: Text('Бараа олдсонгүй')),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: list.length,
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220, mainAxisExtent: 260, crossAxisSpacing: 12, mainAxisSpacing: 12),
        itemBuilder: (_, i) {
          final p = list[i];
          return Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                border: Border.all(color: soft, width: 2),
                borderRadius: BorderRadius.circular(18)),
            child: Column(children: [
              Expanded(child: Center(child: Text(p.emoji, style: const TextStyle(fontSize: 70)))),
              Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(money(p.price), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              Text(p.tags, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                    onPressed: () => change(p, 1), child: const Text('Сагслах')),
              ),
            ]),
          );
        },
      ),
    ]);
  }

  Widget cartView() {
    if (cart.isEmpty) {
      return const Center(child: Text('Сагс хоосон байна.\nНүүр хуудаснаас бараа нэмээрэй.', textAlign: TextAlign.center));
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        const Text('Миний сагс', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        Expanded(
          child: ListView(children: [
            for (final e in cart.entries)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Text(e.key.emoji, style: const TextStyle(fontSize: 34)),
                title: Text(e.key.name),
                subtitle: Text(money(e.key.price)),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(onPressed: () => change(e.key, -1), icon: const Icon(Icons.remove_circle_outline)),
                  Text('${e.value}'),
                  IconButton(onPressed: () => change(e.key, 1), icon: const Icon(Icons.add_circle_outline)),
                ]),
              ),
          ]),
        ),
        line('Нийт дүн', money(total), bold: true),
        bigButton('Төлбөр төлөх', checkout),
      ]),
    );
  }

  Widget profile() => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const CircleAvatar(radius: 45, child: Icon(Icons.person, size: 50)),
          const SizedBox(height: 12),
          Text(widget.user, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () => Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (_) => const LoginPage())),
            icon: const Icon(Icons.logout),
            label: const Text('Гарах'),
          ),
        ]),
      );
}


class PaymentPage extends StatelessWidget {
  final int amount;
  const PaymentPage({super.key, required this.amount});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('QR төлбөр')),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              const Text('Банкны аппаараа QR кодыг уншуулна уу'),
              const SizedBox(height: 8),
              Text(money(amount), style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              CustomPaint(size: const Size(230, 230), painter: DemoQrPainter(amount)),
              const SizedBox(height: 12),
              const Text('Туршилтын QR: бодит төлбөр хийгдэхгүй',
                  style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 24),
              bigButton('Төлбөр шалгах', () {
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Төлбөр амжилттай ✅')));
                Navigator.pop(context, true);
              }),
            ]),
          ),
        ),
      );
}


class DemoQrPainter extends CustomPainter {
  final int seed;
  DemoQrPainter(this.seed);

  @override
  void paint(Canvas canvas, Size size) {
    const n = 25;
    final cell = size.width / n;
    final random = Random(seed);
    final black = Paint()..color = Colors.black;
    final white = Paint()..color = Colors.white;

    void box(int x, int y, int s, Paint p) =>
        canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, s * cell, s * cell), p);

    for (var x = 0; x < n; x++) {
      for (var y = 0; y < n; y++) {
        if (random.nextBool()) box(x, y, 1, black);
      }
    }
   
    for (final (x, y) in const [(0, 0), (18, 0), (0, 18)]) {
      box(x == 0 ? 0 : x - 1, y == 0 ? 0 : y - 1, 8, white);
      box(x, y, 7, black);
      box(x + 1, y + 1, 5, white);
      box(x + 2, y + 2, 3, black);
    }
  }

  @override
  bool shouldRepaint(DemoQrPainter old) => old.seed != seed;
}


class OrderPage extends StatelessWidget {
  final Map<Product, int> items;
  final int total;
  const OrderPage({super.key, required this.items, required this.total});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Таны захиалга')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          line('Төлөв', 'Авахад бэлэн', bold: true),
          line('Салбар', 'Төв салбар, Улаанбаатар'),
          const Divider(),
          for (final e in items.entries)
            line('${e.key.emoji} ${e.value} ш', '${e.key.name}\n${money(e.key.price * e.value)}'),
          const Divider(),
          line('Төлбөрийн хэлбэр', 'QR'),
          line('Хүргэлт', 'Үнэгүй'),
          line('Нийт', money(total), bold: true),
          const SizedBox(height: 24),
          bigButton('Нүүр хуудас руу буцах', () => Navigator.pop(context)),
        ]),
      );
}