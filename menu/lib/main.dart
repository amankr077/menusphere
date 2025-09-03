import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

void main() => runApp(const MenuSphere());

class MenuSphere extends StatelessWidget {
  const MenuSphere({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MenuSphere',
      themeMode: ThemeMode.light,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.light,
      ),
      home: const _Shell(),
    );
  }
}

class _Shell extends StatefulWidget {
  const _Shell({super.key});
  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  int _index = 0;

  final AppState app = AppState.sample();

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(app: app),
      OrdersPage(app: app),
      MenuPage(app: app),
      AnalyticsPage(app: app),
      AIStudioPage(app: app),
    ];

    return Scaffold(
      extendBody: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE9F8F6), Color(0xFFFFFFFF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(child: pages[_index]),
      ),
      bottomNavigationBar: NavigationBar(
        height: 66,
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Orders'),
          NavigationDestination(icon: Icon(Icons.restaurant_menu_outlined), selectedIcon: Icon(Icons.restaurant_menu), label: 'Menu'),
          NavigationDestination(icon: Icon(Icons.auto_graph_outlined), selectedIcon: Icon(Icons.auto_graph), label: 'Analytics'),
          NavigationDestination(icon: Icon(Icons.smart_toy_outlined), selectedIcon: Icon(Icons.smart_toy), label: 'AI Studio'),
        ],
      ),
    );
  }
}

/* ===========================
   Data Models & App State
   =========================== */

class MenuItemData {
  final String id;
  final String name;
  final List<String> tags; // e.g., ["vegan","spicy"]
  final double price;
  final int calories;
  final String description;
  MenuItemData({
    required this.id,
    required this.name,
    required this.tags,
    required this.price,
    required this.calories,
    required this.description,
  });
}

class OrderLine {
  final String itemId;
  final int qty;
  OrderLine(this.itemId, this.qty);
}

class OrderData {
  final String id;
  final DateTime time;
  final List<OrderLine> lines;
  final String channel; // dine-in, pickup, delivery
  final String status; // pending, preparing, ready, delivered
  final double total;
  OrderData({
    required this.id,
    required this.time,
    required this.lines,
    required this.channel,
    required this.status,
    required this.total,
  });
}

class Review {
  final String id;
  final String text;
  final int stars; // 1..5
  final DateTime time;
  Review(this.id, this.text, this.stars, this.time);
}

class InventoryItem {
  final String name;
  double quantity; // in units
  final double threshold;
  InventoryItem(this.name, this.quantity, this.threshold);
}

class StaffMember {
  final String name;
  final String role;
  final int shiftsThisWeek;
  StaffMember(this.name, this.role, this.shiftsThisWeek);
}

class AppState {
  final List<MenuItemData> menu;
  final List<OrderData> orders;
  final List<Review> reviews;
  final List<InventoryItem> inventory;
  final List<StaffMember> staff;
  final List<double> dailySales; // past 30 days

  AppState({
    required this.menu,
    required this.orders,
    required this.reviews,
    required this.inventory,
    required this.staff,
    required this.dailySales,
  });

