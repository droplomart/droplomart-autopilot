import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

// Droplomart Autopilot — Claude idea: teal/mustard office, Owner/Manager/
// Employee login, order pipeline, team performance, workflow reports.
const teal = Color(0xFF0E7C7B);
const tealDark = Color(0xFF0A4F5C);
const mustard = Color(0xFFE8A93D);
const ink = Color(0xFF17323F);
const bg = Color(0xFFF4F7F7);

void main() => runApp(const AutopilotApp());

class AutopilotApp extends StatelessWidget {
  const AutopilotApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Droplomart Autopilot',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: teal, secondary: mustard),
        scaffoldBackgroundColor: bg,
        appBarTheme: const AppBarTheme(
          backgroundColor: tealDark,
          foregroundColor: Colors.white,
        ),
      ),
      home: const RootPage(),
    );
  }
}

const statuses = [
  'নতুন',
  'Assign হয়েছে',
  'Call Confirm',
  'Courier Booking',
  'Shipped',
  'Delivered',
  'Cancelled',
  'Returned',
];
const statusColors = [
  Color(0xFF1976D2),
  Color(0xFF7B1FA2),
  Color(0xFFEF6C00),
  Color(0xFF00838F),
  Color(0xFF1565C0),
  Color(0xFF2E7D32),
  Color(0xFFC62828),
  Color(0xFF6D4C41),
];
const modules = [
  ('ওয়েবসাইট সিকিউরিটি', Icons.shield),
  ('Supplier নতুন প্রোডাক্ট', Icons.inventory_2),
  ('Google Search Console', Icons.search),
  ('SEO / Performance', Icons.speed),
  ('অর্ডার Confirm ও Transfer', Icons.swap_horiz),
  ('Steadfast Tracking', Icons.local_shipping),
  ('Facebook Ads', Icons.campaign),
];

class Order {
  Order({
    required this.id,
    required this.customer,
    required this.phone,
    required this.address,
    required this.product,
    required this.amount,
    this.status = 0,
    this.assignee = '',
    this.courier = 'Steadfast',
    this.tracking = '',
    this.remarks = '',
  });
  String id, customer, phone, address, product, assignee, courier, tracking, remarks;
  int amount, status;
  Map<String, dynamic> toJson() => {
        'id': id, 'customer': customer, 'phone': phone, 'address': address,
        'product': product, 'amount': amount, 'status': status,
        'assignee': assignee, 'courier': courier, 'tracking': tracking,
        'remarks': remarks,
      };
  factory Order.fromJson(Map<String, dynamic> j) => Order(
        id: j['id'] as String,
        customer: j['customer'] as String,
        phone: j['phone'] as String,
        address: j['address'] as String? ?? '',
        product: j['product'] as String,
        amount: (j['amount'] as num).toInt(),
        status: (j['status'] as num?)?.toInt() ?? 0,
        assignee: j['assignee'] as String? ?? '',
        courier: j['courier'] as String? ?? 'Steadfast',
        tracking: j['tracking'] as String? ?? '',
        remarks: j['remarks'] as String? ?? '',
      );
}

class Report {
  Report(this.module, this.problem, this.action, this.state, this.backup);
  String module, problem, action, state;
  bool backup; // true = backup রাখা আছে, approve হলে delete
  Map<String, dynamic> toJson() => {
        'module': module, 'problem': problem, 'action': action,
        'state': state, 'backup': backup,
      };
  factory Report.fromJson(Map<String, dynamic> j) => Report(
        j['module'] as String,
        j['problem'] as String? ?? '',
        j['action'] as String? ?? '',
        j['state'] as String? ?? '',
        j['backup'] as bool? ?? false,
      );
}

