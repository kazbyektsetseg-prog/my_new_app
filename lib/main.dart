import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class Product {
  final String name, category, image, info;
  final int price;
  const Product(this.name, this.category, this.price, this.image, this.info);
}

String img(String id) => 'https://images.unsplash.com/photo-$id?w=500&q=70&fit=crop';

final products = [
  Product('Гүйлтийн пүүз', 'Гутал', 189000, img('1542291026-7eec264c27ff'), 'Хөнгөн, уян ултай гүйлтийн пүүз.'),
  Product('Спорт цамц', 'Хувцас', 59000, img('1521572163474-6864f9cf17ab'), 'Агааржилттай, хөлс шингээнэ.'),
  Product('Спорт шорт', 'Хувцас', 39000, img('1591195853828-11db59a44f6b'), 'Сунадаг, эвтэйхэн материалтай.'),
  Product('Малгай', 'Хувцас', 25000, img('1588850561407-ed78c282e89b'), 'Нарнаас хамгаална.'),
  Product('Сагсны бөмбөг', 'Хэрэгсэл', 75000, img('1546519638-68e109498ffc'), 'Дотор, гадна тоглоход тохиромжтой.'),
  Product('Иогийн дэвсгэр', 'Хэрэгсэл', 52000, img('1601925260368-ae2f83cf8b7f'), 'Зөөлөн, гулсдаггүй.'),
  Product('Фитнессийн хэрэгсэл', 'Хэрэгсэл', 45000, img('1517836357463-d25dfeac3438'), 'Гэрийн болон зааланд дасгал хийхэд.'),
  Product('Унадаг дугуй', 'Хэрэгсэл', 890000, img('1485965120184-e220f721d03e'), 'Хот, гадаа унахад тохиромжтой.'),
];

class Order {
  final int no, total;
  final Map<Product, int> items;
  final DateTime date;
  final String address, payment, delivery;
  Order(this.no, this.total, this.items, this.date, this.address, this.payment, this.delivery);
}

class Store extends ChangeNotifier {
  String name = '', phone = '';
  bool dark = false;
  Color color = const Color(0xFF008F70);
  final cart = <Product, int>{};
  final likes = <Product>{};
  final orders = <Order>[];
  final addresses = <String>['Улаанбаатар, Сүхбаатар дүүрэг, 1-р хороо'];
  int address = 0;
  String payment = 'QR';

  int get count => cart.values.fold(0, (a, b) => a + b);
  int get total => cart.entries.fold(0, (s, e) => s + e.key.price * e.value);

  void update(VoidCallback f) {
    f();
    notifyListeners();
  }

  void add(Product p, [int d = 1]) => update(() {
        final n = (cart[p] ?? 0) + d;
        n <= 0 ? cart.remove(p) : cart[p] = n;
      });
}

final store = Store();

String money(int v) =>
    '${v.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',')}₮';

String two(int v) => v.toString().padLeft(2, '0');
String dateText(DateTime d) =>
    '${d.year}.${two(d.month)}.${two(d.day)}  ${two(d.hour)}:${two(d.minute)}';

void go(BuildContext c, Widget page) =>
    Navigator.push(c, MaterialPageRoute(builder: (_) => page));

void toast(BuildContext c, String text) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(text)));

Widget photo(Product p, {double? size}) => ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.network(p.image,
          width: size ?? double.infinity,
          height: size ?? double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => SizedBox(
              width: size, height: size, child: const Icon(Icons.image_outlined, size: 36))),
    );

Widget button(String text, VoidCallback? onTap) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(onPressed: onTap, child: Text(text))),
    );

Widget title(String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );

Widget empty(IconData icon, String text) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 72, color: Colors.grey),
        const SizedBox(height: 12),
        Text(text),
      ]),
    );

/// Өгөгдөл өөрчлөгдөхөд дахин зурдаг хуудас
class Screen extends StatelessWidget {
  final String heading;
  final Widget Function(BuildContext) body;
  const Screen(this.heading, this.body, {super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (context, _) =>
            Scaffold(appBar: AppBar(title: Text(heading)), body: body(context)),
      );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (_, __) => MaterialApp(
          title: 'Спорт дэлгүүр',
          debugShowCheckedModeBanner: false,
          themeMode: store.dark ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(colorSchemeSeed: store.color),
          darkTheme: ThemeData(colorSchemeSeed: store.color, brightness: Brightness.dark),
          home: const LoginPage(),
        ),
      );
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginState();
}

