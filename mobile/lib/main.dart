import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_service.dart';
import 'models.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FarmMarketApp());
}

class FarmMarketApp extends StatefulWidget {
  const FarmMarketApp({super.key});

  @override
  State<FarmMarketApp> createState() => _FarmMarketAppState();
}

class _FarmMarketAppState extends State<FarmMarketApp> {
  Locale _locale = const Locale('en');
  bool _languageLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final language = prefs.getString('app_language') ?? 'en';
    if (!mounted) return;
    setState(() {
      _locale = Locale(language);
      _languageLoaded = true;
    });
  }

  Future<void> _changeLanguage(String language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', language);
    if (!mounted) return;
    setState(() => _locale = Locale(language));
  }

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF245C45);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FarmMarket Connect',
      locale: _locale,
      supportedLocales: const [Locale('en'), Locale('te')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        scaffoldBackgroundColor: const Color(0xFFF5F7F3),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF5F7F3),
          foregroundColor: Color(0xFF183D30),
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFFE7ECE6)),
          ),
        ),
      ),
      home: _languageLoaded
          ? HomeScreen(onChangeLanguage: _changeLanguage)
          : const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
    );
  }
}

class _DashboardData {
  final Map<String, dynamic> status;
  final List<MarketPrice> prices;
  final List<dynamic> markets;
  final List<dynamic> crops;

  const _DashboardData(
    this.status,
    this.prices,
    this.markets,
    this.crops,
  );
}

class HomeScreen extends StatefulWidget {
  final Future<void> Function(String) onChangeLanguage;

  const HomeScreen({super.key, required this.onChangeLanguage});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService api = ApiService();

  int tab = 0;
  String? selectedMarket;
  String? selectedCrop;
  late Future<_DashboardData> future;

  @override
  void initState() {
    super.initState();
    future = _load();
  }

  Future<_DashboardData> _load() async {
    final values = await Future.wait<Object>([
      api.getStatus(),
      api.getPrices(),
      api.getMarkets(),
      api.getCrops(),
    ]);

    return _DashboardData(
      values[0] as Map<String, dynamic>,
      values[1] as List<MarketPrice>,
      values[2] as List<dynamic>,
      values[3] as List<dynamic>,
    );
  }

  void _refresh() {
    setState(() => future = _load());
  }

  void _openPrices({String? market, String? crop}) {
    setState(() {
      if (market != null) selectedMarket = market;
      if (crop != null) selectedCrop = crop;
      tab = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.appTitle,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 19,
              ),
            ),
            Text(
              l.appSubtitle,
              style: const TextStyle(fontSize: 11, color: Colors.black54),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: l.language,
            icon: const Icon(Icons.language),
            onSelected: widget.onChangeLanguage,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'en',
                child: Row(children: [const Text('EN  '), Text(l.english)]),
              ),
              PopupMenuItem(
                value: 'te',
                child: Row(children: [const Text('తె  '), Text(l.telugu)]),
              ),
            ],
          ),
          IconButton(
            tooltip: l.refresh,
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder<_DashboardData>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _ErrorPanel(
              message: snapshot.error.toString(),
              retry: _refresh,
            );
          }

          final data = snapshot.data!;

          return IndexedStack(
            index: tab,
            children: [
              _Dashboard(
                data: data,
                onPrices: () => setState(() => tab = 1),
              ),
              _PricesPage(
                prices: data.prices,
                markets: data.markets,
                crops: data.crops,
                selectedMarket: selectedMarket,
                selectedCrop: selectedCrop,
                onMarketChanged: (value) =>
                    setState(() => selectedMarket = value),
                onCropChanged: (value) => setState(() => selectedCrop = value),
                onClear: () => setState(() {
                  selectedMarket = null;
                  selectedCrop = null;
                }),
              ),
              _MarketsPage(
                markets: data.markets,
                crops: data.crops,
                onMarketTap: (name) => _openPrices(market: name),
                onCropTap: (name) => _openPrices(crop: name),
              ),
              const _ProfitPage(),
            ],
          );
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (value) => setState(() => tab = value),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.space_dashboard_outlined),
            label: l.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.show_chart),
            label: l.prices,
          ),
          NavigationDestination(
            icon: const Icon(Icons.storefront_outlined),
            label: l.markets,
          ),
          NavigationDestination(
            icon: const Icon(Icons.calculate_outlined),
            label: l.profit,
          ),
        ],
      ),
    );
  }
}