class Store extends ChangeNotifier {
  String role = '';
  String name = '';
  List<Order> orders = [];
  List<String> team = [];
  List<Report> reports = [];
  bool loaded = false;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    role = p.getString('role') ?? '';
    name = p.getString('name') ?? '';
    team = p.getStringList('team') ?? [];
    final o = p.getString('orders');
    if (o != null) {
      orders = (jsonDecode(o) as List)
          .map((e) => Order.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    final r = p.getString('reports');
    if (r != null) {
      reports = (jsonDecode(r) as List)
          .map((e) => Report.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      reports = [
        Report('SEO / Performance', 'Homepage Performance score দেখাচ্ছিল না (NO_LCP)',
            'Hero/carousel fix live', 'Mobile 89, Desktop 94', false),
        Report('Google Search Console', '5xx error 12টা',
            'Validation চলছে', 'Indexed 118 / Not indexed 169', false),
        Report('Facebook Ads', 'Ad account এখনো তৈরি হয়নি',
            'Wife-এর ফোন থেকে Business + ad account তৈরি বাকি', 'Spend হয়নি', false),
      ];
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('role', role);
    await p.setString('name', name);
    await p.setStringList('team', team);
    await p.setString('orders', jsonEncode(orders.map((e) => e.toJson()).toList()));
    await p.setString('reports', jsonEncode(reports.map((e) => e.toJson()).toList()));
    notifyListeners();
  }
}

final store = Store();

class RootPage extends StatefulWidget {
  const RootPage({super.key});
  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  @override
  void initState() {
    super.initState();
    store.addListener(_refresh);
    store.load();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    store.removeListener(_refresh);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!store.loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return store.role.isEmpty ? const LoginPage() : const HomePage();
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  String role = 'Owner';
  final nameCtl = TextEditingController(text: 'Md Rasel');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset('assets/office.jpg', fit: BoxFit.cover),
            ),
            const SizedBox(height: 20),
            const Text('Droplomart Autopilot',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: ink)),
            const Text('অর্ডার, টিম আর workflow — সব এক জায়গায়',
                style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 20),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'Owner', label: Text('Owner'), icon: Icon(Icons.star)),
                ButtonSegment(value: 'Manager', label: Text('Manager'), icon: Icon(Icons.manage_accounts)),
                ButtonSegment(value: 'Employee', label: Text('Employee'), icon: Icon(Icons.person)),
              ],
              selected: {role},
              onSelectionChanged: (s) => setState(() => role = s.first),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: nameCtl,
              decoration: const InputDecoration(
                  labelText: 'আপনার নাম', border: OutlineInputBorder()),
            ),
            if (role == 'Employee' && store.team.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  for (final t in store.team)
                    ActionChip(label: Text(t), onPressed: () => nameCtl.text = t),
                ],
              ),
            ],
            const SizedBox(height: 18),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                  backgroundColor: mustard,
                  foregroundColor: ink,
                  padding: const EdgeInsets.all(16)),
              onPressed: () async {
                store.role = role;
                store.name = nameCtl.text.trim().isEmpty ? role : nameCtl.text.trim();
                await store.save();
              },
              icon: const Icon(Icons.login),
              label: const Text('Login করুন', style: TextStyle(fontSize: 17)),
            ),
          ],
        ),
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
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [
      const DashboardPage(),
      const OrdersPage(),
      const TeamPage(),
      const WorkflowPage(),
      const ReportsPage(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text('Autopilot • ${store.name} (${store.role})'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              store.role = '';
              await store.save();
            },
          ),
        ],
      ),
      body: pages[tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'হোম'),
          NavigationDestination(icon: Icon(Icons.receipt_long), label: 'অর্ডার'),
          NavigationDestination(icon: Icon(Icons.groups), label: 'টিম'),
          NavigationDestination(icon: Icon(Icons.account_tree), label: 'Workflow'),
          NavigationDestination(icon: Icon(Icons.assignment), label: 'Report'),
        ],
      ),
    );
  }
}