  factory AppState.sample() {
    final rnd = Random(42);

    final menu = <MenuItemData>[
      MenuItemData(
        id: 'M1',
        name: 'Firecracker Tofu Bowl',
        tags: ['vegan', 'spicy', 'bowl'],
        price: 8.9,
        calories: 520,
        description: 'Crispy tofu, chili glaze, jasmine rice, pickled veg.',
      ),
      MenuItemData(
        id: 'M2',
        name: 'Truffle Mushroom Risotto',
        tags: ['vegetarian', 'chef-special'],
        price: 12.5,
        calories: 640,
        description: 'Carnaroli rice, wild mushrooms, truffle finish.',
      ),
      MenuItemData(
        id: 'M3',
        name: 'Citrus Herb Salmon',
        tags: ['keto', 'grill'],
        price: 14.0,
        calories: 430,
        description: 'Seared salmon, lemon-herb butter, greens.',
      ),
      MenuItemData(
        id: 'M4',
        name: 'Saffron Chicken Tagine',
        tags: ['signature', 'comfort'],
        price: 11.8,
        calories: 710,
        description: 'Braised chicken, apricots, almonds, couscous.',
      ),
      MenuItemData(
        id: 'M5',
        name: 'Classic Smash Burger',
        tags: ['beef', 'fast-fave'],
        price: 9.5,
        calories: 780,
        description: 'Double patty, secret sauce, brioche, shoestring fries.',
      ),
      MenuItemData(
        id: 'M6',
        name: 'Green Goddess Salad',
        tags: ['vegan', 'fresh', 'low-cal'],
        price: 7.2,
        calories: 310,
        description: 'Gem lettuce, snap peas, avocado, herby dressing.',
      ),
      MenuItemData(
        id: 'M7',
        name: 'Mango Lassi Cheesecake',
        tags: ['dessert'],
        price: 6.0,
        calories: 480,
        description: 'Creamy cheesecake with mango swirl.',
      ),
    ];

    // Synthetic 30-day sales with weekly seasonality
    final base = 120.0;
    final dailySales = List<double>.generate(30, (i) {
      final season = 20 * sin(2 * pi * i / 7);
      final trend = i * 0.8;
      final noise = rnd.nextDouble() * 18 - 9;
      return max(60, base + season + trend + noise);
    });

    // Generate synthetic orders over last 48 hours
    final orders = <OrderData>[];
    for (int i = 0; i < 42; i++) {
      final t = DateTime.now().subtract(Duration(hours: rnd.nextInt(48)));
      final lineCount = 1 + rnd.nextInt(3);
      final lines = <OrderLine>[];
      double total = 0;
      for (int j = 0; j < lineCount; j++) {
        final item = menu[rnd.nextInt(menu.length)];
        final qty = 1 + rnd.nextInt(3);
        lines.add(OrderLine(item.id, qty));
        total += item.price * qty;
      }
      final channels = ['dine-in', 'pickup', 'delivery'];
      final statuses = ['pending', 'preparing', 'ready', 'delivered'];
      orders.add(OrderData(
        id: 'O${1000 + i}',
        time: t,
        lines: lines,
        channel: channels[rnd.nextInt(channels.length)],
        status: statuses[rnd.nextInt(statuses.length)],
        total: double.parse(total.toStringAsFixed(2)),
      ));
    }

    final reviews = <Review>[
      Review('R1', 'Loved the truffle risotto, creamy and rich!', 5, DateTime.now().subtract(const Duration(days: 1))),
      Review('R2', 'Burger was okay, fries were cold.', 3, DateTime.now().subtract(const Duration(days: 2))),
      Review('R3', 'Salmon perfectly cooked. Will return!', 5, DateTime.now().subtract(const Duration(days: 3))),
      Review('R4', 'Tofu bowl too spicy for me.', 2, DateTime.now().subtract(const Duration(days: 4))),
      Review('R5', 'Cheesecake was divine 😍', 5, DateTime.now().subtract(const Duration(hours: 8))),
    ];

    final inventory = <InventoryItem>[
      InventoryItem('Salmon Fillet (kg)', 7.5, 5.0),
      InventoryItem('Tofu (blocks)', 40, 25),
      InventoryItem('Mushrooms (kg)', 2.2, 4.0),
      InventoryItem('Brioche Buns', 18, 20),
      InventoryItem('Avocados', 12, 10),
      InventoryItem('Couscous (kg)', 3.1, 2.0),
    ];

    final staff = <StaffMember>[
      StaffMember('Aisha', 'Head Chef', 5),
      StaffMember('Marco', 'Sous Chef', 4),
      StaffMember('Priya', 'Line Cook', 5),
      StaffMember('Leo', 'Server', 6),
      StaffMember('Mina', 'Host', 4),
      StaffMember('Omar', 'Delivery', 5),
    ];

    return AppState(
      menu: menu,
      orders: orders,
      reviews: reviews,
      inventory: inventory,
      staff: staff,
      dailySales: dailySales,
    );
  }
}

/* ===========================
   Reusable UI Bits
   =========================== */

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color? color;
  final Widget? trailing;
  const StatCard({super.key, required this.title, required this.value, required this.icon, this.color, this.trailing});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: (color ?? cs.primary).withOpacity(.12),
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(12),
              child: Icon(icon, color: color ?? cs.primary, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: cs.onSurfaceVariant)),
                const SizedBox(height: 6),
                Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              ]),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;
  const SectionHeader(this.title, {super.key, this.subtitle, this.action});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      child: Row(
        children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              if (subtitle != null) Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
            ]),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

