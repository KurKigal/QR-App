import 'package:flutter/material.dart';

import '../../data/models/parsed_scan_content.dart';
import '../../data/models/qr_payload.dart';
import '../../data/models/scan_history_item.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  bool get isTurkish => locale.languageCode.toLowerCase() == 'tr';

  static const supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  static AppLocalizations of(BuildContext context) {
    return AppLocalizations(Localizations.localeOf(context));
  }

  String get appTitle => isTurkish
      ? 'QR Kod Okuyucu & Oluşturucu'
      : 'QR Scanner & Generator';

  String get home => isTurkish ? 'ANA SAYFA' : 'HOME';
  String get history => isTurkish ? 'GEÇMİŞ' : 'HISTORY';
  String get settings => isTurkish ? 'AYARLAR' : 'SETTINGS';
  String get back => isTurkish ? 'GERİ' : 'BACK';
  String get backHome => isTurkish ? 'ANA SAYFAYA DÖN' : 'BACK HOME';
  String get retry => isTurkish ? 'TEKRAR DENE' : 'RETRY';
  String get cancel => isTurkish ? 'İPTAL' : 'CANCEL';
  String get clear => isTurkish ? 'TEMİZLE' : 'CLEAR';
  String get delete => isTurkish ? 'SİL' : 'DELETE';
  String get edit => isTurkish ? 'DÜZENLE' : 'EDIT';

  String get homeIndex => isTurkish ? '00 / ARAÇLAR' : '00 / TOOLKIT';
  String get homeTitle => isTurkish ? 'TARA. OLUŞTUR.\nBİTTİ.' : 'SCAN. CREATE.\nDONE.';
  String get qrAndBarcode => isTurkish ? 'QR + BARKOD' : 'QR + BARCODE';
  String get scanCode => isTurkish ? 'KOD TARA' : 'SCAN A CODE';
  String get scanCodeSubtitle => isTurkish ? 'Kamera / QR + barkod' : 'Camera / QR + barcode';
  String get gallery => isTurkish ? 'GALERİ' : 'GALLERY';
  String get readFromImage => isTurkish ? 'Görselden tara' : 'Read from image';
  String get create => isTurkish ? 'OLUŞTUR' : 'CREATE';
  String get generateQrSubtitle => isTurkish ? 'QR kod oluştur' : 'Generate a QR';
  String recent(int count) => '${isTurkish ? 'SON' : 'RECENT'} / ${count.toString().padLeft(2, '0')}';
  String get viewAll => isTurkish ? 'TÜMÜNÜ GÖR' : 'VIEW ALL';
  String get noActivityYet => isTurkish ? 'HENÜZ KAYIT YOK' : 'NO ACTIVITY YET';
  String get recentEmptyDescription => isTurkish
      ? 'Taranan ve oluşturulan QR kodları burada görünür.'
      : 'Scans and generated QR codes will appear here.';
  String get historyLoadError => isTurkish ? 'GEÇMİŞ YÜKLENEMEDİ.' : 'HISTORY COULD NOT BE LOADED.';

  String get scannerIndex => isTurkish ? '01 / TARAYICI' : '01 / SCANNER';
  String get live => isTurkish ? 'CANLI' : 'LIVE';
  String get codeDetected => isTurkish ? 'KOD ALGILANDI' : 'CODE DETECTED';
  String get alignCode => isTurkish ? 'KODU HİZALA / ODAKLAMAK İÇİN DOKUN' : 'ALIGN CODE / TAP TO FOCUS';
  String get flash => isTurkish ? 'FLAŞ' : 'FLASH';
  String get flashOn => isTurkish ? 'FLAŞ AÇIK' : 'FLASH ON';
  String get cameraAccessRequired => isTurkish ? 'KAMERA İZNİ GEREKLİ' : 'CAMERA ACCESS REQUIRED';
  String get cameraUnavailable => isTurkish ? 'KAMERA KULLANILAMIYOR' : 'CAMERA UNAVAILABLE';
  String get cameraPermissionMessage => isTurkish
      ? 'QR kod taramak için kamera izni verin. İzin kalıcı olarak kapatıldıysa Android ayarlarından bu uygulama için Kamera iznini açıp tekrar deneyin.'
      : 'Allow camera access to scan QR codes. If access was permanently disabled, enable Camera for this app in Android settings, then retry.';
  String get cameraUnavailableMessage => isTurkish
      ? 'Kamera başlatılamadı. Kamerayı kullanan diğer uygulamaları kapatıp tekrar deneyin.'
      : 'The camera could not be started. Close other camera apps and retry.';
  String get retryCamera => isTurkish ? 'KAMERAYI TEKRAR DENE' : 'RETRY CAMERA';

  String get galleryIndex => isTurkish ? '02 / GALERİ' : '02 / GALLERY';
  String get readFromImageTitle => isTurkish ? 'GÖRSELDEN\nTARA.' : 'READ FROM\nIMAGE.';
  String get analyzingImage => isTurkish ? 'GÖRSEL TARANIYOR' : 'ANALYZING IMAGE';
  String get selectImageToScan => isTurkish ? 'TARAMAK İÇİN BİR GÖRSEL SEÇİN.' : 'SELECT AN IMAGE TO SCAN.';
  String get chooseAnotherImage => isTurkish ? 'BAŞKA GÖRSEL SEÇ' : 'CHOOSE ANOTHER IMAGE';
  String get noCodeInImage => isTurkish
      ? 'BU GÖRSELDE QR KOD VEYA BARKOD BULUNAMADI.'
      : 'NO QR OR BARCODE WAS FOUND IN THIS IMAGE.';
  String get imageAnalyzeError => isTurkish
      ? 'GÖRSEL TARANAMADI. BAŞKA BİR GÖRSEL DENEYİN.'
      : 'THE IMAGE COULD NOT BE ANALYZED. TRY ANOTHER IMAGE.';

  String get generatorIndex => isTurkish ? '03 / OLUŞTURUCU' : '03 / GENERATOR';
  String get createQrTitle => isTurkish ? 'QR\nOLUŞTUR.' : 'CREATE\nA QR.';
  String get selectType => isTurkish ? 'QR TÜRÜNÜ SEÇ' : 'SELECT QR TYPE';
  String get requiredField => isTurkish ? 'Gerekli' : 'Required';
  String get enterText => isTurkish ? 'Metin girin' : 'Enter text';
  String get networkSsid => isTurkish ? 'AĞ / SSID' : 'NETWORK / SSID';
  String get password => isTurkish ? 'ŞİFRE' : 'PASSWORD';
  String get passwordHint => isTurkish ? 'Şifre' : 'Password';
  String get hiddenNetworkOptional => isTurkish ? 'GİZLİ AĞ / İSTEĞE BAĞLI' : 'HIDDEN NETWORK / OPTIONAL';
  String get yesOrNo => isTurkish ? 'evet veya hayır' : 'yes or no';
  String get phone => isTurkish ? 'TELEFON' : 'PHONE';
  String get messageOptional => isTurkish ? 'MESAJ / İSTEĞE BAĞLI' : 'MESSAGE / OPTIONAL';
  String get message => isTurkish ? 'Mesaj' : 'Message';
  String get email => isTurkish ? 'E-POSTA' : 'EMAIL';
  String get subjectOptional => isTurkish ? 'KONU / İSTEĞE BAĞLI' : 'SUBJECT / OPTIONAL';
  String get subject => isTurkish ? 'Konu' : 'Subject';
  String get fullName => isTurkish ? 'AD SOYAD' : 'FULL NAME';
  String get nameSurname => isTurkish ? 'Ad Soyad' : 'Name Surname';
  String get phoneOptional => isTurkish ? 'TELEFON / İSTEĞE BAĞLI' : 'PHONE / OPTIONAL';
  String get emailOptional => isTurkish ? 'E-POSTA / İSTEĞE BAĞLI' : 'EMAIL / OPTIONAL';
  String get security => isTurkish ? 'GÜVENLİK' : 'SECURITY';
  String get openNetwork => isTurkish ? 'AÇIK' : 'OPEN';
  String get generateQr => isTurkish ? 'QR OLUŞTUR' : 'GENERATE QR';

  String resultIndex(String code) => '$code / ${isTurkish ? 'SONUÇ' : 'RESULT'}';
  String get qrReady => isTurkish ? 'QR\nHAZIR.' : 'QR\nREADY.';
  String get qrCode => isTurkish ? 'QR KODU' : 'QR CODE';
  String get qrDataCopied => isTurkish ? 'QR verisi kopyalandı.' : 'QR data copied.';
  String get qrSaved => isTurkish ? 'QR galeriye kaydedildi.' : 'QR saved to gallery.';
  String get qrSavePermissionError => isTurkish
      ? 'QR kaydedilemedi. Galeri iznini kontrol edin.'
      : 'Could not save QR. Check gallery permission.';
  String get qrSaveError => isTurkish ? 'QR görseli kaydedilemedi.' : 'Could not save QR image.';
  String get qrShared => isTurkish ? 'QR paylaşıldı.' : 'QR shared.';
  String get shareSheetError => isTurkish ? 'Paylaşım ekranı açılamadı.' : 'Could not open the share sheet.';
  String get savingPng => isTurkish ? 'PNG KAYDEDİLİYOR...' : 'SAVING PNG...';
  String get savePng => isTurkish ? 'PNG KAYDET' : 'SAVE PNG';
  String get openingShare => isTurkish ? 'PAYLAŞIM AÇILIYOR...' : 'OPENING SHARE...';
  String get sharePng => isTurkish ? 'PNG PAYLAŞ' : 'SHARE PNG';
  String get shareQrCode => isTurkish ? 'QR kodunu paylaş' : 'Share QR code';
  String get copyQrData => isTurkish ? 'QR VERİSİNİ KOPYALA' : 'COPY QR DATA';

  String detectedTitle(ScanContentType type) => '${contentTypeLabel(type)}\n${isTurkish ? 'ALGILANDI.' : 'DETECTED.'}';
  String get details => isTurkish ? 'AYRINTILAR' : 'DETAILS';
  String get copyRawData => isTurkish ? 'HAM VERİYİ KOPYALA' : 'COPY RAW DATA';
  String get scanAgain => isTurkish ? 'TEKRAR TARA' : 'SCAN AGAIN';
  String get openWebsite => isTurkish ? 'WEB SİTESİNİ AÇ' : 'OPEN WEBSITE';
  String get copyLink => isTurkish ? 'BAĞLANTIYI KOPYALA' : 'COPY LINK';
  String get callNumber => isTurkish ? 'NUMARAYI ARA' : 'CALL NUMBER';
  String get copyNumber => isTurkish ? 'NUMARAYI KOPYALA' : 'COPY NUMBER';
  String get openMessages => isTurkish ? 'MESAJLARI AÇ' : 'OPEN MESSAGES';
  String get composeEmail => isTurkish ? 'E-POSTA OLUŞTUR' : 'COMPOSE EMAIL';
  String get copyEmail => isTurkish ? 'E-POSTAYI KOPYALA' : 'COPY EMAIL';
  String get callContact => isTurkish ? 'KİŞİYİ ARA' : 'CALL CONTACT';
  String get emailContact => isTurkish ? 'KİŞİYE E-POSTA' : 'EMAIL CONTACT';
  String get copyPassword => isTurkish ? 'ŞİFREYİ KOPYALA' : 'COPY PASSWORD';
  String get copyNetworkName => isTurkish ? 'AĞ ADINI KOPYALA' : 'COPY NETWORK NAME';
  String get copyBarcode => isTurkish ? 'BARKODU KOPYALA' : 'COPY BARCODE';
  String get copyText => isTurkish ? 'METNİ KOPYALA' : 'COPY TEXT';
  String copiedToClipboard(String label) => isTurkish ? '$label panoya kopyalandı.' : '$label copied to clipboard.';
  String get rawData => isTurkish ? 'Ham veri' : 'Raw data';
  String get link => isTurkish ? 'Bağlantı' : 'Link';
  String get phoneNumber => isTurkish ? 'Telefon numarası' : 'Phone number';
  String get wifiPassword => isTurkish ? 'Wi-Fi şifresi' : 'Wi-Fi password';
  String get networkName => isTurkish ? 'Ağ adı' : 'Network name';
  String get barcode => isTurkish ? 'Barkod' : 'Barcode';
  String get text => isTurkish ? 'Metin' : 'Text';
  String get noCompatibleApp => isTurkish ? 'Uyumlu bir uygulama bulunamadı.' : 'No compatible app was found.';
  String get actionOpenError => isTurkish ? 'Bu işlem açılamadı.' : 'Could not open this action.';
  String get httpsNotice => isTurkish
      ? 'HTTPS BAĞLANTISI / AÇMADAN ÖNCE ALAN ADINI KONTROL EDİN.'
      : 'HTTPS LINK / CHECK THE DOMAIN BEFORE OPENING.';
  String get httpNotice => isTurkish
      ? 'HTTPS OLMAYAN BAĞLANTI / AÇMADAN ÖNCE ADRESİ KONTROL EDİN.'
      : 'NON-HTTPS LINK / REVIEW THE ADDRESS BEFORE OPENING.';

  String get archiveIndex => isTurkish ? '02 / ARŞİV' : '02 / ARCHIVE';
  String historyCount(int count) => '${count.toString().padLeft(2, '0')} ${isTurkish ? 'KAYIT' : 'ITEMS'}';
  String get clearHistoryQuestion => isTurkish ? 'GEÇMİŞ TEMİZLENSİN Mİ?' : 'CLEAR HISTORY?';
  String get clearHistoryDescription => isTurkish
      ? 'Kaydedilmiş tüm tarama ve QR oluşturma geçmişi silinecek.'
      : 'All stored scan and QR creation history will be removed.';
  String clearHistoryCountDescription(int count) => isTurkish
      ? 'Bu cihazda kayıtlı $count öğe silinecek. Bu işlem geri alınamaz.'
      : 'This removes all $count stored items from this device. This action cannot be undone.';
  String get all => isTurkish ? 'TÜMÜ' : 'ALL';
  String get scanned => isTurkish ? 'TARANAN' : 'SCANNED';
  String get created => isTurkish ? 'OLUŞTURULAN' : 'CREATED';
  String get clearHistoryTooltip => isTurkish ? 'Geçmişi temizle' : 'Clear history';
  String get noMatchingItems => isTurkish ? 'EŞLEŞEN KAYIT YOK' : 'NO MATCHING ITEMS';
  String get emptyArchive => isTurkish ? 'ARŞİV BOŞ' : 'EMPTY ARCHIVE';
  String get tryAnotherFilter => isTurkish ? 'Başka bir geçmiş filtresi deneyin.' : 'Try another history filter.';
  String get historyEmptyDescription => isTurkish
      ? 'Taranan ve oluşturulan QR kodları burada kaydedilir.'
      : 'Scans and generated QR codes are saved here.';
  String todayAt(String time) => '${isTurkish ? 'BUGÜN' : 'TODAY'} / $time';

  String get settingsIndex => isTurkish ? '03 / SİSTEM' : '03 / SYSTEM';
  String get preferences => isTurkish ? 'UYGULAMA TERCİHLERİ' : 'APP PREFERENCES';
  String get languageSection => isTurkish ? 'DİL' : 'LANGUAGE';
  String get turkish => 'TÜRKÇE';
  String get english => 'ENGLISH';
  String get appearance => isTurkish ? 'GÖRÜNÜM' : 'APPEARANCE';
  String get systemTheme => isTurkish ? 'SİSTEM' : 'SYSTEM';
  String get lightTheme => isTurkish ? 'AÇIK' : 'LIGHT';
  String get darkTheme => isTurkish ? 'KOYU' : 'DARK';
  String get detectionFeedback => isTurkish ? 'TARAMA GERİ BİLDİRİMİ' : 'DETECTION FEEDBACK';
  String get hapticFeedback => isTurkish ? 'TİTREŞİM' : 'HAPTIC FEEDBACK';
  String get hapticDescription => isTurkish
      ? 'Kod algılandığında kısa bir titreşim verir.'
      : 'Vibrate briefly when a code is detected.';
  String get detectionSound => isTurkish ? 'TARAMA SESİ' : 'DETECTION SOUND';
  String get soundDescription => isTurkish
      ? 'Kod algılandığında kısa bir sistem sesi çalar.'
      : 'Play a short system sound after detection.';
  String get privacyAndHistory => isTurkish ? 'GİZLİLİK VE GEÇMİŞ' : 'PRIVACY & HISTORY';
  String get adPrivacyChoices => isTurkish ? 'REKLAM GİZLİLİK SEÇENEKLERİ' : 'AD PRIVACY CHOICES';
  String get adPrivacyChoicesDescription => isTurkish
      ? 'Reklamlarla ilgili gizlilik tercihlerinizi yönetin.'
      : 'Manage your advertising privacy choices.';
  String get privacyOptionsOpenError => isTurkish
      ? 'Gizlilik seçenekleri açılamadı.'
      : 'Privacy options could not be opened.';
  String get saveActivity => isTurkish ? 'GEÇMİŞİ KAYDET' : 'SAVE ACTIVITY';
  String get saveActivityDescription => isTurkish
      ? 'Taramaları ve oluşturulan QR kodlarını bu cihazda saklar.'
      : 'Store scans and generated QR codes on this device.';
  String get clearHistory => isTurkish ? 'GEÇMİŞİ TEMİZLE' : 'CLEAR HISTORY';
  String get historyCleared => isTurkish ? 'Geçmiş temizlendi.' : 'History cleared.';
  String storedItems(int count) => isTurkish
      ? (count == 1 ? '1 kayıt saklanıyor.' : '$count kayıt saklanıyor.')
      : (count == 1 ? '1 item stored.' : '$count items stored.');
  String get preferencesSaveError => isTurkish ? 'AYARLAR KAYDEDİLEMEDİ.' : 'PREFERENCES COULD NOT BE SAVED.';

  String qrTypeLabel(QrPayloadType type) => switch (type) {
        QrPayloadType.url => 'URL',
        QrPayloadType.text => isTurkish ? 'METİN' : 'TEXT',
        QrPayloadType.wifi => 'WI-FI',
        QrPayloadType.phone => isTurkish ? 'TELEFON' : 'PHONE',
        QrPayloadType.sms => 'SMS',
        QrPayloadType.email => isTurkish ? 'E-POSTA' : 'EMAIL',
        QrPayloadType.contact => isTurkish ? 'KİŞİ' : 'CONTACT',
      };

  String contentTypeLabel(ScanContentType type) => switch (type) {
        ScanContentType.url => 'URL',
        ScanContentType.phone => isTurkish ? 'TELEFON' : 'PHONE',
        ScanContentType.sms => 'SMS',
        ScanContentType.email => isTurkish ? 'E-POSTA' : 'EMAIL',
        ScanContentType.wifi => 'WI-FI',
        ScanContentType.contact => isTurkish ? 'KİŞİ' : 'CONTACT',
        ScanContentType.barcode => isTurkish ? 'BARKOD' : 'BARCODE',
        ScanContentType.text => isTurkish ? 'METİN' : 'TEXT',
      };

  String historySourceLabel(HistoryItemSource source) => switch (source) {
        HistoryItemSource.camera => isTurkish ? 'KAMERA' : 'CAMERA',
        HistoryItemSource.gallery => isTurkish ? 'GALERİ' : 'GALLERY',
        HistoryItemSource.generated => isTurkish ? 'OLUŞTURULAN' : 'CREATED',
      };

  String scanSourceLabel(String source) {
    return source.toLowerCase() == 'gallery' ? gallery.toUpperCase() : (isTurkish ? 'KAMERA' : 'CAMERA');
  }

  String detailLabel(String key) => switch (key.toUpperCase()) {
        'FORMAT' => isTurkish ? 'FORMAT' : 'FORMAT',
        'HOST' => isTurkish ? 'ALAN ADI' : 'HOST',
        'PROTOCOL' => isTurkish ? 'PROTOKOL' : 'PROTOCOL',
        'PHONE' => isTurkish ? 'TELEFON' : 'PHONE',
        'MESSAGE' => isTurkish ? 'MESAJ' : 'MESSAGE',
        'EMAIL' => isTurkish ? 'E-POSTA' : 'EMAIL',
        'SUBJECT' => isTurkish ? 'KONU' : 'SUBJECT',
        'SSID' => 'SSID',
        'SECURITY' => isTurkish ? 'GÜVENLİK' : 'SECURITY',
        'PASSWORD' => isTurkish ? 'ŞİFRE' : 'PASSWORD',
        'HIDDEN' => isTurkish ? 'GİZLİ' : 'HIDDEN',
        'NAME' => isTurkish ? 'AD' : 'NAME',
        'ORGANIZATION' => isTurkish ? 'KURUM' : 'ORGANIZATION',
        _ => key,
      };

  String detailValue(String key, String value) {
    if (!isTurkish) return value;
    if (key.toUpperCase() == 'HIDDEN') {
      if (value.toUpperCase() == 'YES') return 'EVET';
      if (value.toUpperCase() == 'NO') return 'HAYIR';
    }
    return value;
  }
}

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