Widget statCard(String label, String value, IconData icon, Color color) {
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: Colors.black54)),
        ],
      ),
    ),
  );
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});
  @override
  Widget build(BuildContext context) {
    final o = store.orders;
    int count(int s) => o.where((e) => e.status == s).length;
    final delivered = count(5);
    final revenue = o.where((e) => e.status == 5).fold(0, (a, e) => a + e.amount);
    final finished = delivered + count(6) + count(7);
    final rate = finished == 0 ? '—' : '${(delivered * 100 / finished).round()}%';
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('আসসালামু আলাইকুম, ${store.name}',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: ink)),
        const Text('আজকের Droplomart অবস্থা', style: TextStyle(color: Colors.black54)),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.35,
          children: [
            statCard('মোট অর্ডার', '${o.length}', Icons.receipt_long, teal),
            statCard('নতুন / Call বাকি', '${count(0) + count(1)}', Icons.call, Colors.orange),
            statCard('Confirmed', '${count(2)}', Icons.verified, Colors.green),
            statCard('Shipped', '${count(4)}', Icons.local_shipping, Colors.blue),
            statCard('Delivered আয়', '৳$revenue', Icons.payments, mustard),
            statCard('Delivery success', rate, Icons.trending_up, tealDark),
          ],
        ),
        const SizedBox(height: 16),
        const Text('টিম Performance',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        if (store.team.isEmpty)
          const Card(
              child: ListTile(
                  leading: Icon(Icons.groups),
                  title: Text('টিম খালি'),
                  subtitle: Text('টিম tab থেকে লোক যোগ করুন'))),
        for (final t in store.team)
          Card(
            child: ListTile(
              leading: CircleAvatar(
                  backgroundColor: teal,
                  child: Text(t.isEmpty ? '?' : t[0].toUpperCase(),
                      style: const TextStyle(color: Colors.white))),
              title: Text(t),
              subtitle: Text(
                  'Assign: ${o.where((e) => e.assignee == t).length} • Confirmed: ${o.where((e) => e.assignee == t && e.status >= 2 && e.status <= 5).length} • Cancelled: ${o.where((e) => e.assignee == t && e.status == 6).length}'),
            ),
          ),
      ],
    );
  }
}

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});
  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  int filter = -1;

  Future<void> _launch(Uri uri) async {
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('খোলা যায়নি')));
      }
    }
  }

  void _addOrder() {
    final customer = TextEditingController();
    final phone = TextEditingController();
    final address = TextEditingController();
    final product = TextEditingController();
    final amount = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('নতুন অর্ডার'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: customer, decoration: const InputDecoration(labelText: 'Customer নাম')),
            TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'মোবাইল নম্বর')),
            TextField(controller: address, decoration: const InputDecoration(labelText: 'ঠিকানা')),
            TextField(controller: product, decoration: const InputDecoration(labelText: 'প্রোডাক্ট')),
            TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'টাকা (COD)')),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('বাদ')),
          FilledButton(
            onPressed: () async {
              final dup = store.orders.any((e) => e.phone == phone.text.trim());
              store.orders.insert(
                0,
                Order(
                  id: 'DROPLO${3295 + store.orders.length}',
                  customer: customer.text.trim(),
                  phone: phone.text.trim(),
                  address: address.text.trim(),
                  product: product.text.trim(),
                  amount: int.tryParse(amount.text.trim()) ?? 0,
                ),
              );
              await store.save();
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted && dup) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('⚠️ এই নম্বরে আগের অর্ডার আছে (duplicate)')));
              }
              setState(() {});
            },
            child: const Text('যোগ করুন'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var list = store.orders;
    if (store.role == 'Employee') {
      list = list.where((e) => e.assignee == store.name).toList();
    }
    if (filter >= 0) list = list.where((e) => e.status == filter).toList();
    return Scaffold(
      floatingActionButton: store.role == 'Employee'
          ? null
          : FloatingActionButton.extended(
              onPressed: _addOrder,
              backgroundColor: mustard,
              foregroundColor: ink,
              icon: const Icon(Icons.add),
              label: const Text('অর্ডার'),
            ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(8),
              children: [
                ChoiceChip(
                    label: const Text('সব'),
                    selected: filter == -1,
                    onSelected: (_) => setState(() => filter = -1)),
                for (var i = 0; i < statuses.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                        label: Text(statuses[i]),
                        selected: filter == i,
                        onSelected: (_) => setState(() => filter = i)),
                  ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('কোনো অর্ডার নেই'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 90),
                    itemCount: list.length,
                    itemBuilder: (ctx, i) {
                      final e = list[i];
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Expanded(
                                    child: Text('${e.id} • ${e.customer}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold, fontSize: 16))),
                                Chip(
                                  label: Text(statuses[e.status],
                                      style: const TextStyle(color: Colors.white)),
                                  backgroundColor: statusColors[e.status],
                                ),
                              ]),
                              Text('${e.product} • ৳${e.amount}'),
                              Text('${e.phone} • ${e.address}',
                                  style: const TextStyle(color: Colors.black54)),
                              if (e.assignee.isNotEmpty) Text('Assign: ${e.assignee}'),
                              if (e.tracking.isNotEmpty)
                                Text('Tracking: ${e.tracking}',
                                    style: const TextStyle(color: teal)),
                              if (e.remarks.isNotEmpty) Text('Note: ${e.remarks}'),
                              const SizedBox(height: 8),
                              Wrap(spacing: 8, runSpacing: 4, children: [
                                OutlinedButton.icon(
                                  onPressed: () => _launch(Uri.parse('tel:${e.phone}')),
                                  icon: const Icon(Icons.call, size: 18),
                                  label: const Text('Call'),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () => _launch(Uri.parse(
                                      'https://wa.me/88${e.phone}?text=${Uri.encodeComponent('আসসালামু আলাইকুম, Droplomart থেকে আপনার অর্ডার ${e.id} confirm করতে চাই।')}')),
                                  icon: const Icon(Icons.chat, size: 18),
                                  label: const Text('WhatsApp'),
                                ),
                                if (store.role != 'Employee' && store.team.isNotEmpty)
                                  PopupMenuButton<String>(
                                    child: const Chip(
                                        avatar: Icon(Icons.person_add, size: 18),
                                        label: Text('Assign')),
                                    onSelected: (t) async {
                                      e.assignee = t;
                                      if (e.status == 0) e.status = 1;
                                      await store.save();
                                      setState(() {});
                                    },
                                    itemBuilder: (_) => [
                                      for (final t in store.team)
                                        PopupMenuItem(value: t, child: Text(t)),
                                    ],
                                  ),
                                if (e.status < 5)
                                  FilledButton(
                                    onPressed: () async {
                                      e.status++;
                                      await store.save();
                                      setState(() {});
                                    },
                                    child: Text('পরের ধাপ: ${statuses[e.status + 1]}'),
                                  ),
                                PopupMenuButton<int>(
                                  child: const Chip(label: Text('Status বদলান')),
                                  onSelected: (s) async {
                                    e.status = s;
                                    await store.save();
                                    setState(() {});
                                  },
                                  itemBuilder: (_) => [
                                    for (var s = 0; s < statuses.length; s++)
                                      PopupMenuItem(value: s, child: Text(statuses[s])),
                                  ],
                                ),
                              ]),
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

class TeamPage extends StatefulWidget {
  const TeamPage({super.key});
  @override
  State<TeamPage> createState() => _TeamPageState();
}

class _TeamPageState extends State<TeamPage> {
  final ctl = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('টিম', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const Text('Employee যোগ করলে login screen-এ নাম আসবে। Employee শুধু নিজের assign অর্ডার দেখবে, দাম বদলাতে/ডিলিট করতে পারবে না।',
            style: TextStyle(color: Colors.black54)),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
            child: TextField(
              controller: ctl,
              decoration: const InputDecoration(
                  labelText: 'Employee নাম', border: OutlineInputBorder()),
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(
            onPressed: () async {
              final t = ctl.text.trim();
              if (t.isEmpty || store.team.contains(t)) return;
              store.team.add(t);
              ctl.clear();
              await store.save();
              setState(() {});
            },
            child: const Text('যোগ'),
          ),
        ]),
        const SizedBox(height: 14),
        for (final t in store.team)
          Card(
            child: ListTile(
              leading: CircleAvatar(
                  backgroundColor: mustard,
                  child: Text(t[0].toUpperCase(), style: const TextStyle(color: ink))),
              title: Text(t),
              subtitle: Text(
                  'অর্ডার: ${store.orders.where((e) => e.assignee == t).length}'),
              trailing: store.role == 'Owner'
                  ? IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        store.team.remove(t);
                        await store.save();
                        setState(() {});
                      },
                    )
                  : null,
            ),
          ),
      ],
    );
  }
}