class Pill extends StatelessWidget {
  final String text;
  final Color? color;
  const Pill(this.text, {super.key, this.color});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: (color ?? cs.surfaceTint).withOpacity(.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: (color ?? cs.surfaceTint).withOpacity(.2)),
      ),
      child: Text(text, style: Theme.of(context).textTheme.labelMedium),
    );
  }
}

/* ===========================
   Charts (CustomPainter)
   =========================== */

class LineChart extends StatelessWidget {
  final List<double> values;
  final List<String>? xLabels; // optional
  const LineChart({super.key, required this.values, this.xLabels});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 180,
      child: CustomPaint(
        painter: _LineChartPainter(values),
        child: Container(
          padding: const EdgeInsets.all(8),
          alignment: Alignment.bottomLeft,
          child: Text(''),
        ),
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<double> values;
  _LineChartPainter(this.values);
  @override
  void paint(Canvas canvas, Size size) {
    final cs = Colors.teal;
    final bg = Paint()..color = Colors.white;
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(16)), bg);

    final maxV = values.reduce(max);
    final minV = values.reduce(min);
    final pad = 16.0;
    final chart = Rect.fromLTWH(pad, pad, size.width - pad * 2, size.height - pad * 2);

    // grid
    final grid = Paint()
      ..color = Colors.grey.withOpacity(.2)
      ..strokeWidth = 1;
    for (int i = 0; i <= 4; i++) {
      final y = chart.top + chart.height * i / 4;
      canvas.drawLine(Offset(chart.left, y), Offset(chart.right, y), grid);
    }

