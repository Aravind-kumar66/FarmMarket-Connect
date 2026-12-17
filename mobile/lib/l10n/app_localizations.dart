import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_te.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('te')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'FarmMarket Connect'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Market information for better decisions'**
  String get appSubtitle;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @prices.
  ///
  /// In en, this message translates to:
  /// **'Prices'**
  String get prices;

  /// No description provided for @markets.
  ///
  /// In en, this message translates to:
  /// **'Markets'**
  String get markets;

  /// No description provided for @profit.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get profit;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @knowYourMarket.
  ///
  /// In en, this message translates to:
  /// **'Know your market.'**
  String get knowYourMarket;

  /// No description provided for @reviewObservations.
  ///
  /// In en, this message translates to:
  /// **'Review available crop-price observations across markets.'**
  String get reviewObservations;

  /// No description provided for @priceRecords.
  ///
  /// In en, this message translates to:
  /// **'Price records'**
  String get priceRecords;

  /// No description provided for @totalRecords.
  ///
  /// In en, this message translates to:
  /// **'Total Records'**
  String get totalRecords;

  /// No description provided for @marketsCovered.
  ///
  /// In en, this message translates to:
  /// **'Markets covered'**
  String get marketsCovered;

  /// No description provided for @cropsCovered.
  ///
  /// In en, this message translates to:
  /// **'Crop labels'**
  String get cropsCovered;

  /// No description provided for @latestRecord.
  ///
  /// In en, this message translates to:
  /// **'Latest record'**
  String get latestRecord;

  /// No description provided for @recentObservations.
  ///
  /// In en, this message translates to:
  /// **'Recent observations'**
  String get recentObservations;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @noPrices.
  ///
  /// In en, this message translates to:
  /// **'No price observations are available yet.'**
  String get noPrices;

  /// No description provided for @dataStatus.
  ///
  /// In en, this message translates to:
  /// **'Data status'**
  String get dataStatus;

  /// No description provided for @historicalDataNotice.
  ///
  /// In en, this message translates to:
  /// **'These are historical records from the loaded dataset, not live market quotes. Price units are still being verified.'**
  String get historicalDataNotice;

  /// No description provided for @priceUnitUnverified.
  ///
  /// In en, this message translates to:
  /// **'Price unit is unverified'**
  String get priceUnitUnverified;

  /// No description provided for @marketPrices.
  ///
  /// In en, this message translates to:
  /// **'Market prices'**
  String get marketPrices;

  /// No description provided for @historicalObservations.
  ///
  /// In en, this message translates to:
  /// **'Historical observations available in the database.'**
  String get historicalObservations;

  /// No description provided for @noRecords.
  ///
  /// In en, this message translates to:
  /// **'No records found.'**
  String get noRecords;

  /// No description provided for @notRecorded.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get notRecorded;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @modalPrice.
  ///
  /// In en, this message translates to:
  /// **'Modal price'**
  String get modalPrice;

  /// No description provided for @marketsAndCrops.
  ///
  /// In en, this message translates to:
  /// **'Markets & crops'**
  String get marketsAndCrops;

  /// No description provided for @cropCategories.
  ///
  /// In en, this message translates to:
  /// **'Crop categories'**
  String get cropCategories;

  /// No description provided for @observations.
  ///
  /// In en, this message translates to:
  /// **'observations'**
  String get observations;

  /// No description provided for @profitCalculator.
  ///
  /// In en, this message translates to:
  /// **'Profit calculator'**
  String get profitCalculator;

  /// No description provided for @profitDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Enter your own expected sale price and costs. This is an estimate, not a guaranteed return.'**
  String get profitDisclaimer;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @quantityUnit.
  ///
  /// In en, this message translates to:
  /// **'Quantity (quintals)'**
  String get quantityUnit;

  /// No description provided for @expectedPrice.
  ///
  /// In en, this message translates to:
  /// **'Expected price'**
  String get expectedPrice;

  /// No description provided for @expectedPriceUnit.
  ///
  /// In en, this message translates to:
  /// **'Expected price per quintal (₹)'**
  String get expectedPriceUnit;

  /// No description provided for @transportCost.
  ///
  /// In en, this message translates to:
  /// **'Transport cost (₹)'**
  String get transportCost;

  /// No description provided for @labourCost.
  ///
  /// In en, this message translates to:
  /// **'Labour cost (₹)'**
  String get labourCost;

  /// No description provided for @otherCosts.
  ///
  /// In en, this message translates to:
  /// **'Other costs (₹)'**
  String get otherCosts;

  /// No description provided for @calculate.
  ///
  /// In en, this message translates to:
  /// **'Calculate'**
  String get calculate;

  /// No description provided for @invalidInput.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid quantity and expected price.'**
  String get invalidInput;

  /// No description provided for @grossRevenue.
  ///
  /// In en, this message translates to:
  /// **'Gross revenue'**
  String get grossRevenue;

  /// No description provided for @totalCosts.
  ///
  /// In en, this message translates to:
  /// **'Total costs'**
  String get totalCosts;

  /// No description provided for @estimatedBalance.
  ///
  /// In en, this message translates to:
  /// **'Estimated balance'**
  String get estimatedBalance;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @telugu.
  ///
  /// In en, this message translates to:
  /// **'తెలుగు'**
  String get telugu;

  /// No description provided for @connectionError.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to FarmMarket Connect'**
  String get connectionError;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get notAvailable;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'te'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