class WorkflowPage extends StatelessWidget {
  const WorkflowPage({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Workflow Agent',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const Text('প্রতি ৬ ঘণ্টায় নিজে নিজে check হবে। সমস্যা পেলে আগে backup, তারপর Claude code দিয়ে fix, report এখানে জমা হবে।',
            style: TextStyle(color: Colors.black54)),
        const SizedBox(height: 14),
        for (final m in modules)
          Card(
            child: ListTile(
              leading: CircleAvatar(
                  backgroundColor: teal,
                  child: Icon(m.$2, color: Colors.white)),
              title: Text(m.$1),
              subtitle: Text(() {
                for (final r in store.reports) {
                  if (r.module == m.$1) return r.state;
                }
                return 'Check বাকি';
              }()),
              trailing: const Icon(Icons.chevron_right),
            ),
          ),
      ],
    );
  }
}

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});
  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('সব Report',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        if (store.reports.isEmpty) const Text('কোনো report নেই'),
        for (final r in store.reports)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.module,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, color: tealDark)),
                  const SizedBox(height: 6),
                  Text('সমস্যা: ${r.problem}'),
                  Text('করা হয়েছে: ${r.action}'),
                  Text('এখন: ${r.state}'),
                  if (r.backup) ...[
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: mustard, foregroundColor: ink),
                      onPressed: () async {
                        r.backup = false;
                        await store.save();
                        setState(() {});
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                              content: Text('ঠিক আছে — backup delete-এর নির্দেশ দেওয়া হয়েছে')));
                        }
                      },
                      icon: const Icon(Icons.check),
                      label: const Text('ঠিক আছে, ব্যাকআপ ডিলিট করো'),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}