    final path = Path();
    for (int i = 0; i < values.length; i++) {
      final x = chart.left + (chart.width * i / (values.length - 1));
      final y = chart.bottom - (chart.height * (values[i] - minV) / (maxV - minV + 1e-6));
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final paint = Paint()
      ..color = cs
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawPath(path, paint);

    // gradient fill
    final fill = Path.from(path)
      ..lineTo(chart.right, chart.bottom)
      ..lineTo(chart.left, chart.bottom)
      ..close();
    final shader = ui.Gradient.linear(
      chart.topLeft,
      chart.bottomLeft,
      [cs.withOpacity(.25), cs.withOpacity(0)],
    );
    canvas.drawPath(fill, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BarChart extends StatelessWidget {
  final Map<String, double> values; // label -> value
  const BarChart({super.key, required this.values});
  @override
  Widget build(BuildContext context) {
    return SizedBox(height: 200, child: CustomPaint(painter: _BarChartPainter(values)));
  }
}

class _BarChartPainter extends CustomPainter {
  final Map<String, double> values;
  _BarChartPainter(this.values);
  @override
  void paint(Canvas canvas, Size size) {
    final pad = 16.0;
    final chart = Rect.fromLTWH(pad, pad, size.width - pad * 2, size.height - pad * 2);
    final maxV = values.values.fold<double>(0, max);
    final barW = chart.width / (values.length * 1.6);
    final grid = Paint()
      ..color = Colors.grey.withOpacity(.2)
      ..strokeWidth = 1;
    for (int i = 0; i <= 4; i++) {
      final y = chart.top + chart.height * i / 4;
      canvas.drawLine(Offset(chart.left, y), Offset(chart.right, y), grid);
    }
    int i = 0;
    values.forEach((label, v) {
      final x = chart.left + (i * 1.6 + 0.3) * barW;
      final h = chart.height * (v / (maxV + 1e-6));
      final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, chart.bottom - h, barW, h),
        const Radius.circular(10),
      );
      final color = Colors.teal;
      canvas.drawRRect(r, Paint()..color = color.withOpacity(.85));
      i++;
    });
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/* ===========================
   Helpers (AI/ML)
   =========================== */

// ---- "GenAI" (toy) ----
String aiGenerateMenuDescription(List<String> ingredients, {String style = 'playful'}) {
  final adjectives = {
    'playful': ['zesty', 'silky', 'sassy', 'sunny', 'comforting', 'punchy'],
    'elegant': ['luscious', 'velvety', 'aromatic', 'decadent', 'refined', 'opulent'],
    'healthy': ['wholesome', 'vibrant', 'fresh', 'clean', 'light', 'nutrient-rich'],
  }[style]!;
  ingredients = ingredients.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  final rnd = Random(ingredients.fold(0, (p, e) => (p as int) + e.length));
  String adj() => adjectives[rnd.nextInt(adjectives.length)];
  if (ingredients.isEmpty) return 'A ${adj()} chef creation crafted for balance and delight.';
  final lead = ingredients.take(2).join(' & ');
  final rest = ingredients.skip(2).toList();
  final tail = rest.isEmpty ? '' : ' with ' + rest.join(', ');
  return '${adj().capitalize()} $lead${tail}, finished with a ${adj()} flourish.';
}

// simple TF-IDF/cosine FAQ/chat over menu
String aiMenuChatbot(String question, List<MenuItemData> menu) {
  final tokensQ = _tokens(question);
  double best = -1;
  MenuItemData? pick;
  for (final m in menu) {
    final text = '${m.name} ${m.description} ${m.tags.join(' ')}';
    final sim = _cosine(tokensQ, _tokens(text));
    if (sim > best) {
      best = sim;
      pick = m;
    }
  }
  if (pick == null || best < 0.05) {
    return "I’m not sure, but everything is made fresh daily. Could you rephrase?";
  }
  final dietary = pick.tags.where((t) => ['vegan','vegetarian','keto','gluten-free'].contains(t)).join(', ');
  final dietStr = dietary.isEmpty ? '—' : dietary;
  return "I think you’re asking about **${pick.name}**.\n"
      "Price: \$${pick.price.toStringAsFixed(2)} · Calories: ${pick.calories}\n"
      "Dietary: $dietStr\n"
      "${pick.description}";
}

List<String> _tokens(String s) => s
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
    .split(RegExp(r'\s+'))
    .where((t) => t.isNotEmpty)
    .toList();

double _cosine(List<String> a, List<String> b) {
  final fa = <String, int>{};
  final fb = <String, int>{};
  for (final t in a) fa[t] = (fa[t] ?? 0) + 1;
  for (final t in b) fb[t] = (fb[t] ?? 0) + 1;
  final vocab = {...fa.keys, ...fb.keys};
  double dot = 0, na = 0, nb = 0;
  for (final w in vocab) {
    final va = (fa[w] ?? 0).toDouble();
    final vb = (fb[w] ?? 0).toDouble();
    dot += va * vb;
  }
  for (final v in fa.values) na += v * v;
  for (final v in fb.values) nb += v * v;
  return dot / (sqrt(na) * sqrt(nb) + 1e-9);
}

// ---- "ML" (toy) ----

// Ordinary Least Squares linear regression y = a + b*x
List<double> forecastLinear(List<double> y, int horizon) {
  final n = y.length;
  final xs = List<double>.generate(n, (i) => i.toDouble());
  final meanX = xs.reduce((a, b) => a + b) / n;
  final meanY = y.reduce((a, b) => a + b) / n;
  double num = 0, den = 0;
  for (int i = 0; i < n; i++) {
    num += (xs[i] - meanX) * (y[i] - meanY);
    den += (xs[i] - meanX) * (xs[i] - meanX);
  }
  final b = den == 0 ? 0 : num / den;
  final a = meanY - b * meanX;

  final out = <double>[];
  for (int h = 1; h <= horizon; h++) {
    final x = n - 1 + h;
    out.add(a + b * x);
  }
  return out.map((e) => max(0, e) as double).toList();
}

// k-means (k=3) on 2D points
class KMeansResult {
  final List<Offset> centroids;
  final List<int> assignment;
  KMeansResult(this.centroids, this.assignment);
}
KMeansResult kmeans2D(List<Offset> points, {int k = 3, int iters = 15}) {
  if (points.isEmpty) return KMeansResult([], []);
  final rnd = Random(123);
  var centroids = List<Offset>.generate(k, (i) => points[rnd.nextInt(points.length)]);
  List<int> assign = List.filled(points.length, 0);

  for (int it = 0; it < iters; it++) {
    // assign
    for (int i = 0; i < points.length; i++) {
      double best = double.infinity;
      int bestK = 0;
      for (int c = 0; c < k; c++) {
        final d = (points[i] - centroids[c]).distanceSquared;
        if (d < best) {
          best = d;
          bestK = c;
        }
      }
      assign[i] = bestK;
    }
    // update
    final sums = List<Offset>.filled(k, Offset.zero);
    final counts = List<int>.filled(k, 0);
    for (int i = 0; i < points.length; i++) {
      sums[assign[i]] += points[i];
      counts[assign[i]] += 1;
    }
    for (int c = 0; c < k; c++) {
      if (counts[c] > 0) {
        centroids[c] = Offset(sums[c].dx / counts[c], sums[c].dy / counts[c]);
      }
    }
  }
  return KMeansResult(centroids, assign);
}

// Very simple Naive-Bayes-ish sentiment (toy lexicon)
String classifySentiment(String text) {
  final pos = ['love','loved','great','amazing','perfect','fresh','delicious','creamy','rich','divine','return'];
  final neg = ['cold','bad','awful','bland','too spicy','overcooked','dry','slow','rude','expensive','meh'];
  final s = text.toLowerCase();
  int score = 0;
  for (final w in pos) if (s.contains(w)) score++;
  for (final w in neg) if (s.contains(w)) score--;
  if (score >= 2) return 'positive';
  if (score <= -1) return 'negative';
  return 'neutral';
}

// Simple association rules by co-occurrence
List<String> recommendCombos(List<OrderData> orders, String itemId, int topN) {
  final counts = <String, int>{};
  for (final o in orders) {
    final ids = o.lines.map((e) => e.itemId).toSet();
    if (!ids.contains(itemId)) continue;
    for (final id in ids) {
      if (id == itemId) continue;
      counts[id] = (counts[id] ?? 0) + 1;
    }
  }
  final sorted = counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  return sorted.take(topN).map((e) => e.key).toList();
}

/* ===========================
   Pages
   =========================== */

class DashboardPage extends StatelessWidget {
  final AppState app;
  const DashboardPage({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    final todayOrders = app.orders.where((o) => o.time.day == DateTime.now().day).length;
    final todayRevenue = app.orders
        .where((o) => o.time.day == DateTime.now().day)
        .fold<double>(0, (p, o) => p + o.total);

    final lowStock = app.inventory.where((i) => i.quantity <= i.threshold).length;

    final channelShare = <String, double>{};
    for (final o in app.orders) {
      channelShare[o.channel] = (channelShare[o.channel] ?? 0) + 1;
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader('Welcome to MenuSphere', subtitle: 'Your command center at a glance'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Expanded(child: StatCard(title: 'Today’s Orders', value: '$todayOrders', icon: Icons.receipt_long)),
                Expanded(child: StatCard(title: 'Revenue', value: '\$${todayRevenue.toStringAsFixed(2)}', icon: Icons.payments_outlined)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Expanded(child: StatCard(title: 'Menu Items', value: '${app.menu.length}', icon: Icons.restaurant_menu)),
                Expanded(child: StatCard(title: 'Low Stock', value: '$lowStock', icon: Icons.inventory_2_outlined, color: Colors.orange)),
              ],
            ),
          ),
          const SectionHeader('30-Day Sales'),
          Card(child: Padding(padding: const EdgeInsets.all(8), child: LineChart(values: app.dailySales))),
        ],
      ),
    );
  }
}

class OrdersPage extends StatefulWidget {
  final AppState app;
  const OrdersPage({super.key, required this.app});
  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  String filter = 'all';
  String status = 'all';