class _Dashboard extends StatelessWidget {
  final _DashboardData data;
  final VoidCallback onPrices;

  const _Dashboard({required this.data, required this.onPrices});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final sorted = sortPricesNewestFirst(data.prices);
    final count = data.status['total_records'] ?? data.prices.length;
    final latest =
        sorted.isEmpty ? l.notAvailable : _formatDate(sorted.first.arrivalDate);
    final latestPrices = sorted.take(4).toList();

    final officialCount = data.prices.where(isOfficialGovernmentRecord).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [Color(0xFF245C45), Color(0xFF39785A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.knowYourMarket,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                l.reviewObservations,
                style: const TextStyle(color: Colors.white70, height: 1.4),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                title: l.priceRecords,
                value: '$count',
                icon: Icons.receipt_long,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                title: l.marketsCovered,
                value: '${data.markets.length}',
                icon: Icons.location_on_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                title: l.cropsCovered,
                value: '${data.crops.length}',
                icon: Icons.grass,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                title: l.latestRecord,
                value: latest,
                icon: Icons.calendar_month,
                compact: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _Notice(
          title: 'Data source coverage',
          body: '$officialCount observations are identified as coming from '
              'the official data.gov.in API. Other records are historical '
              'dataset observations. Price units remain unverified.',
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l.recentObservations,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(onPressed: onPrices, child: Text(l.viewAll)),
          ],
        ),
        if (latestPrices.isEmpty)
          Text(l.noPrices)
        else
          ...latestPrices.map((price) => _PriceTile(price: price)),
        const SizedBox(height: 14),
        const _Notice(
          title: 'Important price information',
          body: 'These are dated market observations, not live quotes. '
              'Government API records and historical records are identified '
              'separately. The price unit has not been verified, so do not '
              'assume that prices are per quintal.',
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final bool compact;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: const Color(0xFF39785A)),
              const SizedBox(height: 12),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: compact ? 14 : 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                title,
                style: const TextStyle(color: Colors.black54, fontSize: 12),
              ),
            ],
          ),
        ),
      );
}

class _PricesPage extends StatelessWidget {
  final List<MarketPrice> prices;
  final List<dynamic> markets;
  final List<dynamic> crops;
  final String? selectedMarket;
  final String? selectedCrop;
  final ValueChanged<String?> onMarketChanged;
  final ValueChanged<String?> onCropChanged;
  final VoidCallback onClear;

