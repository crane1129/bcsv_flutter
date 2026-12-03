import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ko.dart';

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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ko'),
  ];

  /// description
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// description
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Korean'**
  String get korean;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Sunday Sermons'**
  String get sundaySermons;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Sermon Archives'**
  String get sermonArchives;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Youtube Live'**
  String get youtubeLive;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notification;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Serving Schedule'**
  String get servingTurn;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Sunday Bulletin'**
  String get announcement;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Bible Text'**
  String get bibleText;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Sermon Text'**
  String get sermonBibleText;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Sermon Review'**
  String get sermonReview;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Daily Bible'**
  String get dailyBible;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Offering'**
  String get offering;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Upcoming Event'**
  String get upcomingEvent;

  /// description
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exit;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Bridgeway'**
  String get bridgeway;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Baptist Church'**
  String get baptistChurch;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Reimbursement'**
  String get reimbursement;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Sunday Serving Turn'**
  String get sundayServingTurn;

  /// description
  ///
  /// In en, this message translates to:
  /// **'No Internet connection. Please check the network connection.'**
  String get noInternetConnectionPleaseCheckTheNetworkConnection;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Opinion'**
  String get opinion;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Bridgeway Opinion'**
  String get bridgewayOpinion;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Please send us your opinion'**
  String get pleaseSendUsYourOpinion;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Thank You'**
  String get thankYou;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Your opinion has successfully submitted'**
  String get yourOpinionHasSuccessfullySubmitted;

  /// description
  ///
  /// In en, this message translates to:
  /// **'New Message'**
  String get newMessage;

  /// description
  ///
  /// In en, this message translates to:
  /// **'app information'**
  String get appInformation;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Language Setting'**
  String get languageSetting;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Church Reimbursement'**
  String get churchReimbursement;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Please submit your expense for church events'**
  String get pleaseSubmitYourExpenseForChurchEvents;

  /// description
  ///
  /// In en, this message translates to:
  /// **'Your submission is made anonymously'**
  String get yourSubmissionIsMadeAnonymously;

  /// description
  ///
  /// In en, this message translates to:
  /// **'The text is empty. Please enter your opinion.'**
  String get pleaseEnterYourOpinion;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Open PDF'**
  String get openPdf;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Each man should give what he has decided\nin his heart to give,\nnot reluctantly or under compulsion,\nfor God loves a cheerful giver.\n(2 Corinthians 9:7)'**
  String get offeringVerse;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Please send us your opinion\nto Bridgeway church'**
  String get opinionTitle;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Your submission is made anonymously'**
  String get opinionSubTitle;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openButtonText;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Please submit your expense for church events'**
  String get reimbursementDesc;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Mission Statement'**
  String get missionStatement;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'John 13: 34-35'**
  String get missionVerse;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Reset Messages'**
  String get initMessage;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Execute'**
  String get runButton;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Notice'**
  String get noticeTitle;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'The app is now closing.'**
  String get restartNotice;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Sunday Offering Account'**
  String get sundayOffering;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Benevolence Offering Account'**
  String get benevolenceOffering;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get prayer;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Food Prep'**
  String get foodPrep;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get wednesday_worship;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Offering Direction'**
  String get offering_direction;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'See detail information'**
  String get offering_direction_text;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Bible Reading Plan'**
  String get bible_reading_plan;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Bible Search'**
  String get bible_search;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Old Testament'**
  String get bible_old_testament;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'New Testament'**
  String get bible_new_testament;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Staff Only Menu'**
  String get staff_only_mode;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Unconfirmed Requests'**
  String get unconfirmed_opinion;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Start Chapter'**
  String get start_chapter;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Start Verse (optional)'**
  String get start_verse;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'End Chapter (optional)'**
  String get end_chapter;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'End Verse (optional)'**
  String get end_verse;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'Key Verse'**
  String get key_verse;

  /// The current language
  ///
  /// In en, this message translates to:
  /// **'A new command I give you: Love one another. As I have loved you, so you must love one another.\nBy this all men will know that you are my disciples, if you love one another.'**
  String get mission_statement_verse;

  /// Error message displayed when there is no internet connection
  ///
  /// In en, this message translates to:
  /// **'No Internet connection. Please check your network connection.'**
  String get networkErrorMessage;

  /// Message explaining automatic reconnection on disconnect screen
  ///
  /// In en, this message translates to:
  /// **'We\'ll automatically connect when your network is available, or you can try again.'**
  String get retryNetworkMessage;

  /// Loading message when checking network connection
  ///
  /// In en, this message translates to:
  /// **'Checking connection...'**
  String get checkingConnection;

  /// Button text to retry network connection
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// Info message that automatic retry is enabled
  ///
  /// In en, this message translates to:
  /// **'Auto-retry active'**
  String get autoRetryMessage;

  /// Info message that automatic retry is enabled
  ///
  /// In en, this message translates to:
  /// **'Loading data...'**
  String get dataLoading;

  /// Title for card visibility settings section
  ///
  /// In en, this message translates to:
  /// **'Card Visibility Settings'**
  String get cardVisibilitySettings;

  /// Subtitle for card visibility settings section
  ///
  /// In en, this message translates to:
  /// **'Show/Hide cards on home screen'**
  String get cardVisibilitySubtitle;

  /// Title for restart required dialog
  ///
  /// In en, this message translates to:
  /// **'Restart Required'**
  String get restartRequiredTitle;

  /// Message for restart required dialog
  ///
  /// In en, this message translates to:
  /// **'Please restart the app to apply home screen layout changes.'**
  String get restartRequiredMessage;

  /// Button text to restart the app immediately
  ///
  /// In en, this message translates to:
  /// **'Restart Now'**
  String get restartNow;

  /// Button text to restart the app later
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get restartLater;

  /// Bible Keyword Search Button Text
  ///
  /// In en, this message translates to:
  /// **'Bible Keyword'**
  String get keywordSearch;

  /// Key Verse Text
  ///
  /// In en, this message translates to:
  /// **'Key Verse'**
  String get keyVerse;

  /// vision and direction
  ///
  /// In en, this message translates to:
  /// **'The Vision and Direction of Our Church'**
  String get vision_direction;

  /// description
  ///
  /// In en, this message translates to:
  /// **'• Mnistry centered on the Word and disciple training\n• Evangelization of youth in Silicon Valley/campuses\n• A community that shares life together\n• Encouragement of personal faith growth and commitment'**
  String get vision_direction_content;

  /// Title for message upload screen
  ///
  /// In en, this message translates to:
  /// **'Upload Message'**
  String get uploadMessage;

  /// Header title for message upload form
  ///
  /// In en, this message translates to:
  /// **'Upload New Message'**
  String get uploadMessageTitle;

  /// Subtitle for message upload form
  ///
  /// In en, this message translates to:
  /// **'Post announcements and news for the church.'**
  String get uploadMessageSubtitle;

  /// Label for message title field
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get messageTitle;

  /// Label for message content field
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get messageContent;

  /// Label for category dropdown
  ///
  /// In en, this message translates to:
  /// **'Select Category'**
  String get selectCategory;

  /// Label for start date picker
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDateLabel;

  /// Label for end date picker
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get endDateLabel;

  /// Label for external link field
  ///
  /// In en, this message translates to:
  /// **'External Link'**
  String get externalLinkLabel;

  /// Success message after upload
  ///
  /// In en, this message translates to:
  /// **'Message uploaded successfully'**
  String get uploadSuccess;

  /// Status text when image is attached
  ///
  /// In en, this message translates to:
  /// **'Image attached'**
  String get imageAttached;

  /// Placeholder text for image attachment
  ///
  /// In en, this message translates to:
  /// **'Attach Image (optional)'**
  String get attachImageOptional;

  /// Title for message management screen
  ///
  /// In en, this message translates to:
  /// **'Manage Messages'**
  String get manageMessages;

  /// Title for edit message form
  ///
  /// In en, this message translates to:
  /// **'Edit Message'**
  String get editMessage;

  /// Update button label
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// Success message after updating
  ///
  /// In en, this message translates to:
  /// **'Update Successful'**
  String get updateSuccess;

  /// Empty state message for message management
  ///
  /// In en, this message translates to:
  /// **'Select a message to edit'**
  String get selectMessageToEdit;

  /// Header title for staff options card in settings
  ///
  /// In en, this message translates to:
  /// **'Staff Options'**
  String get staffOptions;

  /// Subtitle for staff options card header
  ///
  /// In en, this message translates to:
  /// **'Staff authentication required'**
  String get staffOptionsSubtitle;

  /// Title for staff message manage toggle
  ///
  /// In en, this message translates to:
  /// **'Manage Messages'**
  String get staffMessageManagement;

  /// Subtitle for staff message manage toggle
  ///
  /// In en, this message translates to:
  /// **'Show menu for uploading, editing and deleting message cards'**
  String get staffMessageManagementSubtitle;

  /// Title for staff opinion review toggle
  ///
  /// In en, this message translates to:
  /// **'Unconfirmed Opinion Review'**
  String get staffOpinionReview;

  /// Subtitle for staff opinion review toggle
  ///
  /// In en, this message translates to:
  /// **'Show menu for reviewing newly submitted opinions'**
  String get staffOpinionReviewSubtitle;

  /// Bottom tab label for Home
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// Bottom tab label for Bible/Word
  ///
  /// In en, this message translates to:
  /// **'Word'**
  String get tabWord;

  /// Bottom tab label for News
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get tabNews;

  /// Bottom tab label for More
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get tabMore;

  /// Section header for home quick action tiles
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get sectionQuickActions;

  /// Section header for yearly key verse card
  ///
  /// In en, this message translates to:
  /// **'Key Verse'**
  String get yearKeyVerse;

  /// Subtitle for the More tab header
  ///
  /// In en, this message translates to:
  /// **'My activity · Settings · Info'**
  String get moreTabSubtitle;

  /// Section header for activity items on More tab
  ///
  /// In en, this message translates to:
  /// **'My Activity'**
  String get sectionMyActivity;

  /// Section header for settings items on More tab
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get sectionSettings;

  /// Section header for staff-only items on More tab
  ///
  /// In en, this message translates to:
  /// **'Staff only'**
  String get sectionStaffOnly;

  /// Tag label for items that open in external browser
  ///
  /// In en, this message translates to:
  /// **'External browser'**
  String get tagExternalBrowser;

  /// Subtitle for the News tab header
  ///
  /// In en, this message translates to:
  /// **'Weekly bulletins · Campaigns · Live worship'**
  String get newsTabSubtitle;

  /// Subtitle for new message menu item
  ///
  /// In en, this message translates to:
  /// **'Registration · Baptism and campaign banners'**
  String get newMessageSubtitle;

  /// Subtitle for announcement menu item
  ///
  /// In en, this message translates to:
  /// **'Weekly worship order and notices (by date)'**
  String get announcementSubtitle;

  /// Subtitle for YouTube Live menu item
  ///
  /// In en, this message translates to:
  /// **'Live Sunday worship streaming'**
  String get youtubeLiveSubtitle;

  /// Subtitle for sermon archives menu item
  ///
  /// In en, this message translates to:
  /// **'Watch past sermon videos'**
  String get sermonArchivesSubtitle;

  /// Tag label for items that open in webview
  ///
  /// In en, this message translates to:
  /// **'In-app webview'**
  String get tagInAppWebview;

  /// Subtitle for the Word tab header
  ///
  /// In en, this message translates to:
  /// **'Bible text · Key verse · Search'**
  String get wordTabSubtitle;

  /// Section header for search items on Word tab
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get sectionSearch;

  /// Subtitle for key verse menu item
  ///
  /// In en, this message translates to:
  /// **'Key verse · Church vision & direction'**
  String get keyVerseSubtitle;

  /// Subtitle for daily Bible menu item
  ///
  /// In en, this message translates to:
  /// **'Daily Bible text'**
  String get dailyBibleSubtitle;

  /// Subtitle for sermon Bible text menu item
  ///
  /// In en, this message translates to:
  /// **'Sermon text archive by date'**
  String get sermonBibleTextSubtitle;

  /// Subtitle for Bible search menu item
  ///
  /// In en, this message translates to:
  /// **'Find by book · chapter · verse'**
  String get bibleSearchSubtitle;

  /// Subtitle for keyword search menu item
  ///
  /// In en, this message translates to:
  /// **'Search by word or phrase'**
  String get keywordSearchSubtitle;

  /// Title for name onboarding screen
  ///
  /// In en, this message translates to:
  /// **'What\'s your name?'**
  String get onboardingTitle;

  /// Subtitle for name onboarding screen
  ///
  /// In en, this message translates to:
  /// **'We\'ll show your weekly serving schedule'**
  String get onboardingSubtitle;

  /// Label for name selection
  ///
  /// In en, this message translates to:
  /// **'Select your name'**
  String get onboardingSelectName;

  /// Skip button on onboarding
  ///
  /// In en, this message translates to:
  /// **'Set up later'**
  String get onboardingSkip;

  /// Confirm button on onboarding
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get onboardingConfirm;

  /// Search hint for name list
  ///
  /// In en, this message translates to:
  /// **'Search name'**
  String get onboardingSearchHint;

  /// Help text when name not found in list
  ///
  /// In en, this message translates to:
  /// **'Not in the list? Type your name manually'**
  String get onboardingNoMatch;

  /// Settings label for user name
  ///
  /// In en, this message translates to:
  /// **'My Name'**
  String get settingsMyName;

  /// Placeholder when no name is set
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get settingsMyNameNotSet;

  /// Home card title for serving duty
  ///
  /// In en, this message translates to:
  /// **'My Serving Duty'**
  String get myServingDuty;

  /// Message when user has no serving duty
  ///
  /// In en, this message translates to:
  /// **'No serving duty this week'**
  String get noServingDuty;

  /// Tab label for this week serving turn
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get servingTabThisWeek;

  /// Badge label when the serving turn's Sunday has passed but duties are still active
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get servingTabCurrent;

  /// Tab label for upcoming serving turns
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get servingTabUpcoming;

  /// Badge label for user's serving turn
  ///
  /// In en, this message translates to:
  /// **'My Turn'**
  String get servingMyTurnBadge;

  /// Empty state for this week tab
  ///
  /// In en, this message translates to:
  /// **'No serving schedule this week'**
  String get servingNoThisWeek;

  /// Empty state for upcoming tab
  ///
  /// In en, this message translates to:
  /// **'No upcoming serving schedule'**
  String get servingNoUpcoming;

  /// Section header for past bulletins
  ///
  /// In en, this message translates to:
  /// **'Past Bulletins'**
  String get announcementPastSection;

  /// Button to show more announcement content
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get announcementShowMore;

  /// Section header for announcement content
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get announcementContent;

  /// Label for preacher in announcement card
  ///
  /// In en, this message translates to:
  /// **'Preacher'**
  String get announcementPreacherLabel;

  /// Label for prayer in announcement card
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get announcementPrayerLabel;

  /// Section header for language setting
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageSection;

  /// Section header for theme setting
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsThemeSection;

  /// Light theme option label
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// Light theme option description
  ///
  /// In en, this message translates to:
  /// **'Bright background, default theme'**
  String get settingsThemeLightDesc;

  /// Dark theme option label
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// Dark theme option description
  ///
  /// In en, this message translates to:
  /// **'Dark background, suitable for night use'**
  String get settingsThemeDarkDesc;

  /// Sepia theme option label
  ///
  /// In en, this message translates to:
  /// **'Sepia'**
  String get settingsThemeSepia;

  /// Sepia theme option description
  ///
  /// In en, this message translates to:
  /// **'Paper-toned warmth, ideal for extended reading'**
  String get settingsThemeSepiaDesc;

  /// Section header for staff options
  ///
  /// In en, this message translates to:
  /// **'Staff Options'**
  String get settingsStaffSection;

  /// Footer note for staff options section
  ///
  /// In en, this message translates to:
  /// **'This section is only visible for staff accounts. Turning on a toggle will show the menu in the More tab.'**
  String get settingsStaffFooter;

  /// Title for staff message upload toggle
  ///
  /// In en, this message translates to:
  /// **'Upload Message'**
  String get staffMessageUpload;

  /// Subtitle for staff message upload toggle
  ///
  /// In en, this message translates to:
  /// **'Show menu for posting new message cards'**
  String get staffMessageUploadSubtitle;

  /// Title for new message list screen
  ///
  /// In en, this message translates to:
  /// **'News Updates'**
  String get newMessageScreenTitle;

  /// Subtitle for new message list screen
  ///
  /// In en, this message translates to:
  /// **'Stay updated on campaigns and events including member registration and baptism.'**
  String get newMessageScreenSubtitle;

  /// Button to view message details or external link
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get newMessageDetailButton;

  /// Info text when viewing today's daily Bible
  ///
  /// In en, this message translates to:
  /// **'This is today\'s reading, so \'next\' navigation is disabled.'**
  String get dailyBibleTodayInfo;

  /// Footer note explaining daily Bible layout
  ///
  /// In en, this message translates to:
  /// **'Each day has one reading displayed on a single card, so there is no \'load more\' — simply scroll to view all content.'**
  String get dailyBibleFooterNote;

  /// Empty state message for daily Bible
  ///
  /// In en, this message translates to:
  /// **'No daily Bible text available for this date.'**
  String get dailyBibleNoContent;

  /// Subtitle for keyword search screen AppBar
  ///
  /// In en, this message translates to:
  /// **'Search freely by word or phrase, not by book·chapter·verse'**
  String get keywordSearchScreenSubtitle;

  /// Header label for keyword search results section
  ///
  /// In en, this message translates to:
  /// **'Search Results'**
  String get keywordSearchResultHeader;

  /// Result count label for keyword search
  ///
  /// In en, this message translates to:
  /// **'{count} results'**
  String keywordSearchResultCount(int count);

  /// Footer hint for keyword search screen
  ///
  /// In en, this message translates to:
  /// **'If you know the exact verse number, you can find it directly in \'Bible Search\' by book, chapter, and verse.'**
  String get keywordSearchFooterNote;

  /// Empty state for keyword search
  ///
  /// In en, this message translates to:
  /// **'No search results found.'**
  String get keywordSearchNoResults;

  /// Validation message for empty keyword search
  ///
  /// In en, this message translates to:
  /// **'Please enter a keyword'**
  String get keywordSearchEmptyHint;

  /// Snackbar message when verse is copied
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get keywordSearchCopied;

  /// Hero title for offering screen
  ///
  /// In en, this message translates to:
  /// **'Giving Together'**
  String get offeringHeroTitle;

  /// Zelle instruction info banner on offering screen
  ///
  /// In en, this message translates to:
  /// **'In the Zelle app (or your bank app\'s Zelle feature), enter the email address below as the recipient and send. Tap the email to copy.'**
  String get offeringZelleInfo;

  /// Section header for offering accounts
  ///
  /// In en, this message translates to:
  /// **'Offering Accounts'**
  String get offeringAccountSection;

  /// Title for sunday offering card
  ///
  /// In en, this message translates to:
  /// **'Sunday Offering'**
  String get offeringSundayTitle;

  /// Subtitle for sunday offering card
  ///
  /// In en, this message translates to:
  /// **'Weekly worship offering'**
  String get offeringSundaySubtitle;

  /// Title for benevolence offering card
  ///
  /// In en, this message translates to:
  /// **'Benevolence Offering'**
  String get offeringBenevolenceTitle;

  /// Subtitle for benevolence offering card
  ///
  /// In en, this message translates to:
  /// **'Helping neighbors · Special funds (e.g., disaster relief)'**
  String get offeringBenevolenceSubtitle;

  /// Footer note for offering screen
  ///
  /// In en, this message translates to:
  /// **'If there is a special offering that week (e.g., disaster relief), it will be announced separately in the weekly bulletin.'**
  String get offeringFooterNote;

  /// Snackbar message when offering email is copied
  ///
  /// In en, this message translates to:
  /// **'Email address copied'**
  String get offeringCopied;

  /// AppBar title for sermon text list screen
  ///
  /// In en, this message translates to:
  /// **'Sermon Text'**
  String get sermonTextScreenTitle;

  /// Hint text for sermon text search field
  ///
  /// In en, this message translates to:
  /// **'Search by sermon title or verse'**
  String get sermonTextSearchHint;

  /// All-months filter chip label
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get sermonTextAllMonths;

  /// Month chip label with number
  ///
  /// In en, this message translates to:
  /// **'Month {month}'**
  String sermonTextMonthSuffix(int month);

  /// Sunday label for sermon date
  ///
  /// In en, this message translates to:
  /// **'(Sun)'**
  String get sermonTextSunday;

  /// Footer note for sermon text list
  ///
  /// In en, this message translates to:
  /// **'Tap an item to view the full sermon text with Copy and PDF options.'**
  String get sermonTextFooterNote;

  /// Section header for main Bible text in detail
  ///
  /// In en, this message translates to:
  /// **'Main Text'**
  String get sermonTextMainSection;

  /// Section header for reference text in detail
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get sermonTextRefSection;

  /// Section header for review question in detail
  ///
  /// In en, this message translates to:
  /// **'Word Review'**
  String get sermonTextReviewSection;

  /// Snackbar message when sermon text is copied
  ///
  /// In en, this message translates to:
  /// **'Sermon text copied'**
  String get sermonTextCopied;

  /// Subtitle for bible search screen AppBar
  ///
  /// In en, this message translates to:
  /// **'Find by exact book, chapter, and verse'**
  String get bibleSearchScreenSubtitle;

  /// Hint for book dropdown when nothing selected
  ///
  /// In en, this message translates to:
  /// **'Select a book'**
  String get bibleSearchBookHint;

  /// Info text below book dropdown
  ///
  /// In en, this message translates to:
  /// **'When no book is selected, a light gray \"Select a book\" placeholder is shown — it\'s clearly distinct from a selected value (dark text).'**
  String get bibleSearchBookInfo;

  /// Section header for verse range inputs
  ///
  /// In en, this message translates to:
  /// **'Range (optional)'**
  String get bibleSearchRangeSection;

  /// Header for bible search results
  ///
  /// In en, this message translates to:
  /// **'Search Results'**
  String get bibleSearchResultHeader;

  /// Label for start chapter field
  ///
  /// In en, this message translates to:
  /// **'Start Ch.'**
  String get bibleSearchStartChapter;

  /// Label for start verse field
  ///
  /// In en, this message translates to:
  /// **'Start V.'**
  String get bibleSearchStartVerse;

  /// Label for end chapter field
  ///
  /// In en, this message translates to:
  /// **'End Ch.'**
  String get bibleSearchEndChapter;

  /// Label for end verse field
  ///
  /// In en, this message translates to:
  /// **'End V.'**
  String get bibleSearchEndVerse;

  /// AppBar title and submit button label for opinion screen
  ///
  /// In en, this message translates to:
  /// **'Send Feedback'**
  String get opinionScreenTitle;

  /// Title of anonymous info banner on opinion screen
  ///
  /// In en, this message translates to:
  /// **'You can submit anonymously'**
  String get opinionAnonymousTitle;

  /// Description of anonymous info banner on opinion screen
  ///
  /// In en, this message translates to:
  /// **'Only leave your name and email below if you need a reply. If you don\'t, no information will be stored.'**
  String get opinionAnonymousDesc;

  /// Label for category selection section
  ///
  /// In en, this message translates to:
  /// **'What would you like to share?'**
  String get opinionCategoryQuestion;

  /// Category chip label for suggestion
  ///
  /// In en, this message translates to:
  /// **'Suggestion'**
  String get opinionCategorySuggestion;

  /// Category chip label for praise
  ///
  /// In en, this message translates to:
  /// **'Praise'**
  String get opinionCategoryPraise;

  /// Category chip label for inquiry
  ///
  /// In en, this message translates to:
  /// **'Inquiry'**
  String get opinionCategoryInquiry;

  /// Category chip label for complaint
  ///
  /// In en, this message translates to:
  /// **'Complaint'**
  String get opinionCategoryComplaint;

  /// Label for message content section
  ///
  /// In en, this message translates to:
  /// **'Content (required)'**
  String get opinionContentLabel;

  /// Hint text for message content field
  ///
  /// In en, this message translates to:
  /// **'Feel free to share any feedback...'**
  String get opinionContentHint;

  /// Section label for reply contact fields
  ///
  /// In en, this message translates to:
  /// **'Receive a reply (optional)'**
  String get opinionReplySection;

  /// Hint text under reply section label
  ///
  /// In en, this message translates to:
  /// **'Leave empty for fully anonymous submission'**
  String get opinionReplyHint;

  /// Hint for name field in opinion form
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get opinionNameLabel;

  /// Hint for email field in opinion form
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get opinionEmailLabel;

  /// Section label for photo attachment
  ///
  /// In en, this message translates to:
  /// **'Attach photo (optional)'**
  String get opinionPhotoSection;

  /// Label for photo picker button
  ///
  /// In en, this message translates to:
  /// **'Select photo'**
  String get opinionPhotoSelect;

  /// Note about HEIC file conversion in image picker
  ///
  /// In en, this message translates to:
  /// **'HEIC files will be auto-converted to JPEG'**
  String get opinionHeicNote;

  /// Privacy note about EXIF data removal
  ///
  /// In en, this message translates to:
  /// **'Location and device info (EXIF) in photos are automatically removed on upload.'**
  String get opinionExifNote;

  /// Error message when opinion submission fails
  ///
  /// In en, this message translates to:
  /// **'Submission failed. Please try again.'**
  String get opinionSubmitError;

  /// Snackbar message when attached image is removed
  ///
  /// In en, this message translates to:
  /// **'Image removed'**
  String get opinionImageRemoved;

  /// Section header for opinion form
  ///
  /// In en, this message translates to:
  /// **'Write Opinion'**
  String get opinionFormTitle;

  /// Label for category dropdown in opinion form
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get opinionCategoryLabel;

  /// Label for message field in opinion form
  ///
  /// In en, this message translates to:
  /// **'Message (required)'**
  String get opinionMessageLabel;

  /// Label for app name in about screen
  ///
  /// In en, this message translates to:
  /// **'App Name'**
  String get aboutAppNameLabel;

  /// Label for package name in about screen
  ///
  /// In en, this message translates to:
  /// **'Package'**
  String get aboutPackageLabel;

  /// Label for app version in about screen
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get aboutVersionLabel;

  /// Label for build number in about screen
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get aboutBuildLabel;

  /// Label for developer in about screen
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get aboutDeveloperLabel;

  /// Button label to check for app updates
  ///
  /// In en, this message translates to:
  /// **'Check for Update'**
  String get aboutCheckUpdate;

  /// Empty state when no key verse for selected year
  ///
  /// In en, this message translates to:
  /// **'No key verse found for {year}'**
  String keyVerseNoData(int year);

  /// Section header for quick actions settings
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get settingsQuickActionsSection;

  /// Footer note for quick actions settings
  ///
  /// In en, this message translates to:
  /// **'Choose which quick action buttons to show on the home screen. Tap an item to swap it in.'**
  String get settingsQuickActionsFooter;

  /// Title for quick action replace bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Which item would you like to replace?'**
  String get quickActionReplaceTitle;

  /// Button to expand truncated message text
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get readMore;

  /// Button to collapse expanded message text
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLess;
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
      <String>['en', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