  @override
  Widget build(BuildContext context) {
    final orders = widget.app.orders.where((o) {
      final f = filter == 'all' ? true : o.channel == filter;
      final s = status == 'all' ? true : o.status == status;
      return f && s;
    }).toList()
      ..sort((a, b) => b.time.compareTo(a.time));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Orders', subtitle: 'Filter to explore recent activity'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              DropdownButton<String>(
                value: filter,
                onChanged: (v) => setState(() => filter = v!),
                items: ['all','dine-in','pickup','delivery']
                    .map((e) => DropdownMenuItem(value: e, child: Text('Channel: $e'))).toList(),
              ),
              const SizedBox(width: 16),
              DropdownButton<String>(
                value: status,
                onChanged: (v) => setState(() => status = v!),
                items: ['all','pending','preparing','ready','delivered']
                    .map((e) => DropdownMenuItem(value: e, child: Text('Status: $e'))).toList(),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: orders.length,
            itemBuilder: (_, i) {
              final o = orders[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text(o.channel[0].toUpperCase())),
                  title: Text('Order #${o.id} • \$${o.total.toStringAsFixed(2)}'),
                  subtitle: Text('${o.channel} • ${o.status} • ${_formatRelative(o.time)}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openOrder(o),
                ),
              );
            },
          ),
        )
      ],
    );
  }

  String _formatRelative(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 60) return '${d.inMinutes}m ago';
    if (d.inHours < 24) return '${d.inHours}h ago';
    return '${d.inDays}d ago';
  }

  void _openOrder(OrderData o) {
    final app = widget.app;
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Order ${o.id}', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [Pill(o.channel), Pill(o.status)]),
            const SizedBox(height: 16),
            ...o.lines.map((l) {
              final item = app.menu.firstWhere((m) => m.id == l.itemId);
              return ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.fastfood),
                title: Text(item.name),
                subtitle: Text('x${l.qty} · \$${item.price.toStringAsFixed(2)}'),
                trailing: Text('\$${(item.price * l.qty).toStringAsFixed(2)}'),
              );
            }),
            const SizedBox(height: 8),
            Align(alignment: Alignment.centerRight, child: Text('Total: \$${o.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold))),
            const SizedBox(height: 16),
            _RecommendRow(app: app, order: o),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.check),
              label: const Text('Close'),
            ),
            const SizedBox(height: 8),
          ]),
        );
      },
    );
  }
}