class _LoginState extends State<LoginPage> {
  final name = TextEditingController();

  void login() {
    if (name.text.trim().isEmpty) return toast(context, 'Нэрээ бичнэ үү');
    store.name = name.text.trim();
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomePage()));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(children: [
              Icon(Icons.sports_basketball, size: 90, color: Theme.of(context).colorScheme.primary),
              title('Спорт дэлгүүр'),
              TextField(
                controller: name,
                onSubmitted: (_) => login(),
                decoration: const InputDecoration(
                    labelText: 'Таны нэр', border: OutlineInputBorder()),
              ),
              button('Нэвтрэх', login),
            ]),
          ),
        ),
      );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomeState();
}

class _HomeState extends State<HomePage> {
  int tab = 0;
  String category = 'Бүгд', query = '';

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (context, _) => Scaffold(
          appBar: AppBar(title: Text(['Дэлгүүр', 'Сагс', 'Захиалгууд', 'Профайл'][tab])),
          drawer: Drawer(
            child: ListView(padding: EdgeInsets.zero, children: [
              UserAccountsDrawerHeader(
                accountName: Text(store.name),
                accountEmail: Text(store.phone),
                currentAccountPicture: const CircleAvatar(child: Icon(Icons.person)),
              ),
              for (final m in <(IconData, String, Widget)>[
                (Icons.favorite_outline, 'Дуртай бараа', const FavoritesPage()),
                (Icons.location_on_outlined, 'Хүргэлтийн хаяг', const AddressPage()),
                (Icons.payment, 'Төлбөрийн хэлбэр', const PaymentPage()),
                (Icons.settings_outlined, 'Тохиргоо', const SettingsPage()),
              ])
                ListTile(leading: Icon(m.$1), title: Text(m.$2), onTap: () => go(context, m.$3)),
            ]),
          ),
          body: [shop, cart, orders, profile][tab](),
          bottomNavigationBar: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: (i) => setState(() => tab = i),
            destinations: [
              const NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Нүүр'),
              NavigationDestination(
                  icon: Badge(
                      isLabelVisible: store.count > 0,
                      label: Text('${store.count}'),
                      child: const Icon(Icons.shopping_cart_outlined)),
                  label: 'Сагс'),
              const NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Захиалга'),
              const NavigationDestination(icon: Icon(Icons.person_outline), label: 'Профайл'),
            ],
          ),
        ),
      );

  Widget shop() {
    final list = products
        .where((p) =>
            (category == 'Бүгд' || p.category == category) &&
            p.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      TextFormField(
        initialValue: query,
        onChanged: (v) => setState(() => query = v),
        decoration: const InputDecoration(
            hintText: 'Бараа хайх', prefixIcon: Icon(Icons.search), border: OutlineInputBorder()),
      ),
      const SizedBox(height: 12),
      Wrap(spacing: 8, children: [
        for (final c in ['Бүгд', 'Гутал', 'Хувцас', 'Хэрэгсэл'])
          ChoiceChip(
              label: Text(c),
              selected: category == c,
              onSelected: (_) => setState(() => category = c)),
      ]),
      const SizedBox(height: 12),
      grid(list),
    ]);
  }

  Widget cart() {
    if (store.cart.isEmpty) return empty(Icons.shopping_cart_outlined, 'Сагс хоосон байна');
    return ListView(padding: const EdgeInsets.all(16), children: [
      for (final e in store.cart.entries)
        Card(
          child: ListTile(
            leading: photo(e.key, size: 56),
            title: Text(e.key.name),
            subtitle: Text(money(e.key.price)),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(onPressed: () => store.add(e.key, -1), icon: const Icon(Icons.remove)),
              Text('${e.value}'),
              IconButton(onPressed: () => store.add(e.key), icon: const Icon(Icons.add)),
            ]),
          ),
        ),
      title('Нийт: ${money(store.total)}'),
      button('Захиалга өгөх', () => go(context, const CheckoutPage())),
    ]);
  }

  Widget orders() {
    if (store.orders.isEmpty) return empty(Icons.receipt_long, 'Захиалга алга байна');
    return ListView(padding: const EdgeInsets.all(16), children: [
      for (final o in store.orders.reversed)
        Card(
          child: ExpansionTile(
            title: Text('Захиалга №${o.no}  •  ${money(o.total)}'),
            subtitle: Text(dateText(o.date)),
            childrenPadding: const EdgeInsets.all(12),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final e in o.items.entries) Text('${e.key.name} × ${e.value}'),
              const Divider(),
              Text('Хүргэх: ${o.delivery}\nХаяг: ${o.address}\nТөлбөр: ${o.payment}'),
            ],
          ),
        ),
    ]);
  }

  Widget profile() => ListView(padding: const EdgeInsets.all(16), children: [
        const CircleAvatar(radius: 48, child: Icon(Icons.person, size: 52)),
        const SizedBox(height: 20),
        TextFormField(
          initialValue: store.name,
          onChanged: (v) => store.update(() => store.name = v),
          decoration: const InputDecoration(labelText: 'Нэр', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: store.phone,
          keyboardType: TextInputType.phone,
          onChanged: (v) => store.update(() => store.phone = v),
          decoration: const InputDecoration(labelText: 'Утас', border: OutlineInputBorder()),
        ),
        ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Тохиргоо'),
            onTap: () => go(context, const SettingsPage())),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Гарах'),
          onTap: () {
            store.cart.clear();
            Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (_) => const LoginPage()));
          },
        ),
      ]);
}

