import 'package:material_ui/material_ui.dart';

import 'models/studio_models.dart';
import 'screens/copy_editor_screen.dart';
import 'screens/products_screen.dart';
import 'screens/prompt_studio_screen.dart';
import 'screens/tracker_tools_screen.dart';
import 'services/native_bridge.dart';

void main() {
  runApp(const FashionMotionStudioApp());
}

class FashionMotionStudioApp extends StatelessWidget {
  const FashionMotionStudioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Motion Fashion Studio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD84B8A),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFFFF8FB),
      ),
      home: const StudioHomePage(),
    );
  }
}

class StudioHomePage extends StatefulWidget {
  const StudioHomePage({super.key});

  @override
  State<StudioHomePage> createState() => _StudioHomePageState();
}

class _StudioHomePageState extends State<StudioHomePage> {
  final _storage = StudioStorage();
  int _tabIndex = 0;
  int _selectedProductIndex = 0;
  List<FashionProduct> _products = FashionProduct.seedDefaults();
  List<DayChecklistItem> _checklist = DayChecklistItem.seed30Days();
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final loadedProducts = await _storage.loadProducts();
    final loadedChecklist = await _storage.loadChecklist();
    if (!mounted) return;
    setState(() {
      _products = loadedProducts;
      _checklist = loadedChecklist;
      _selectedProductIndex = 0;
      _initialized = true;
    });
  }

  void _saveProduct(FashionProduct product) {
    setState(() {
      final idx = _products.indexWhere((p) => p.code == product.code);
      if (idx >= 0) {
        _products[idx] = product;
        _selectedProductIndex = idx;
      } else {
        _products.add(product);
        _selectedProductIndex = _products.length - 1;
      }
    });
    _storage.saveProducts(_products);
  }

  void _deleteProduct(int index) {
    if (_products.length <= 1) return;
    setState(() {
      _products.removeAt(index);
      if (_selectedProductIndex >= _products.length) {
        _selectedProductIndex = _products.length - 1;
      }
    });
    _storage.saveProducts(_products);
  }

  void _updateChecklistDay(DayChecklistItem updated) {
    setState(() {
      final idx = _checklist.indexWhere((d) => d.day == updated.day);
      if (idx >= 0) {
        _checklist[idx] = updated;
      }
    });
    _storage.saveChecklist(_checklist);
  }

  @override
  Widget build(BuildContext context) {
    final activeProduct = _products[_selectedProductIndex.clamp(0, _products.length - 1)];

    final screens = [
      ProductsScreen(
        products: _products,
        selectedIndex: _selectedProductIndex,
        onSelectProduct: (idx) => setState(() => _selectedProductIndex = idx),
        onSaveProduct: _saveProduct,
        onDeleteProduct: _deleteProduct,
      ),
      PromptStudioScreen(product: activeProduct),
      CopyEditorScreen(product: activeProduct),
      TrackerToolsScreen(
        checklist: _checklist,
        onUpdateDay: _updateChecklistDay,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Motion Fashion Studio',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Text(
              'SKU Aktif: ${activeProduct.code} • ${activeProduct.name}',
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
        actions: [
          if (!_initialized)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2_rounded),
            label: 'Produk',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome_rounded),
            label: 'Prompt AI',
          ),
          NavigationDestination(
            icon: Icon(Icons.video_settings_outlined),
            selectedIcon: Icon(Icons.video_settings_rounded),
            label: 'Copy & 9:16',
          ),
          NavigationDestination(
            icon: Icon(Icons.task_alt_outlined),
            selectedIcon: Icon(Icons.task_alt_rounded),
            label: '30 Hari & Ref',
          ),
        ],
      ),
    );
  }
}