  const _PricesPage({
    required this.prices,
    required this.markets,
    required this.crops,
    required this.selectedMarket,
    required this.selectedCrop,
    required this.onMarketChanged,
    required this.onCropChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    final marketNames = markets
        .map((item) => item['market']?.toString() ?? '')
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList()
      ..sort();

    final cropNames = crops
        .map((item) => item['name']?.toString() ?? '')
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList()
      ..sort();

    final filtered = sortPricesNewestFirst(prices.where((price) {
      final marketMatches =
          selectedMarket == null || price.market == selectedMarket;
      final cropMatches =
          selectedCrop == null || price.commodity == selectedCrop;
      return marketMatches && cropMatches;
    }).toList());

    final latestDate =
        filtered.isEmpty ? null : _formatDate(filtered.first.arrivalDate);

    final officialCount = filtered.where(isOfficialGovernmentRecord).length;
    final historicalCount = filtered.length - officialCount;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l.marketPrices,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        const Text(
          'Market price observations from available government and '
          'historical data sources.',
        ),
        const SizedBox(height: 14),
        _FilterDropdown(
          label: 'Market',
          hint: 'All markets',
          value: selectedMarket,
          values: marketNames,
          onChanged: onMarketChanged,
        ),
        const SizedBox(height: 10),
        _FilterDropdown(
          label: 'Crop',
          hint: 'All crops',
          value: selectedCrop,
          values: cropNames,
          onChanged: onCropChanged,
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed:
                selectedMarket == null && selectedCrop == null ? null : onClear,
            icon: const Icon(Icons.filter_alt_off),
            label: const Text('Clear filters'),
          ),
        ),
        if (latestDate != null)
          _Notice(
            title: 'Latest observation in this selection',
            body: '$latestDate is the newest arrival date among the '
                'records currently loaded for this selection. '
                'It is not a live market quote.',
          ),
        const SizedBox(height: 8),
        if (filtered.isEmpty)
          const _EmptyPanel(
            title: 'No matching observations',
            message: 'Try another market or crop. The database may not '
                'contain records for this combination.',
          )
        else ...[
          Text(
            '${filtered.length} observations  •  $officialCount official API'
            '  •  $historicalCount historical',
            style: const TextStyle(
              color: Colors.black54,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          ...filtered.map((price) => _PriceTile(price: price)),
        ],
        const SizedBox(height: 12),
        const _Notice(
          title: 'Data reliability and units',
          body: 'Official API records are identified separately from '
              'historical third-party dataset records. The source of a '
              'record does not guarantee that every field has been '
              'independently checked. Price units are currently unverified. '
              'Do not assume the amount is per quintal.',
        ),
      ],
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  final String label;
  final String hint;
  final String? value;
  final List<String> values;
  final ValueChanged<String?> onChanged;

  const _FilterDropdown({
    required this.label,
    required this.hint,
    required this.value,
    required this.values,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final safeValue = values.contains(value) ? value : null;

    return DropdownButtonFormField<String?>(
      value: safeValue,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: Colors.white,
      ),
      items: [
        DropdownMenuItem<String?>(
          value: null,
          child: Text(hint),
        ),
        ...values.map(
          (name) => DropdownMenuItem<String?>(
            value: name,
            child: Text(name, overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
      onChanged: onChanged,
    );
  }
}

class _PriceTile extends StatelessWidget {
  final MarketPrice price;

  const _PriceTile({required this.price});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final official = isOfficialGovernmentRecord(price);

    final modal = price.modalPrice == null
        ? l.notRecorded
        : NumberFormat('#,##0.00').format(price.modalPrice);

    final sourceLabel =
        official ? 'Official government API' : 'Historical dataset';

    final unitLabel = price.unitStatus ?? 'Unverified';

    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 9,
        ),
        title: Text(
          price.market,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${price.commodity} • ${_formatDate(price.arrivalDate)}',
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  Icon(
                    official ? Icons.verified_outlined : Icons.history,
                    size: 14,
                    color: official ? const Color(0xFF245C45) : Colors.black54,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      sourceLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color:
                            official ? const Color(0xFF245C45) : Colors.black54,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                '${l.unit}: $unitLabel',
                style: const TextStyle(fontSize: 11),
              ),
              if (price.variety != null && price.variety!.isNotEmpty)
                Text(
                  'Variety: ${price.variety}',
                  style: const TextStyle(fontSize: 11),
                ),
              if (price.grade != null && price.grade!.isNotEmpty)
                Text(
                  'Grade: ${price.grade}',
                  style: const TextStyle(fontSize: 11),
                ),
            ],
          ),
        ),
        isThreeLine: false,
        trailing: SizedBox(
          width: 104,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹$modal',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              Text(
                l.modalPrice,
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.black54,
                ),
              ),
              const Text(
                'Unit unverified',
                style: TextStyle(fontSize: 9, color: Colors.deepOrange),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MarketsPage extends StatelessWidget {
  final List<dynamic> markets;
  final List<dynamic> crops;
  final ValueChanged<String> onMarketTap;
  final ValueChanged<String> onCropTap;

  const _MarketsPage({
    required this.markets,
    required this.crops,
    required this.onMarketTap,
    required this.onCropTap,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l.marketsAndCrops,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        const Text('Tap a market or crop to view its available observations.'),
        const SizedBox(height: 16),
        Text(
          l.markets,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        ...markets.map((market) {
          final name = market['market']?.toString() ?? '';

          return Card(
            child: ListTile(
              leading: const Icon(Icons.store_mall_directory_outlined),
              title: Text(name),
              subtitle: Text('${market['district']}, ${market['state']}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: name.isEmpty ? null : () => onMarketTap(name),
            ),
          );
        }),
        const SizedBox(height: 16),
        Text(
          l.cropCategories,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        ...crops.map((crop) {
          final name = crop['name']?.toString() ?? '';

          return Card(
            child: ListTile(
              leading: const Icon(Icons.grass),
              title: Text(name),
              subtitle: Text('${crop['record_count'] ?? 0} ${l.observations}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: name.isEmpty ? null : () => onCropTap(name),
            ),
          );
        }),
      ],
    );
  }
}

class _ProfitPage extends StatefulWidget {
  const _ProfitPage();

  @override
  State<_ProfitPage> createState() => _ProfitPageState();
}

class _ProfitPageState extends State<_ProfitPage> {
  final quantity = TextEditingController();
  final price = TextEditingController();
  final transport = TextEditingController(text: '0');
  final labour = TextEditingController(text: '0');
  final other = TextEditingController(text: '0');

  String? result;

  double? _parse(TextEditingController controller) =>
      double.tryParse(controller.text.trim());

  void _calculate() {
    final l = AppLocalizations.of(context)!;
    final q = _parse(quantity);
    final p = _parse(price);
    final t = _parse(transport);
    final lab = _parse(labour);
    final o = _parse(other);

    if (q == null ||
        p == null ||
        t == null ||
        lab == null ||
        o == null ||
        q <= 0 ||
        p < 0 ||
        t < 0 ||
        lab < 0 ||
        o < 0) {
      setState(() => result = l.invalidInput);
      return;
    }

    final gross = q * p;
    final costs = t + lab + o;

    setState(() {
      result = '${l.grossRevenue}: ₹${gross.toStringAsFixed(2)}\n'
          '${l.totalCosts}: ₹${costs.toStringAsFixed(2)}\n'
          '${l.estimatedBalance}: ₹${(gross - costs).toStringAsFixed(2)}';
    });
  }

  @override
  void dispose() {
    quantity.dispose();
    price.dispose();
    transport.dispose();
    labour.dispose();
    other.dispose();
    super.dispose();
  }

  Widget _field(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l.profitCalculator,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(l.profitDisclaimer),
        const SizedBox(height: 18),
        _field(l.quantityUnit, quantity),
        _field(l.expectedPriceUnit, price),
        _field(l.transportCost, transport),
        _field(l.labourCost, labour),
        _field(l.otherCosts, other),
        FilledButton.icon(
          onPressed: _calculate,
          icon: const Icon(Icons.calculate),
          label: Text(l.calculate),
        ),
        if (result != null) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                result!,
                style: const TextStyle(
                  height: 1.7,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  final String title;
  final String body;

  const _Notice({required this.title, required this.body});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: const Color(0xFFEAF1E9),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF245C45),
              ),
            ),
            const SizedBox(height: 5),
            Text(body, style: const TextStyle(height: 1.4)),
          ],
        ),
      );
}

class _EmptyPanel extends StatelessWidget {
  final String title;
  final String message;

  const _EmptyPanel({required this.title, required this.message});

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              const Icon(Icons.search_off, size: 34, color: Colors.black45),
              const SizedBox(height: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text(message, textAlign: TextAlign.center),
            ],
          ),
        ),
      );
}

