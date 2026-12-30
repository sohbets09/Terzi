

import 'package:flutter/cupertino.dart' show CupertinoLocalizations;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  // Context olmayan yerlerde (bildirim, storage) kullanmak için
  static AppLocalizations forLocale(Locale locale) => AppLocalizations(locale);

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  // Flutter'ın kendi paketi Türkmence (tk) bilmiyor. tk seçilince Material/Widgets/Cupertino
  // metinleri (tarih seçici, geri butonu vb.) Türkçe'den alınır, böylece uygulama çökmez.
  // Rusça (ru) ve Türkçe (tr) Flutter'da zaten destekleniyor.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = [
    delegate,
    _TkMaterialDelegate(),
    _TkWidgetsDelegate(),
    _TkCupertinoDelegate(),
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  static const List<Locale> supportedLocales = [Locale('tr'), Locale('tk'), Locale('ru'), Locale('en')];

  // Ay adları (istatistik için)
  static const Map<String, List<String>> _aylar = {
    'en': ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'],
    'tr': ['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'],
    'tk': ['Ýanwar', 'Fewral', 'Mart', 'Aprel', 'Maý', 'Iýun', 'Iýul', 'Awgust', 'Sentýabr', 'Oktýabr', 'Noýabr', 'Dekabr'],
    'ru': ['Январь', 'Февраль', 'Март', 'Апрель', 'Май', 'Июнь', 'Июль', 'Август', 'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь'],
  };
  static const Map<String, List<String>> _aylarKisa = {
    'en': ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
    'tr': ['Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz', 'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'],
    'tk': ['Ýan', 'Few', 'Mar', 'Apr', 'Maý', 'Iýn', 'Iýl', 'Awg', 'Sen', 'Okt', 'Noý', 'Dek'],
    'ru': ['Янв', 'Фев', 'Мар', 'Апр', 'Май', 'Июн', 'Июл', 'Авг', 'Сен', 'Окт', 'Ноя', 'Дек'],
  };

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'appName': 'Tailor Measurement Book', 'settings': 'Settings', 'profile': 'Profile', 'measurements': 'Measurements',
      'clothes': 'Garments', 'folders': 'Folders', 'allLists': 'All Lists', 'folder': 'Folder',
      'list': 'List', 'addFolder': 'Add Folder', 'addList': 'Add List', 'newPerson': 'New Person (Folder)',
      'personName': 'Name', 'newClothing': 'New List (Garment)', 'clothingName': 'List Name', 'save': 'Save',
      'cancel': 'Cancel', 'add': 'Add', 'edit': 'Edit', 'delete': 'Delete',
      'rename': 'Rename', 'search': 'Search...', 'noFolders': 'No folders yet', 'noLists': 'No lists yet',
      'theme': 'Theme', 'light': 'Light', 'dark': 'Dark', 'system': 'System',
      'language': 'Language', 'turkish': 'Turkish', 'turkmen': 'Turkmen', 'measurementsTemplate': 'Measurement Template',
      'deleteMeasurement': 'Deleting Measurements', 'swipe': 'Swipe to delete', 'button': 'Show delete button', 'both': 'Both',
      'phone': 'Phone', 'address': 'Address', 'date': 'Date', 'daysRemaining': 'days left',
      'daysLate': 'days late', 'today': 'Due today!', 'tomorrow': 'Due tomorrow', 'history': 'History',
      'addMeasurement': 'Add One Measurement', 'addGroup': 'Add New Group', 'selectGroup': 'Add to which group?', 'otherGroup': 'Other',
      'photo': 'Photo', 'addPhoto': 'Add Photo', 'changePhoto': 'Change Photo', 'shopName': 'Shop Name',
      'shopPhone': 'Shop Phone', 'shopAddress': 'Shop Address', 'notSpecified': 'Not specified', 'filterNew': 'Newest',
      'filterOld': 'Oldest', 'filterDate': 'Delivery Date', 'welcome': 'Welcome!', 'welcomeDesc': 'Split your measurements into groups. Every tailor takes measurements differently.',
      'saveAndStart': 'Save and Start', 'noMeasurements': 'No measurements', 'noMeasurementsYet': 'You have not added any measurements yet', 'hintMath': 'Tip: you can type calculations like 92+2 (+, −, ×, ÷)',
      'addMeasurementToThisList': 'Add a measurement to this list', 'noPhotos': 'No photos yet', 'selectMultipleFromGallery': 'Choose from gallery (multiple)', 'takeWithCamera': 'Take with camera',
      'deletePhoto': 'Delete Photo', 'deletePhotoConfirm': 'Do you want to delete this photo?', 'addNewGroup': 'Add New Group', 'groupName': 'Group Name',
      'renameGroup': 'Rename Group', 'deleteGroup': 'Delete Group', 'groupExists': 'This group already exists', 'nameExists': 'This name already exists',
      'nameEmpty': 'Name cannot be empty', 'measurementName': 'Measurement Name', 'measurementDeleted': 'Measurement deleted', 'undo': 'Undo',
      'noHistory': 'No history yet', 'close': 'Close', 'saved': 'Saved', 'invalidExpression': 'Invalid expression',
      'measurementExists': 'This measurement already exists', 'unsavedChanges': 'Unsaved Changes', 'unsavedChangesDesc': 'Do you want to save your changes?', 'discard': 'Don\'t save',
      'standalone': 'Standalone', 'general': 'General', 'unitCm': 'cm', 'gallery': 'Gallery',
      'confirmDelete': 'will be deleted. Continue?', 'deleteFolder': 'Delete Folder', 'notifTitle': 'Due Tomorrow! ✂️', 'notifBody': '{name} is due tomorrow. Is it ready?',
      'notifChannelName': 'Delivery Reminders', 'notifChannelDesc': 'Reminds you 1 day before the delivery date', 'dayShort': 'd', 'chooseFromGallery': 'Choose from gallery',
      'emptyHome': 'No folders or lists yet', 'noResults': 'No results found', 'welcomeSubtitle': 'Create your tailor profile', 'profilePhotoOptional': 'Profile photo (optional)',
      'firstNameHint': 'First name', 'lastNameHint': 'Last name (optional)', 'lastName': 'Last name', 'russian': 'Russian',
      'backup': 'Backup', 'backupCreate': 'Create and Share Backup', 'backupCreateDesc': 'All measurements and photos in one file. Keep it on Telegram, WhatsApp or Drive.', 'backupRestore': 'Restore from Backup',
      'backupRestoreDesc': 'The backup file you choose replaces all current data.', 'restoreConfirmTitle': 'Restore', 'restoreConfirmDesc': 'All current data will be deleted and the backup data will be loaded. Continue?', 'restoreDone': 'Backup restored',
      'restoreInvalid': 'Invalid backup file', 'backupFailed': 'Operation failed', 'preparing': 'Preparing...', 'price': 'Price',
      'currency': 'manat', 'priceClearHint': 'Leave empty to remove the price', 'statistics': 'Statistics', 'orders': 'Orders',
      'income': 'Income', 'totalIncome': 'Total income', 'totalOrders': 'Total orders', 'avgPrice': 'Average price',
      'upcoming7': 'Due within 7 days', 'delivered': 'Delivered', 'unvan': 'Title', 'unvanHint': 'e.g. Tailor - Master',
      'myProfile': 'My Profile', 'editProfile': 'Edit Profile', 'monthlyIncomeStats': 'Monthly Income Statistics', 'deliveredThisMonth': 'number delivered this month',
      'deliveredThisMonthIncome': 'total money from items delivered this month', 'vsMonth': 'vs {month}', 'overall': 'Overall', 'statsNote': 'Income and delivered count are based on orders marked “Delivered” (the month is the day it was delivered). A price must be entered for income. Orders received are counted by the month the list was created.',
      'ordersReceived': 'Orders received', 'ordersReceivedDesc': 'orders received from the 1st to the end of the month', 'deliveredCount': 'Delivered', 'deliveredCountDesc': 'orders delivered this month',
      'incomeDesc': 'total money from orders delivered this month', 'percentTitle': 'Percent', 'growthDesc': 'income change vs last month', 'noPrevData': 'no income last month',
      'themeColor': 'Theme Color',
      'share': 'Share', 'shareText': 'As a message', 'shareTextDesc': 'Telegram, WhatsApp and other messaging apps', 'shareFile': 'As a file', 'shareFileDesc': 'Bluetooth, SHAREit and similar (text file + photos)',
      'aboutDeveloper': 'Developer', 'copied': 'Copied', 'photoAdjust': 'Position Photo', 'photoAdjustHint': 'Drag the photo, pinch to zoom', 'photoOriginal': 'Original (no crop)',
      'aboutApp': 'About the App', 'version': 'Version', 'aboutDesc': 'Tailor Measurement Book is a simple measurement notebook made for tailors. It keeps your customers’ measurements, photos and delivery dates in one place.', 'aboutOffline': 'No internet needed',
      'aboutOfflineDesc': 'All information is stored only on your phone.', 'aboutBackup': 'Backup', 'aboutBackupDesc': 'Create a backup file (.terzi) in Settings; your data is safe even if you change phones.', 'aboutReminder': 'Delivery reminder',
      'aboutReminderDesc': 'You get a notification 1 day before the delivery date.', 'aboutStats': 'Statistics', 'aboutStatsDesc': 'See income and the number of orders received and delivered for each month.',
    },
    'tr': {
      'appName': 'Terzi Ölçü Defteri', 'settings': 'Ayarlar', 'profile': 'Profil', 'measurements': 'Ölçüler', 'clothes': 'Elbiseler', 'folders': 'Klasörler', 'allLists': 'Tüm Listeler', 'folder': 'Klasör', 'list': 'Liste', 'addFolder': 'Klasör Ekle', 'addList': 'Liste Ekle', 'newPerson': 'Yeni Kişi (Klasör)', 'personName': 'Kişi Adı', 'newClothing': 'Yeni Liste (Kıyafet)', 'clothingName': 'Liste Adı', 'save': 'Kaydet', 'cancel': 'İptal', 'add': 'Ekle', 'edit': 'Düzenle', 'delete': 'Sil', 'rename': 'Yeniden Adlandır', 'search': 'Ara...', 'noFolders': 'Henüz klasör yok', 'noLists': 'Henüz liste yok', 'theme': 'Tema', 'light': 'Açık', 'dark': 'Koyu', 'system': 'Sistem', 'language': 'Dil', 'turkish': 'Türkçe', 'turkmen': 'Türkmençe', 'measurementsTemplate': 'Ölçü Şablonu', 'deleteMeasurement': 'Ölçü Silme', 'swipe': 'Kaydırarak sil', 'button': 'Sil butonu göster', 'both': 'İkisi de', 'phone': 'Telefon', 'address': 'Adres', 'date': 'Tarih', 'daysRemaining': 'gün kaldı', 'daysLate': 'gün gecikti', 'today': 'Bugün teslim!', 'tomorrow': 'Yarın teslim', 'history': 'Geçmiş', 'addMeasurement': 'Tek Ölçü Ekle', 'addGroup': 'Yeni Grup Ekle', 'selectGroup': 'Hangi Gruba Eklensin?', 'otherGroup': 'Diğer', 'photo': 'Fotoğraf', 'addPhoto': 'Fotoğraf Ekle', 'changePhoto': 'Fotoğrafı Değiştir', 'shopName': 'Dükkan Adı', 'shopPhone': 'Dükkan Telefonu', 'shopAddress': 'Dükkan Adresi', 'notSpecified': 'Belirtilmedi', 'filterNew': 'En Yeniler', 'filterOld': 'En Eskiler', 'filterDate': 'Teslim Tarihi', 'welcome': 'Hoş Geldin!', 'welcomeDesc': 'Ölçülerini gruplara böl. Her terzinin ölçü alışı farklıdır.', 'saveAndStart': 'Kaydet ve Başla', 'noMeasurements': 'Ölçü yok', 'noMeasurementsYet': 'Henüz ölçü eklemedin', 'hintMath': 'İpucu: 92+2 gibi işlem yazabilirsin (+, −, ×, ÷)', 'addMeasurementToThisList': 'Bu listeye ölçü ekle', 'noPhotos': 'Henüz fotoğraf yok', 'selectMultipleFromGallery': 'Galeriden seç (birden fazla)', 'takeWithCamera': 'Kamera ile çek', 'deletePhoto': 'Fotoğrafı Sil', 'deletePhotoConfirm': 'Bu fotoğrafı silmek istiyor musun?', 'addNewGroup': 'Yeni Grup Ekle', 'groupName': 'Grup Adı', 'renameGroup': 'Grubu Yeniden Adlandır', 'deleteGroup': 'Grubu Sil', 'groupExists': 'Bu grup zaten var', 'nameExists': 'Bu isim zaten var', 'nameEmpty': 'İsim boş olamaz', 'measurementName': 'Ölçü Adı', 'measurementDeleted': 'Ölçü silindi', 'undo': 'Geri Al', 'noHistory': 'Henüz geçmiş yok', 'close': 'Kapat', 'saved': 'Kaydedildi', 'invalidExpression': 'Geçersiz ifade', 'measurementExists': 'Bu ölçü zaten var', 'unsavedChanges': 'Kaydedilmemiş Değişiklikler', 'unsavedChangesDesc': 'Değişiklikleri kaydetmek ister misiniz?', 'discard': 'Kaydetme',
      'standalone': 'Bağımsız', 'general': 'Genel', 'unitCm': 'cm', 'gallery': 'Galeri', 'confirmDelete': 'silinsin mi?', 'deleteFolder': 'Klasörü Sil',
      'notifTitle': 'Yarın Teslim! ✂️', 'notifBody': '{name} yarın teslim edilecek. Hazır mı?', 'notifChannelName': 'Teslim Hatırlatıcıları', 'notifChannelDesc': 'Teslim tarihinden 1 gün önce uyarır',
      'dayShort': 'g', 'chooseFromGallery': 'Galeriden seç', 'emptyHome': 'Henüz klasör veya liste yok', 'noResults': 'Sonuç bulunamadı',
      'welcomeSubtitle': 'Terzi profilini oluştur', 'profilePhotoOptional': 'Profil fotoğrafı (isteğe bağlı)', 'firstNameHint': 'Adınız', 'lastNameHint': 'Soyadınız (isteğe bağlı)', 'lastName': 'Soyad',
      'russian': 'Rusça',
      'backup': 'Yedekleme', 'backupCreate': 'Yedek Oluştur ve Paylaş', 'backupCreateDesc': 'Tüm ölçüler ve fotoğraflar tek dosyada. Telegram, WhatsApp veya Drive ile saklayabilirsin.', 'backupRestore': 'Yedekten Geri Yükle', 'backupRestoreDesc': 'Seçtiğin yedek dosyası mevcut tüm verilerin yerine geçer.', 'restoreConfirmTitle': 'Geri Yükleme', 'restoreConfirmDesc': 'Şu anki tüm veriler silinip yedekteki veriler yüklenecek. Devam edilsin mi?', 'restoreDone': 'Yedek yüklendi', 'restoreInvalid': 'Geçersiz yedek dosyası', 'backupFailed': 'İşlem başarısız oldu', 'preparing': 'Hazırlanıyor...',
      'price': 'Fiyat', 'currency': 'manat', 'priceClearHint': 'Boş bırakırsan fiyat silinir', 'statistics': 'İstatistik', 'orders': 'Sipariş', 'income': 'Kazanç', 'totalIncome': 'Toplam kazanç', 'totalOrders': 'Toplam sipariş', 'avgPrice': 'Ortalama fiyat', 'upcoming7': '7 gün içinde teslim',
      'delivered': 'Teslim edildi', 'unvan': 'Unvan', 'unvanHint': 'ör. Terzi - Usta', 'myProfile': 'Profilim', 'editProfile': 'Profili Düzenle', 'monthlyIncomeStats': 'Aylık Gelir İstatistikleri', 'deliveredThisMonth': 'bu ayda teslim edilenler sayısı', 'deliveredThisMonthIncome': 'bu ayda teslim edilenlerin toplam parası', 'vsMonth': 'vs {month}', 'overall': 'Genel',
      // --- Yeni: 4 istatistik + tema rengi ---
      'statsNote': 'Kazanç ve teslim sayısı “Teslim edildi” işaretlenen siparişlere göre hesaplanır (ay, teslim edildiği güne göre). Kazanç için fiyat girilmiş olmalı. Alınan sipariş, listenin oluşturulduğu aya göre sayılır.',
      'ordersReceived': 'Alınan sipariş', 'ordersReceivedDesc': 'ayın 1’inden sonuna kadar alınan köynek sayısı',
      'deliveredCount': 'Teslim edilen', 'deliveredCountDesc': 'bu ay teslim edilen köynek sayısı',
      'incomeDesc': 'ay içinde teslim edilenlerin toplam parası',
      'percentTitle': 'Yüzde', 'growthDesc': 'geçen aya göre kazanç değişimi', 'noPrevData': 'geçen ay kazanç yok',
      'themeColor': 'Tema Rengi',
      'share': 'Paylaş', 'shareText': 'Mesaj olarak', 'shareTextDesc': 'Telegram, WhatsApp ve diğer mesajlaşma uygulamaları', 'shareFile': 'Dosya olarak', 'shareFileDesc': 'Bluetooth, SHAREit gibi yollar (yazı dosyası + fotoğraflar)',
      'aboutDeveloper': 'Geliştirici', 'copied': 'Kopyalandı',
      'photoAdjust': 'Fotoğrafı Yerleştir', 'photoAdjustHint': 'Fotoğrafı sürükle, iki parmakla yakınlaştır', 'photoOriginal': 'Aslı (kesmeden)',
      'aboutApp': 'Uygulama Hakkında', 'version': 'Sürüm',
      'aboutDesc': 'Terzi Ölçü Defteri, terziler için hazırlanmış basit bir ölçü defteridir. Müşterilerinizin ölçülerini, fotoğraflarını ve teslim tarihlerini bir arada tutar.',
      'aboutOffline': 'İnternet gerekmez', 'aboutOfflineDesc': 'Tüm bilgiler sadece telefonunuzda saklanır.',
      'aboutBackup': 'Yedekleme', 'aboutBackupDesc': 'Ayarlardan yedek dosyası (.terzi) oluşturun; telefonu değiştirseniz de verileriniz kaybolmaz.',
      'aboutReminder': 'Teslim hatırlatıcısı', 'aboutReminderDesc': 'Teslim tarihinden 1 gün önce bildirim gelir.',
      'aboutStats': 'İstatistik', 'aboutStatsDesc': 'Her ay için kazancı, alınan ve teslim edilen sipariş sayısını görün.',
    },
    'tk': {
      'appName': 'Tikinçi Ölçeg Depderi', 'settings': 'Sazlamalar', 'profile': 'Profil', 'measurements': 'Ölçegler', 'clothes': 'Egin-eşikler', 'folders': 'Papkalar', 'allLists': 'Ähli sanawlar', 'folder': 'Papka', 'list': 'Sanaw', 'addFolder': 'Papka goş', 'addList': 'Sanaw goş', 'newPerson': 'Täze adam (Papka)', 'personName': 'Ady', 'newClothing': 'Täze sanaw (Egin-eşik)', 'clothingName': 'Sanawyň ady', 'save': 'Ýazdyr', 'cancel': 'Ýatyrt', 'add': 'Goş', 'edit': 'Üýtget', 'delete': 'Poz', 'rename': 'Adyny üýtget', 'search': 'Gözle...', 'noFolders': 'Entek papka ýok', 'noLists': 'Entek sanaw ýok', 'theme': 'Tema', 'light': 'Ýagty', 'dark': 'Garaňky', 'system': 'Ulgam', 'language': 'Dil', 'turkish': 'Türk dili', 'turkmen': 'Türkmen dili', 'measurementsTemplate': 'Ölçeg Şablony', 'deleteMeasurement': 'Ölçegi pozmak', 'swipe': 'Süýşürip poz', 'button': 'Pozmak düwmesi', 'both': 'Ikisi hem', 'phone': 'Telefon', 'address': 'Salgysy', 'date': 'Sene', 'daysRemaining': 'gün galdy', 'daysLate': 'gün gijikdi', 'today': 'Şu gün tabşyrylmaly!', 'tomorrow': 'Ertir tabşyrylmaly', 'history': 'Taryh', 'addMeasurement': 'Bir ölçeg goş', 'addGroup': 'Täze topar goş', 'selectGroup': 'Haýsy toparyň içine?', 'otherGroup': 'Beýlekiler', 'photo': 'Surat', 'addPhoto': 'Surat goş', 'changePhoto': 'Suraty üýtget', 'shopName': 'Dükanyň ady', 'shopPhone': 'Dükanyň telefony', 'shopAddress': 'Dükanyň salgysy', 'notSpecified': 'Bellenilmedi', 'filterNew': 'Iň täzeler', 'filterOld': 'Iň köne', 'filterDate': 'Tabşyryş senesi', 'welcome': 'Hoş geldiňiz!', 'welcomeDesc': 'Ölçegleri toparlara bölüň. Her tikinçiniň usuly tapawutlanýar.', 'saveAndStart': 'Ýazdyr we başla', 'noMeasurements': 'Ölçeg ýok', 'noMeasurementsYet': 'Entek ölçeg goşmadyňyz', 'hintMath': 'Maslahat: 92+2 ýaly amallary ýazyp bilersiňiz (+, −, ×, ÷)', 'addMeasurementToThisList': 'Bu sanawa ölçeg goş', 'noPhotos': 'Entek surat ýok', 'selectMultipleFromGallery': 'Galereýadan saýla (birnäçe)', 'takeWithCamera': 'Kamera bilen düşür', 'deletePhoto': 'Suraty poz', 'deletePhotoConfirm': 'Bu suraty pozmak isleýärsiňizmi?', 'addNewGroup': 'Täze topar goş', 'groupName': 'Toparyň ady', 'renameGroup': 'Toparyň adyny üýtget', 'deleteGroup': 'Topary poz', 'groupExists': 'Bu topar eýýäm bar', 'nameExists': 'Bu at eýýäm bar', 'nameEmpty': 'At boş bolup bilmez', 'measurementName': 'Ölçegiň ady', 'measurementDeleted': 'Ölçeg pozuldy', 'undo': 'Yzyna al', 'noHistory': 'Entek taryh ýok', 'close': 'Ýap', 'saved': 'Ýazdyryldy', 'invalidExpression': 'Nädogry aňlatma', 'measurementExists': 'Bu ölçeg eýýäm bar', 'unsavedChanges': 'Ýazdyrylmadyk Üýtgeşmeler', 'unsavedChangesDesc': 'Üýtgeşmeleri ýazdyrmak isleýärsiňizmi?', 'discard': 'Ýazdyrma',
      'standalone': 'Garaşsyz', 'general': 'Umumy', 'unitCm': 'sm', 'gallery': 'Galereýa', 'confirmDelete': 'pozulsynmy?', 'deleteFolder': 'Papkany poz',
      'notifTitle': 'Ertir tabşyrylmaly! ✂️', 'notifBody': '{name} ertir tabşyrylmaly. Taýynmy?', 'notifChannelName': 'Tabşyryş ýatlatmalary', 'notifChannelDesc': 'Tabşyryş senesinden 1 gün öň duýdurýar',
      'dayShort': 'g', 'chooseFromGallery': 'Galereýadan saýla', 'emptyHome': 'Entek papka ýa-da sanaw ýok', 'noResults': 'Netije tapylmady',
      'welcomeSubtitle': 'Tikinçi profiliňizi düzüň', 'profilePhotoOptional': 'Profil suraty (islege görä)', 'firstNameHint': 'Adyňyz', 'lastNameHint': 'Familiýa (islege görä)', 'lastName': 'Familiýa',
      'russian': 'Rus dili',
      'backup': 'Ätiýaçlyk', 'backupCreate': 'Ätiýaçlyk döret we paýla', 'backupCreateDesc': 'Ähli ölçegler we suratlar bir faýlda. Telegram, WhatsApp ýa-da Drive arkaly saklap bilersiňiz.', 'backupRestore': 'Ätiýaçlykdan dikelt', 'backupRestoreDesc': 'Saýlanan ätiýaçlyk faýly häzirki ähli maglumatlaryň ýerine geçer.', 'restoreConfirmTitle': 'Dikeltmek', 'restoreConfirmDesc': 'Häzirki ähli maglumatlar pozulyp, ätiýaçlykdaky maglumatlar ýüklener. Dowam edilsinmi?', 'restoreDone': 'Ätiýaçlyk ýüklendi', 'restoreInvalid': 'Nädogry ätiýaçlyk faýly', 'backupFailed': 'Amal şowsuz boldy', 'preparing': 'Taýýarlanýar...',
      'price': 'Baha', 'currency': 'manat', 'priceClearHint': 'Boş goýsaňyz baha pozulýar', 'statistics': 'Statistika', 'orders': 'Sargyt', 'income': 'Gazanç', 'totalIncome': 'Jemi gazanç', 'totalOrders': 'Jemi sargyt', 'avgPrice': 'Ortaça baha', 'upcoming7': '7 günde tabşyrylmaly',
      'delivered': 'Tabşyryldy', 'unvan': 'Wezipe', 'unvanHint': 'meselem, Tikinçi - Ussat', 'myProfile': 'Meniň profilim', 'editProfile': 'Profili üýtget', 'monthlyIncomeStats': 'Aýlyk gazanç statistikasy', 'deliveredThisMonth': 'şu aýda tabşyrylan sargytlaryň sany', 'deliveredThisMonthIncome': 'şu aýda tabşyrylanlaryň umumy puly', 'vsMonth': 'vs {month}', 'overall': 'Umumy',
      // --- Täze: 4 statistika + tema reňki ---
      'statsNote': 'Gazanç we tabşyrylan sany "Tabşyryldy" bellenen sargytlara görä hasaplanýar (aý tabşyrylan güne görä). Gazanç üçin baha ýazylan bolmaly. Alnan sargyt sanawyň döredilen aýyna görä sanalýar.',
      'ordersReceived': 'Alnan sargyt', 'ordersReceivedDesc': 'aýyň 1-inden soňuna çenli alnan köýnekleriň sany',
      'deliveredCount': 'Tabşyrylan', 'deliveredCountDesc': 'şu aýda tabşyrylan köýnekleriň sany',
      'incomeDesc': 'aýda tabşyrylanlaryň umumy puly',
      'percentTitle': 'Göterim', 'growthDesc': 'geçen aýa görä gazanç üýtgemesi', 'noPrevData': 'geçen aýda gazanç ýok',
      'themeColor': 'Tema reňki',
      'share': 'Paýlaş', 'shareText': 'Hat hökmünde', 'shareTextDesc': 'Telegram, WhatsApp we beýleki habarlaşma programmalary', 'shareFile': 'Faýl hökmünde', 'shareFileDesc': 'Bluetooth, SHAREit ýaly ýollar (tekst faýly + suratlar)',
      'aboutDeveloper': 'Ösdüriji', 'copied': 'Göçürildi',
      'photoAdjust': 'Suraty ýerleşdir', 'photoAdjustHint': 'Suraty süýşüriň, iki barmak bilen ulaldyň', 'photoOriginal': 'Asyl (kesmezden)',
      'aboutApp': 'Programma barada', 'version': 'Wersiýa',
      'aboutDesc': 'Tikinçi Ölçeg Depderi tikinçiler üçin taýýarlanan ýönekeý ölçeg depderidir. Müşderileriňiziň ölçeglerini, suratlaryny we tabşyryş senelerini bir ýerde saklaýar.',
      'aboutOffline': 'Internet gerek däl', 'aboutOfflineDesc': 'Ähli maglumat diňe telefonyňyzda saklanýar.',
      'aboutBackup': 'Ýedekleme', 'aboutBackupDesc': 'Sazlamalardan ýedek faýly (.terzi) dörediň; telefony çalşanyňyzda hem maglumatlaryňyz ýitmez.',
      'aboutReminder': 'Tabşyryş ýatlatmasy', 'aboutReminderDesc': 'Tabşyryş senesinden 1 gün öň habarnama gelýär.',
      'aboutStats': 'Statistika', 'aboutStatsDesc': 'Her aý üçin gazanjy, alnan we tabşyrylan sargyt sanyny görüň.',
    },
    'ru': {
      'appName': 'Тетрадь мерок', 'settings': 'Настройки', 'profile': 'Профиль', 'measurements': 'Мерки', 'clothes': 'Одежда', 'folders': 'Папки', 'allLists': 'Все списки', 'folder': 'Папка', 'list': 'Список', 'addFolder': 'Добавить папку', 'addList': 'Добавить список', 'newPerson': 'Новый клиент (папка)', 'personName': 'Имя', 'newClothing': 'Новый список (изделие)', 'clothingName': 'Название списка', 'save': 'Сохранить', 'cancel': 'Отмена', 'add': 'Добавить', 'edit': 'Изменить', 'delete': 'Удалить', 'rename': 'Переименовать', 'search': 'Поиск...', 'noFolders': 'Папок пока нет', 'noLists': 'Списков пока нет', 'theme': 'Тема', 'light': 'Светлая', 'dark': 'Тёмная', 'system': 'Системная', 'language': 'Язык', 'turkish': 'Турецкий', 'turkmen': 'Туркменский', 'measurementsTemplate': 'Шаблон мерок', 'deleteMeasurement': 'Удаление мерок', 'swipe': 'Удалять смахиванием', 'button': 'Показывать кнопку удаления', 'both': 'Оба способа', 'phone': 'Телефон', 'address': 'Адрес', 'date': 'Дата', 'daysRemaining': 'дн. осталось', 'daysLate': 'дн. просрочено', 'today': 'Сдача сегодня!', 'tomorrow': 'Сдача завтра', 'history': 'История', 'addMeasurement': 'Добавить одну мерку', 'addGroup': 'Добавить группу', 'selectGroup': 'В какую группу добавить?', 'otherGroup': 'Прочее', 'photo': 'Фото', 'addPhoto': 'Добавить фото', 'changePhoto': 'Изменить фото', 'shopName': 'Название мастерской', 'shopPhone': 'Телефон мастерской', 'shopAddress': 'Адрес мастерской', 'notSpecified': 'Не указано', 'filterNew': 'Сначала новые', 'filterOld': 'Сначала старые', 'filterDate': 'Дата сдачи', 'welcome': 'Добро пожаловать!', 'welcomeDesc': 'Разделите мерки на группы. У каждого портного свой порядок снятия мерок.', 'saveAndStart': 'Сохранить и начать', 'noMeasurements': 'Мерок нет', 'noMeasurementsYet': 'Вы ещё не добавили мерки', 'hintMath': 'Подсказка: можно писать действия, например 92+2 (+, −, ×, ÷)', 'addMeasurementToThisList': 'Добавить мерку в этот список', 'noPhotos': 'Фото пока нет', 'selectMultipleFromGallery': 'Выбрать из галереи (несколько)', 'takeWithCamera': 'Сфотографировать', 'deletePhoto': 'Удалить фото', 'deletePhotoConfirm': 'Удалить это фото?', 'addNewGroup': 'Добавить группу', 'groupName': 'Название группы', 'renameGroup': 'Переименовать группу', 'deleteGroup': 'Удалить группу', 'groupExists': 'Такая группа уже есть', 'nameExists': 'Такое имя уже есть', 'nameEmpty': 'Имя не может быть пустым', 'measurementName': 'Название мерки', 'measurementDeleted': 'Мерка удалена', 'undo': 'Отменить', 'noHistory': 'Истории пока нет', 'close': 'Закрыть', 'saved': 'Сохранено', 'invalidExpression': 'Неверное выражение', 'measurementExists': 'Такая мерка уже есть', 'unsavedChanges': 'Несохранённые изменения', 'unsavedChangesDesc': 'Сохранить изменения?', 'discard': 'Не сохранять',
      'standalone': 'Отдельные', 'general': 'Общие', 'unitCm': 'см', 'gallery': 'Галерея', 'confirmDelete': 'удалить?', 'deleteFolder': 'Удалить папку',
      'notifTitle': 'Завтра сдача! ✂️', 'notifBody': '{name}: завтра срок сдачи. Готово?', 'notifChannelName': 'Напоминания о сдаче', 'notifChannelDesc': 'Напоминает за 1 день до срока сдачи',
      'dayShort': 'д', 'chooseFromGallery': 'Выбрать из галереи', 'emptyHome': 'Папок и списков пока нет', 'noResults': 'Ничего не найдено',
      'welcomeSubtitle': 'Создайте профиль портного', 'profilePhotoOptional': 'Фото профиля (по желанию)', 'firstNameHint': 'Ваше имя', 'lastNameHint': 'Фамилия (по желанию)', 'lastName': 'Фамилия',
      'russian': 'Русский',
      'backup': 'Резервная копия', 'backupCreate': 'Создать копию и отправить', 'backupCreateDesc': 'Все мерки и фото в одном файле. Можно сохранить через Telegram, WhatsApp или Drive.', 'backupRestore': 'Восстановить из копии', 'backupRestoreDesc': 'Выбранная копия заменит все текущие данные.', 'restoreConfirmTitle': 'Восстановление', 'restoreConfirmDesc': 'Все текущие данные будут удалены и заменены данными из копии. Продолжить?', 'restoreDone': 'Копия восстановлена', 'restoreInvalid': 'Неверный файл копии', 'backupFailed': 'Не удалось выполнить', 'preparing': 'Подготовка...',
      'price': 'Цена', 'currency': 'манат', 'priceClearHint': 'Оставьте пустым, чтобы удалить цену', 'statistics': 'Статистика', 'orders': 'Заказы', 'income': 'Доход', 'totalIncome': 'Всего дохода', 'totalOrders': 'Всего заказов', 'avgPrice': 'Средняя цена', 'upcoming7': 'Сдача в ближайшие 7 дней',
      'delivered': 'Сдано', 'unvan': 'Должность', 'unvanHint': 'напр., Портной - мастер', 'myProfile': 'Мой профиль', 'editProfile': 'Редактировать профиль', 'monthlyIncomeStats': 'Статистика дохода по месяцам', 'deliveredThisMonth': 'сдано заказов в этом месяце', 'deliveredThisMonthIncome': 'сумма сданных в этом месяце', 'vsMonth': 'vs {month}', 'overall': 'Итого',
      // --- Новое: 4 показателя + цвет темы ---
      'statsNote': 'Доход и число сданных считаются по заказам с отметкой «Сдано» (месяц — по дате сдачи). Для дохода нужна указанная цена. Принятые заказы считаются по месяцу создания списка.',
      'ordersReceived': 'Принято заказов', 'ordersReceivedDesc': 'принято изделий с 1-го числа до конца месяца',
      'deliveredCount': 'Сдано', 'deliveredCountDesc': 'сдано изделий в этом месяце',
      'incomeDesc': 'сумма сданных за месяц',
      'percentTitle': 'Процент', 'growthDesc': 'изменение дохода к прошлому месяцу', 'noPrevData': 'в прошлом месяце дохода нет',
      'themeColor': 'Цвет темы',
      'share': 'Поделиться', 'shareText': 'Текстом', 'shareTextDesc': 'Telegram, WhatsApp и другие мессенджеры', 'shareFile': 'Файлом', 'shareFileDesc': 'Bluetooth, SHAREit и др. (текстовый файл + фото)',
      'aboutDeveloper': 'Разработчик', 'copied': 'Скопировано',
      'photoAdjust': 'Положение фото', 'photoAdjustHint': 'Перетащите фото, увеличьте двумя пальцами', 'photoOriginal': 'Целиком (без обрезки)',
      'aboutApp': 'О приложении', 'version': 'Версия',
      'aboutDesc': 'Тетрадь мерок — простая записная книжка для портных. Хранит мерки клиентов, фото и сроки сдачи в одном месте.',
      'aboutOffline': 'Интернет не нужен', 'aboutOfflineDesc': 'Все данные хранятся только на вашем телефоне.',
      'aboutBackup': 'Резервная копия', 'aboutBackupDesc': 'Создайте файл копии (.terzi) в настройках — данные не пропадут при смене телефона.',
      'aboutReminder': 'Напоминание о сдаче', 'aboutReminderDesc': 'За 1 день до даты сдачи приходит уведомление.',
      'aboutStats': 'Статистика', 'aboutStatsDesc': 'Смотрите доход и число заказов за каждый месяц.',
    },
  };

  String _t(String key) => _localizedValues[locale.languageCode]?[key] ?? _localizedValues['tr']![key] ?? key;

  String monthName(int m) => (_aylar[locale.languageCode] ?? _aylar['tr']!)[m - 1];
  String monthShort(int m) => (_aylarKisa[locale.languageCode] ?? _aylarKisa['tr']!)[m - 1];
  /// Yüzde yazımı: Türkçe'de %14, diğer dillerde 14%
  String percentText(int n) => locale.languageCode == 'tr' ? '%$n' : '$n%';
  String vsMonthFor(String month) => _t('vsMonth').replaceAll('{month}', month);

  String get appName => _t('appName'); String get settings => _t('settings'); String get profile => _t('profile'); String get measurements => _t('measurements'); String get clothes => _t('clothes'); String get folders => _t('folders'); String get allLists => _t('allLists'); String get folder => _t('folder'); String get list => _t('list'); String get addFolder => _t('addFolder'); String get addList => _t('addList'); String get newPerson => _t('newPerson'); String get personName => _t('personName'); String get newClothing => _t('newClothing'); String get clothingName => _t('clothingName'); String get save => _t('save'); String get cancel => _t('cancel'); String get add => _t('add'); String get edit => _t('edit'); String get delete => _t('delete'); String get rename => _t('rename'); String get search => _t('search'); String get noFolders => _t('noFolders'); String get noLists => _t('noLists'); String get theme => _t('theme'); String get light => _t('light'); String get dark => _t('dark'); String get system => _t('system'); String get language => _t('language'); String get turkish => _t('turkish'); String get turkmen => _t('turkmen'); String get measurementsTemplate => _t('measurementsTemplate'); String get deleteMeasurement => _t('deleteMeasurement'); String get swipe => _t('swipe'); String get button => _t('button'); String get both => _t('both'); String get phone => _t('phone'); String get address => _t('address'); String get date => _t('date'); String get daysRemaining => _t('daysRemaining'); String get daysLate => _t('daysLate'); String get today => _t('today'); String get tomorrow => _t('tomorrow'); String get history => _t('history'); String get addMeasurement => _t('addMeasurement'); String get addGroup => _t('addGroup'); String get selectGroup => _t('selectGroup'); String get otherGroup => _t('otherGroup'); String get photo => _t('photo'); String get addPhoto => _t('addPhoto'); String get changePhoto => _t('changePhoto'); String get shopName => _t('shopName'); String get shopPhone => _t('shopPhone'); String get shopAddress => _t('shopAddress'); String get notSpecified => _t('notSpecified'); String get filterNew => _t('filterNew'); String get filterOld => _t('filterOld'); String get filterDate => _t('filterDate'); String get welcome => _t('welcome'); String get welcomeDesc => _t('welcomeDesc'); String get saveAndStart => _t('saveAndStart'); String get noMeasurements => _t('noMeasurements'); String get noMeasurementsYet => _t('noMeasurementsYet'); String get hintMath => _t('hintMath'); String get addMeasurementToThisList => _t('addMeasurementToThisList'); String get noPhotos => _t('noPhotos'); String get selectMultipleFromGallery => _t('selectMultipleFromGallery'); String get takeWithCamera => _t('takeWithCamera'); String get deletePhoto => _t('deletePhoto'); String get deletePhotoConfirm => _t('deletePhotoConfirm'); String get addNewGroup => _t('addNewGroup'); String get groupName => _t('groupName'); String get renameGroup => _t('renameGroup'); String get deleteGroup => _t('deleteGroup'); String get groupExists => _t('groupExists'); String get nameExists => _t('nameExists'); String get nameEmpty => _t('nameEmpty'); String get measurementName => _t('measurementName'); String get measurementDeleted => _t('measurementDeleted'); String get undo => _t('undo'); String get noHistory => _t('noHistory'); String get close => _t('close'); String get saved => _t('saved'); String get invalidExpression => _t('invalidExpression'); String get measurementExists => _t('measurementExists');
  String get unsavedChanges => _t('unsavedChanges'); String get unsavedChangesDesc => _t('unsavedChangesDesc'); String get discard => _t('discard');

  String get standalone => _t('standalone');
  String get general => _t('general');
  String get unitCm => _t('unitCm');
  String get gallery => _t('gallery');
  String get confirmDelete => _t('confirmDelete');
  String get deleteFolder => _t('deleteFolder');
  String get notifTitle => _t('notifTitle');
  String get notifChannelName => _t('notifChannelName');
  String get notifChannelDesc => _t('notifChannelDesc');
  String notifBodyFor(String name) => _t('notifBody').replaceAll('{name}', name);

  String get dayShort => _t('dayShort');
  String get chooseFromGallery => _t('chooseFromGallery');
  String get emptyHome => _t('emptyHome');
  String get noResults => _t('noResults');

  String get welcomeSubtitle => _t('welcomeSubtitle');
  String get profilePhotoOptional => _t('profilePhotoOptional');
  String get firstNameHint => _t('firstNameHint');
  String get lastNameHint => _t('lastNameHint');
  String get lastName => _t('lastName');

  String get russian => _t('russian');

  String get backup => _t('backup');
  String get backupCreate => _t('backupCreate');
  String get backupCreateDesc => _t('backupCreateDesc');
  String get backupRestore => _t('backupRestore');
  String get backupRestoreDesc => _t('backupRestoreDesc');
  String get restoreConfirmTitle => _t('restoreConfirmTitle');
  String get restoreConfirmDesc => _t('restoreConfirmDesc');
  String get restoreDone => _t('restoreDone');
  String get restoreInvalid => _t('restoreInvalid');
  String get backupFailed => _t('backupFailed');
  String get preparing => _t('preparing');

  String get price => _t('price');
  String get currency => _t('currency');
  String get priceClearHint => _t('priceClearHint');
  String get statistics => _t('statistics');
  String get statsNote => _t('statsNote');
  String get orders => _t('orders');
  String get income => _t('income');
  String get totalIncome => _t('totalIncome');
  String get totalOrders => _t('totalOrders');
  String get avgPrice => _t('avgPrice');
  String get upcoming7 => _t('upcoming7');

  String get delivered => _t('delivered');
  String get unvan => _t('unvan');
  String get unvanHint => _t('unvanHint');
  String get myProfile => _t('myProfile');
  String get editProfile => _t('editProfile');
  String get monthlyIncomeStats => _t('monthlyIncomeStats');
  String get deliveredThisMonth => _t('deliveredThisMonth');
  String get deliveredThisMonthIncome => _t('deliveredThisMonthIncome');
  String get overall => _t('overall');

  String get ordersReceived => _t('ordersReceived');
  String get ordersReceivedDesc => _t('ordersReceivedDesc');
  String get deliveredCount => _t('deliveredCount');
  String get deliveredCountDesc => _t('deliveredCountDesc');
  String get incomeDesc => _t('incomeDesc');
  String get percentTitle => _t('percentTitle');
  String get growthDesc => _t('growthDesc');
  String get noPrevData => _t('noPrevData');
  String get themeColor => _t('themeColor');
  String get share => _t('share');
  String get shareText => _t('shareText');
  String get shareTextDesc => _t('shareTextDesc');
  String get shareFile => _t('shareFile');
  String get shareFileDesc => _t('shareFileDesc');
  String get aboutDeveloper => _t('aboutDeveloper');
  String get copied => _t('copied');
  String get photoAdjust => _t('photoAdjust');
  String get photoAdjustHint => _t('photoAdjustHint');
  String get photoOriginal => _t('photoOriginal');
  String get aboutApp => _t('aboutApp');
  String get version => _t('version');
  String get aboutDesc => _t('aboutDesc');
  String get aboutOffline => _t('aboutOffline');
  String get aboutOfflineDesc => _t('aboutOfflineDesc');
  String get aboutBackup => _t('aboutBackup');
  String get aboutBackupDesc => _t('aboutBackupDesc');
  String get aboutReminder => _t('aboutReminder');
  String get aboutReminderDesc => _t('aboutReminderDesc');
  String get aboutStats => _t('aboutStats');
  String get aboutStatsDesc => _t('aboutStatsDesc');
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();
  @override bool isSupported(Locale locale) => ['tr', 'tk', 'ru', 'en'].contains(locale.languageCode);
  @override Future<AppLocalizations> load(Locale locale) async => AppLocalizations(locale);
  @override bool shouldReload(_AppLocalizationsDelegate old) => false;
}