class _RecommendRow extends StatelessWidget {
  final AppState app;
  final OrderData order;
  const _RecommendRow({required this.app, required this.order});

  @override
  Widget build(BuildContext context) {
    // Recommend combos for the first item in the order
    final firstItem = order.lines.first.itemId;
    final recIds = recommendCombos(app.orders, firstItem, 2);
    final items = recIds.map((id) => app.menu.firstWhere((m) => m.id == id, orElse: () => app.menu.first)).toList();
    if (items.isEmpty) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Suggested add-ons (ML):', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(
          children: items
              .map((m) => Expanded(
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.teal.withOpacity(.06),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(m.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text('\$${m.price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12)),
                      ]),
                    ),
                  ))
              .toList(),
        ),
      ],
    );
  }
}

class MenuPage extends StatefulWidget {
  final AppState app;
  const MenuPage({super.key, required this.app});
  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  String q = '';
  String style = 'playful';
  final TextEditingController ingCtrl = TextEditingController(text: 'tofu, chili, rice, pickles');

  @override
  Widget build(BuildContext context) {
    final items = widget.app.menu
        .where((m) => m.name.toLowerCase().contains(q.toLowerCase()) || m.tags.join(' ').toLowerCase().contains(q.toLowerCase()))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Menu', subtitle: 'Search items, auto-generate descriptions'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search name or tags (vegan, spicy,...)', border: OutlineInputBorder()),
            onChanged: (v) => setState(() => q = v),
          ),
        ),
        Expanded(
          child: ListView(
            children: [
              const SizedBox(height: 8),
              ...items.map((m) => Card(
                    child: ListTile(
                      title: Text(m.name),
                      subtitle: Text(m.description),
                      trailing: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('\$${m.price.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Wrap(spacing: 6, children: m.tags.map((t) => Pill(t)).toList()),
                        ],
                      ),
                    ),
                  )),
              const SectionHeader('AI: Generate a menu description'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    TextField(
                      controller: ingCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Ingredients (comma separated)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Text('Style:'),
                        const SizedBox(width: 8),
                        DropdownButton<String>(
                          value: style,
                          onChanged: (v) => setState(() => style = v!),
                          items: const ['playful','elegant','healthy']
                              .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                        ),
                        const Spacer(),
                        FilledButton.icon(
                          onPressed: () {
                            final ingredients = ingCtrl.text.split(',');
                            final text = aiGenerateMenuDescription(ingredients, style: style);
                            showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                      title: const Text('Generated Description'),
                                      content: Text(text),
                                      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
                                    ));
                          },
                          icon: const Icon(Icons.auto_awesome),
                          label: const Text('Generate'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ],
    );
  }
}