class _ErrorPanel extends StatelessWidget {
  final String message;
  final VoidCallback retry;

  const _ErrorPanel({required this.message, required this.retry});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 42, color: Colors.black45),
            const SizedBox(height: 12),
            Text(
              l.connectionError,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 14),
            FilledButton(onPressed: retry, child: Text(l.tryAgain)),
          ],
        ),
      ),
    );
  }
}

/// Supports ISO dates (yyyy-MM-dd) and API-style dates (dd/MM/yyyy).
DateTime? _parseArrivalDate(String value) {
  final cleaned = value.trim();

  final iso = DateTime.tryParse(cleaned);
  if (iso != null) return iso;

  for (final separator in ['/', '-']) {
    final parts = cleaned.split(separator);
    if (parts.length != 3) continue;

    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);

    if (day == null || month == null || year == null) continue;

    final parsed = DateTime(year, month, day);
    if (parsed.year == year && parsed.month == month && parsed.day == day) {
      return parsed;
    }
  }

  return null;
}

List<MarketPrice> sortPricesNewestFirst(List<MarketPrice> prices) {
  final result = List<MarketPrice>.from(prices);

  result.sort((a, b) {
    final dateA = _parseArrivalDate(a.arrivalDate);
    final dateB = _parseArrivalDate(b.arrivalDate);

    if (dateA == null && dateB == null) return 0;
    if (dateA == null) return 1;
    if (dateB == null) return -1;

    return dateB.compareTo(dateA);
  });

  return result;
}

bool isOfficialGovernmentRecord(MarketPrice price) {
  final status = (price.verificationStatus ?? '').toLowerCase();

  return status.contains('official government api') ||
      status.contains('data.gov.in');
}

String _formatDate(String value) {
  final parsed = _parseArrivalDate(value);
  if (parsed == null) return value;
  return DateFormat('dd MMM yyyy').format(parsed);
}
