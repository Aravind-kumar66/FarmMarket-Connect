// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FarmMarket Connect';

  @override
  String get appSubtitle => 'Market information for better decisions';

  @override
  String get home => 'Home';

  @override
  String get prices => 'Prices';

  @override
  String get markets => 'Markets';

  @override
  String get profit => 'Profit';

  @override
  String get refresh => 'Refresh';

  @override
  String get knowYourMarket => 'Know your market.';

  @override
  String get reviewObservations =>
      'Review available crop-price observations across markets.';

  @override
  String get priceRecords => 'Price records';

  @override
  String get totalRecords => 'Total Records';

  @override
  String get marketsCovered => 'Markets covered';

  @override
  String get cropsCovered => 'Crop labels';

  @override
  String get latestRecord => 'Latest record';

  @override
  String get recentObservations => 'Recent observations';

  @override
  String get viewAll => 'View all';

  @override
  String get noPrices => 'No price observations are available yet.';

  @override
  String get dataStatus => 'Data status';

  @override
  String get historicalDataNotice =>
      'These are historical records from the loaded dataset, not live market quotes. Price units are still being verified.';

  @override
  String get priceUnitUnverified => 'Price unit is unverified';

  @override
  String get marketPrices => 'Market prices';

  @override
  String get historicalObservations =>
      'Historical observations available in the database.';

  @override
  String get noRecords => 'No records found.';

  @override
  String get notRecorded => 'Not recorded';

  @override
  String get unknown => 'Unknown';

  @override
  String get unit => 'Unit';

  @override
  String get modalPrice => 'Modal price';

  @override
  String get marketsAndCrops => 'Markets & crops';

  @override
  String get cropCategories => 'Crop categories';

  @override
  String get observations => 'observations';

  @override
  String get profitCalculator => 'Profit calculator';

  @override
  String get profitDisclaimer =>
      'Enter your own expected sale price and costs. This is an estimate, not a guaranteed return.';

  @override
  String get quantity => 'Quantity';

  @override
  String get quantityUnit => 'Quantity (quintals)';

  @override
  String get expectedPrice => 'Expected price';

  @override
  String get expectedPriceUnit => 'Expected price per quintal (₹)';

  @override
  String get transportCost => 'Transport cost (₹)';

  @override
  String get labourCost => 'Labour cost (₹)';

  @override
  String get otherCosts => 'Other costs (₹)';

  @override
  String get calculate => 'Calculate';

  @override
  String get invalidInput => 'Enter a valid quantity and expected price.';

  @override
  String get grossRevenue => 'Gross revenue';

  @override
  String get totalCosts => 'Total costs';

  @override
  String get estimatedBalance => 'Estimated balance';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get telugu => 'తెలుగు';

  @override
  String get connectionError => 'Could not connect to FarmMarket Connect';

  @override
  String get tryAgain => 'Try again';

  @override
  String get notAvailable => 'Not available';
}