class AnalyticsPage extends StatelessWidget {
  final AppState app;
  const AnalyticsPage({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    // Popularity = counts from orders
    final pop = <String, double>{};
    for (final o in app.orders) {
      for (final l in o.lines) {
        pop[l.itemId] = (pop[l.itemId] ?? 0) + l.qty;
      }
    }
    // Map IDs to names
    final byName = <String, double>{};
    pop.forEach((id, v) {
      final name = app.menu.firstWhere((m) => m.id == id).name;
      byName[name] = v;
    });

    // Forecast next 7 days
    final fc = forecastLinear(app.dailySales, 7);

    // k-means on [price, popularity]
    final points = app.menu.map((m) {
      final p = pop[m.id] ?? 0;
      return Offset(m.price, p.toDouble());
    }).toList();
    final km = kmeans2D(points, k: 3, iters: 12);

    // Reviews sentiment
    final sent = {'positive': 0, 'neutral': 0, 'negative': 0};
    for (final r in app.reviews) {
      sent[classifySentiment(r.text)] = (sent[classifySentiment(r.text)] ?? 0) + 1;
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader('Analytics', subtitle: 'Insights powered by simple ML'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Sales Forecast (next 7 days)', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                LineChart(values: [...app.dailySales, ...fc]),
                SizedBox(
                  height: 35,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: List.generate(fc.length, (i) => Padding(
                      padding: const EdgeInsets.all(2.0),
                      child: Pill('D+${i + 1}: \$${fc[i].toStringAsFixed(0)}'),
                    )),
                  ),
                ),
              ]),
            ),
          ),
          const SectionHeader('Menu Segments (k-means clusters)'),
          _ClusterLegend(km: km, menu: app.menu),
          const SectionHeader('Recent Reviews (auto sentiment)'),
          ...app.reviews.map((r) {
            final s = classifySentiment(r.text);
            final icon = s == 'positive'
                ? Icons.sentiment_very_satisfied
                : s == 'negative'
                    ? Icons.sentiment_dissatisfied
                    : Icons.sentiment_neutral;
            final color = s == 'positive'
                ? Colors.green
                : s == 'negative'
                    ? Colors.red
                    : Colors.amber;
            return Card(
              child: ListTile(
                leading: Icon(icon, color: color),
                title: Text('"${r.text}"'),
                subtitle: Text('${s.toUpperCase()} • ${r.stars}★ • ${r.time.toLocal()}'),
              ),
            );
          }),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _ClusterLegend extends StatelessWidget {
  final KMeansResult km;
  final List<MenuItemData> menu;
  const _ClusterLegend({required this.km, required this.menu});
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(children: [
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          children: List.generate(km.centroids.length, (i) => Pill('Cluster ${i + 1}')),
        ),
        const SizedBox(height: 8),
        ...List.generate(km.centroids.length, (i) {
          final members = <MenuItemData>[];
          for (int p = 0; p < menu.length; p++) {
            if (km.assignment[p] == i) members.add(menu[p]);
          }
          return ListTile(
            title: Text('Cluster ${i + 1} • ${members.length} items'),
            subtitle: Text(members.map((m) => m.name).join(' · ')),
          );
        }),
      ]),
    );
  }
}

class AIStudioPage extends StatefulWidget {
  final AppState app;
  const AIStudioPage({super.key, required this.app});
  @override
  State<AIStudioPage> createState() => _AIStudioPageState();
}

class _AIStudioPageState extends State<AIStudioPage> {
  final TextEditingController chatCtrl = TextEditingController(text: 'What is a good vegan option that is not too heavy?');
  String chatAnswer = '';
  final TextEditingController campaignCtrl = TextEditingController(text: 'Lunch promo for office crowd. Focus on speed & freshness.');