Widget grid(List<Product> list) => list.isEmpty
    ? empty(Icons.search_off, 'Бараа олдсонгүй')
    : GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: list.length,
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 230, mainAxisExtent: 270, crossAxisSpacing: 10, mainAxisSpacing: 10),
        itemBuilder: (context, i) {
          final p = list[i];
          return Card(
            child: InkWell(
              onTap: () => go(context, DetailPage(p)),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: photo(p)),
                  const SizedBox(height: 8),
                  Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Row(children: [
                    Expanded(
                        child: Text(money(p.price),
                            style: const TextStyle(fontWeight: FontWeight.bold))),
                    IconButton.filled(
                        onPressed: () => store.add(p), icon: const Icon(Icons.add)),
                  ]),
                ]),
              ),
            ),
          );
        },
      );

class DetailPage extends StatelessWidget {
  final Product p;
  const DetailPage(this.p, {super.key});
  @override
  Widget build(BuildContext context) => Screen(p.name, (context) {
        final liked = store.likes.contains(p);
        return ListView(padding: const EdgeInsets.all(16), children: [
          SizedBox(height: 300, child: photo(p)),
          Row(children: [
            Expanded(child: title(money(p.price))),
            IconButton(
              icon: Icon(liked ? Icons.favorite : Icons.favorite_border, color: Colors.red),
              onPressed: () =>
                  store.update(() => liked ? store.likes.remove(p) : store.likes.add(p)),
            ),
          ]),
          Text(p.info),
          button('Сагслах', () {
            store.add(p);
            toast(context, 'Сагсанд нэмлээ');
          }),
        ]);
      });
}

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});
  @override
  Widget build(BuildContext context) => Screen('Дуртай бараа',
      (_) => ListView(padding: const EdgeInsets.all(16), children: [grid(store.likes.toList())]));
}

class AddressPage extends StatelessWidget {
  const AddressPage({super.key});