// ---- Türkmence (tk) için Flutter sistem metinleri: Türkçe'den yüklenir ----
class _TkMaterialDelegate extends LocalizationsDelegate<MaterialLocalizations> {
  const _TkMaterialDelegate();
  @override bool isSupported(Locale locale) => locale.languageCode == 'tk';
  @override Future<MaterialLocalizations> load(Locale locale) => GlobalMaterialLocalizations.delegate.load(const Locale('tr'));
  @override bool shouldReload(_TkMaterialDelegate old) => false;
}

class _TkWidgetsDelegate extends LocalizationsDelegate<WidgetsLocalizations> {
  const _TkWidgetsDelegate();
  @override bool isSupported(Locale locale) => locale.languageCode == 'tk';
  @override Future<WidgetsLocalizations> load(Locale locale) => GlobalWidgetsLocalizations.delegate.load(const Locale('tr'));
  @override bool shouldReload(_TkWidgetsDelegate old) => false;
}

class _TkCupertinoDelegate extends LocalizationsDelegate<CupertinoLocalizations> {
  const _TkCupertinoDelegate();
  @override bool isSupported(Locale locale) => locale.languageCode == 'tk';
  @override Future<CupertinoLocalizations> load(Locale locale) => GlobalCupertinoLocalizations.delegate.load(const Locale('tr'));
  @override bool shouldReload(_TkCupertinoDelegate old) => false;
}