  @override
  Widget build(BuildContext context) {
    final invAlerts = widget.app.inventory.where((i) => i.quantity <= i.threshold).toList();
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader('AI Studio', subtitle: 'Chat with your menu, craft campaigns, & manage inventory'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Menu Chatbot', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                TextField(
                  controller: chatCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(hintText: 'Ask about dishes, diet, price…', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    FilledButton.icon(
                      onPressed: () => setState(() => chatAnswer = aiMenuChatbot(chatCtrl.text, widget.app.menu)),
                      icon: const Icon(Icons.smart_toy),
                      label: const Text('Ask'),
                    ),
                    const SizedBox(width: 12),
                    if (chatAnswer.isNotEmpty) Pill('Confidence: heuristic match'),
                  ],
                ),
                if (chatAnswer.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.teal.withOpacity(.06),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(chatAnswer),
                  ),
                ]
              ]),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Marketing Copy Generator', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                TextField(
                  controller: campaignCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(hintText: 'Describe your campaign goal…', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 8),
                Wrap(spacing: 8, children: [
                  ActionChip(
                    label: const Text('Generate Slogan'),
                    avatar: const Icon(Icons.bolt),
                    onPressed: () {
                      final ideas = _generateSlogans(campaignCtrl.text);
                      _showListDialog(context, 'Slogan Ideas', ideas);
                    },
                  ),
                  ActionChip(
                    label: const Text('Write Post'),
                    avatar: const Icon(Icons.notes),
                    onPressed: () {
                      final post = _generatePost(campaignCtrl.text);
                      _showTextDialog(context, 'Suggested Post', post);
                    },
                  ),
                  ActionChip(
                    label: const Text('Promo Bundle'),
                    avatar: const Icon(Icons.local_offer),
                    onPressed: () {
                      final bundles = _generateBundles(widget.app);
                      _showListDialog(context, 'Bundle Suggestions', bundles);
                    },
                  ),
                ]),
              ]),
            ),
          ),
          const SectionHeader('Inventory Watch'),
          Card(
            child: Column(
              children: invAlerts.map((i) {
                return ListTile(
                  leading: const Icon(Icons.warning_amber_rounded, color: Colors.orange),
                  title: Text(i.name),
                  subtitle: Text('Qty: ${i.quantity} • Threshold: ${i.threshold}'),
                  trailing: FilledButton(
                    onPressed: () => setState(() => i.quantity += i.threshold), // mock restock
                    child: const Text('Restock'),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  static List<String> _generateSlogans(String brief) {
    final seeds = [
      'Fast. Fresh. Unforgettable.',
      'Flavor, on your schedule.',
      'Crafted with comfort in mind.',
      'Eat bright. Feel light.',
      'From sizzle to smile.',
      'Lunch that loves you back.',
    ];
    final rnd = Random(brief.length);
    return List<String>.generate(6, (i) => seeds[(i + rnd.nextInt(3)) % seeds.length]);
  }

  static String _generatePost(String brief) {
    return 'Hey, MenuSphere fam! ⚡\n'
        'Today we’re rolling out a quick-serve lunch special—because $brief\n'
        'Grab a Firecracker Tofu Bowl or Classic Smash Burger and a Mango Lassi Cheesecake for just \$14.90.\n'
        'Order ahead, skip the line, and eat brilliant.';
  }

  static List<String> _generateBundles(AppState app) {
    // pair top savory with dessert/drink
    final savory = app.menu.where((m) => !m.tags.contains('dessert')).take(3);
    final dessert = app.menu.where((m) => m.tags.contains('dessert')).toList();
    final out = <String>[];
    for (final s in savory) {
      if (dessert.isNotEmpty) {
        out.add('${s.name} + ${dessert.first.name} → Save 10%');
      }
    }
    return out.isEmpty ? ['Add any dessert → Save 10%'] : out;
  }

  void _showListDialog(BuildContext context, String title, List<String> lines) {
    showDialog(
        context: context,
        builder: (_) => AlertDialog(
              title: Text(title),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(mainAxisSize: MainAxisSize.min, children: lines.map((e) => ListTile(title: Text(e))).toList()),
              ),
              actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
            ));
  }

  void _showTextDialog(BuildContext context, String title, String text) {
    showDialog(
        context: context,
        builder: (_) => AlertDialog(
              title: Text(title),
              content: Text(text),
              actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
            ));
  }
}

/* ===========================
   String helper
   =========================== */
extension on String {
  String capitalize() => isEmpty ? this : this[0].toUpperCase() + substring(1);
}