  void addAddress(BuildContext context) {
    var text = '';
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Шинэ хаяг'),
        content: TextField(autofocus: true, onChanged: (v) => text = v),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Болих')),
          FilledButton(
            onPressed: () {
              if (text.trim().isNotEmpty) {
                store.update(() {
                  store.addresses.add(text.trim());
                  store.address = store.addresses.length - 1;
                });
              }
              Navigator.pop(c);
            },
            child: const Text('Хадгалах'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Screen(
        'Хүргэлтийн хаяг',
        (context) => ListView(padding: const EdgeInsets.all(16), children: [
          for (var i = 0; i < store.addresses.length; i++)
            Card(
              child: ListTile(
                leading: Icon(i == store.address ? Icons.check_circle : Icons.circle_outlined),
                title: Text(store.addresses[i]),
                onTap: () => store.update(() => store.address = i),
              ),
            ),
          button('Хаяг нэмэх', () => addAddress(context)),
        ]),
      );
}

class PaymentPage extends StatelessWidget {
  const PaymentPage({super.key});
  @override
  Widget build(BuildContext context) => Screen(
        'Төлбөрийн хэлбэр',
        (_) => ListView(padding: const EdgeInsets.all(16), children: [
          for (final m in ['QR', 'Карт', 'Бэлэн мөнгө'])
            Card(
              child: ListTile(
                leading: Icon(m == store.payment ? Icons.check_circle : Icons.circle_outlined),
                title: Text(m),
                onTap: () => store.update(() => store.payment = m),
              ),
            ),
          const Text('Туршилтын горим: бодит төлбөр хийгдэхгүй.'),
        ]),
      );
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) => Screen(
        'Тохиргоо',
        (_) => ListView(padding: const EdgeInsets.all(16), children: [
          SwitchListTile(
            title: const Text('Харанхуй горим'),
            value: store.dark,
            onChanged: (v) => store.update(() => store.dark = v),
          ),
          title('Үндсэн өнгө'),
          Wrap(spacing: 14, children: [
            for (final c in const [Color(0xFF008F70), Colors.blue, Colors.deepPurple, Colors.orange, Colors.pink])
              GestureDetector(
                onTap: () => store.update(() => store.color = c),
                child: CircleAvatar(
                  backgroundColor: c,
                  child: store.color == c ? const Icon(Icons.check, color: Colors.white) : null,
                ),
              ),
          ]),
        ]),
      );
}

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});
  @override
  State<CheckoutPage> createState() => _CheckoutState();
}

class _CheckoutState extends State<CheckoutPage> {
  int day = 1;
  String time = '12:00 - 15:00';

  String dayText(int i) {
    final d = DateTime.now().add(Duration(days: i));
    return '${two(d.month)}.${two(d.day)}';
  }

  void order() {
    if (store.cart.isEmpty) return;
    final no = store.orders.length + 1;
    store.update(() {
      store.orders.add(Order(no, store.total, Map.of(store.cart), DateTime.now(),
          store.addresses[store.address], store.payment, '${dayText(day)}, $time'));
      store.cart.clear();
    });
    toast(context, 'Захиалга №$no амжилттай бүртгэгдлээ');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Screen(
        'Захиалга өгөх',
        (context) => ListView(padding: const EdgeInsets.all(16), children: [
          ListTile(
            leading: const Icon(Icons.location_on),
            title: const Text('Хаяг'),
            subtitle: Text(store.addresses[store.address]),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => go(context, const AddressPage()),
          ),
          ListTile(
            leading: const Icon(Icons.payment),
            title: const Text('Төлбөр'),
            subtitle: Text(store.payment),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => go(context, const PaymentPage()),
          ),
          title('Хүргэх өдөр'),
          Wrap(spacing: 8, children: [
            for (var i = 1; i <= 4; i++)
              ChoiceChip(
                  label: Text(dayText(i)),
                  selected: day == i,
                  onSelected: (_) => setState(() => day = i)),
          ]),
          title('Хүргэх цаг'),
          Wrap(spacing: 8, children: [
            for (final t in ['09:00 - 12:00', '12:00 - 15:00', '15:00 - 18:00'])
              ChoiceChip(
                  label: Text(t),
                  selected: time == t,
                  onSelected: (_) => setState(() => time = t)),
          ]),
          title('Нийт: ${money(store.total)}'),
          if (store.payment == 'QR')
            const Column(children: [
              Icon(Icons.qr_code_2, size: 200),
              Text('Туршилтын QR: уншигдахгүй'),
            ]),
          button('Захиалга баталгаажуулах', order),
        ]),
      );
}