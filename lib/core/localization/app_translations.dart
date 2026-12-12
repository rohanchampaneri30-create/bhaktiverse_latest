import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppTranslations extends Translations {
  static const Locale gujaratiLocale = Locale('gu', 'IN');
  static const Locale hindiLocale = Locale('hi', 'IN');
  static const Locale englishLocale = Locale('en', 'US');

  static const List<Map<String, dynamic>> supportedLanguages = [
    {
      'code': 'gu',
      'country': 'IN',
      'name': 'ગુજરાતી',
      'englishName': 'Gujarati',
      'locale': gujaratiLocale,
    },
    {
      'code': 'hi',
      'country': 'IN',
      'name': 'हिन्दी',
      'englishName': 'Hindi',
      'locale': hindiLocale,
    },
    {
      'code': 'en',
      'country': 'US',
      'name': 'English',
      'englishName': 'English',
      'locale': englishLocale,
    },
  ];

  static Future<Locale> getSavedLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCode = prefs.getString('app_language_code');
      if (savedCode == 'en') return englishLocale;
      if (savedCode == 'hi') return hindiLocale;
      if (savedCode == 'gu') return gujaratiLocale;

      final savedLang = prefs.getString('user_pref_lang')?.toLowerCase() ?? '';
      if (savedLang.contains('eng')) return englishLocale;
      if (savedLang.contains('hin') || savedLang.contains('हिन्')) return hindiLocale;
    } catch (_) {}
    return englishLocale;
  }

  static Future<void> changeLanguage(String langCode) async {
    Locale targetLocale;
    String langName;
    String gitaLang;

    if (langCode == 'en' || langCode.toLowerCase().contains('eng')) {
      targetLocale = englishLocale;
      langName = 'English';
      gitaLang = 'english';
    } else if (langCode == 'hi' || langCode.toLowerCase().contains('hin') || langCode.contains('हिन्दी') || langCode.contains('हिन्')) {
      targetLocale = hindiLocale;
      langName = 'हिन्दी';
      gitaLang = 'hindi';
    } else {
      targetLocale = gujaratiLocale;
      langName = 'ગુજરાતી';
      gitaLang = 'gujarati';
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('app_language_code', targetLocale.languageCode);
      await prefs.setString('user_pref_lang', langName);
      await prefs.setString('gita_lang', gitaLang);
    } catch (_) {}

    await Get.updateLocale(targetLocale);
  }

  @override
  Map<String, Map<String, String>> get keys => {
        // ================= GUJARATI =================
        'gu_IN': {
          // App & Nav
          'app_name': 'BhaktiVerse',
          'app_subtitle': 'શ્રીમદ્ ભગવદ્ ગીતા & સાધના',
          'nav_home': 'હોમ',
          'nav_gita': 'ગીતા',
          'nav_japa': 'જાપ',
          'nav_bhajans': 'ભજન',
          'nav_profile': 'પ્રોફાઇલ',

          // Greetings
          'greeting_morning': 'શુભ પ્રભાત 🙏',
          'greeting_afternoon': 'શુભ મધ્યાહ્ન 🙏',
          'greeting_evening': 'શુભ સંધ્યા 🙏',
          'greeting_sub': 'દિવ્ય ગીતા જ્ઞાન અને પવિત્ર મંત્રો સાથે દિવસની શરૂઆત કરો',
          'streak_text': 'દિવસોની સાધના',

          // Home Screen
          'continue_title': 'જ્યાંથી બાકી હતું ત્યાંથી આગળ વધો',
          'continue_sub': 'વાંચો અથવા સાંભળો (સંસ્કૃત ઓડિયો)',
          'daily_shloka': 'દૈનિક દિવ્ય શ્લોક',
          'listen_audio': 'શ્લોક સાંભળો',
          'chanting_audio': 'ઓડિયો ચાલી રહ્યો છે...',
          'gita_guidance': 'શ્રીકૃષ્ણ માર્ગદર્શન (Gita Guidance)',
          'gita_guidance_sub': 'જીવન પ્રશ્નોનો દિવ્ય ઉકેલ',
          'spiritual_hub': 'આધ્યાત્મિક સેવાઓ (Spiritual Sanctuary)',
          'spiritual_hub_sub': 'દૈનિક સાધના અને ગીતા જ્ઞાન',
          'quick_japa_title': 'ક્વિક જાપ કાઉન્ટર',
          'quick_japa_sub': 'હરે કૃષ્ણ / ૐ નમઃ શિવાય મંત્ર જાપ કરો',
          'sadhana_checklist': 'દૈનિક સાધના યાદી',
          'panchang_title': 'આજનું વૈદિક પંચાંગ',

          // Hub Items
          'hub_temple': 'દિવ્ય મંદિર & પૂજા',
          'hub_temple_sub': 'દીપ & પુષ્પાંજલિ',
          'hub_gita_18': 'ગીતા ૧૮ અધ્યાય',
          'hub_gita_sub': 'શ્લોક & ઓડિયો',
          'hub_japa': 'જાપ માળા',
          'hub_japa_sub': '૧૦૮ મણકા',
          'hub_music': 'ભજન & આરતી',
          'hub_music_sub': 'ઓડિયો ટ્રેક્સ',
          'hub_meditation': 'ધ્યાન & પ્રાણાયામ',
          'hub_meditation_sub': 'બ્રીધિંગ ઝેન',
          'hub_quiz': 'આધ્યાત્મિક ક્વિઝ',
          'hub_quiz_sub': 'જ્ઞાન કસોટી',
          'hub_profile': 'ભક્ત પ્રોફાઇલ',
          'hub_profile_sub': 'સાધના સ્કોર',

          // Sadhana Tasks
          'task_morning_japa': 'સવારનો જાપ (૧૦૮ મંત્ર)',
          'task_read_gita': '૧ ગીતા શ્લોક વાંચન',
          'task_dhyana': '૫ મિનિટ ધ્યાન & પ્રાર્થના',
          'task_evening_aarti': 'સાંજની સંધ્યા આરતી',

          // Japa Mala
          'japa_title': 'ડિજિટલ જાપ માળા',
          'chant_audio_on': '🔊 મંત્ર અવાજ ચાલુ • ટેપ કરતા સંભળાશે',
          'silent_reading_mode': '📖 વાંચીને જાપ • વાંચીને ટેપ કરો',
          'chant_on': 'ચાલુ',
          'silent': 'મૌન',
          'session_time': 'સમય',
          'chants_total': 'કુલ જાપ',
          'target': 'લક્ષ્ય',
          'chant_bead_btn': 'મણકો ફેરવો (+1)',
          'mala_completed_title': '🙏 ૧૦૮ મણકા પૂર્ણ થયા!',
          'mala_completed_sub': 'તમારી માળા ભક્તિભાવપૂર્વક પૂર્ણ થઈ છે.',

          // Music & Bhajans
          'music_title': 'ભજન & ભક્તિ સંગ્રહ',
          'search_bhajan_hint': 'ભજન, આરતી, મંત્ર શોધો...',
          'cat_all': 'બધા',
          'cat_krishna': 'શ્રીકૃષ્ણ',
          'cat_shiva': 'શિવજી',
          'cat_hanuman': 'હનુમાનજી',
          'cat_devi': 'માતાજી',
          'cat_ganesh': 'ગણેશજી',
          'cat_aarti': 'આરતી',
          'cat_mantra': 'મંત્ર',

          // Profile & Settings
          'devotee_sanctuary': 'સાધક પ્રોફાઇલ',
          'spiritual_level': 'આધ્યાત્મિક સ્તર',
          'karma_points': 'કર્મા પોઈન્ટ્સ',
          'total_chants': 'કુલ જાપ',
          'sadhana_streak': 'સાધના સ્ટ્રીક',
          'gita_verses_read': 'ગીતા શ્લોક',
          'mindful_dhyana': 'ધ્યાન',
          'daily_karma_blessing': 'દૈનિક કર્મા આશીર્વાદ',
          'claim_reward': 'મેળવો ✨',
          'watch_reward_sub': 'વીડિયો જોઈને +૧૫૦ કર્મા પોઈન્ટ્સ મેળવો',
          'karma_rewards_store': 'કર્મા પોઈન્ટ્સ ભક્તિ સ્ટોર',
          'achievements': 'સાધના સિદ્ધિઓ (Badges)',
          'settings': 'સેટિંગ્સ (Settings)',
          'theme_mode': 'થીમ મોડ (Theme Mode)',
          'change_language': 'ભાષા પસંદ કરો (Language)',
          'sadhana_notifications': 'દૈનિક સાધના સૂચનાઓ',
          'gita_settings': 'ગીતા વાચન & પઠન સેટિંગ્સ',
          'saved_bookmarks': 'સાચવેલા બુકમાર્ક્સ & પ્રિય ભજનો',
          'about_bhaktiverse': 'ભક્તિવર્સ વિશે',
          'offline_sync': 'ઑફલાઇન ડેટા સિંક',
          'sign_out': 'લૉગ આઉટ (Sign Out)',
          'devotee_default_name': 'ભક્ત આનંદ 🙏',
          'edit_name_title': 'સાધકનું નામ બદલો',
          'edit_name_hint': 'તમારું પવિત્ર નામ',

          // Notifications Sheet
          'notif_settings_title': 'સાધના સૂચનાઓ & રીમાઇન્ડર્સ',
          'notif_settings_sub': 'સમયસર સાધના, ગીતા અને આરતી રીમાઇન્ડર્સ',
          'notif_master': 'તમામ સૂચનાઓ (Master Toggle)',
          'notif_master_sub': 'સમયસર સાધના, ગીતા અને આરતી રીમાઇન્ડર્સ',
          'notif_morning': '🌅 06:00 AM - પ્રાતઃ સાધના & જાપ',
          'notif_morning_sub': 'બ્રાહ્મ મુહૂર્તમાં ૧૦૮ મણકા જાપ અને ગાયત્રી મંત્ર',
          'notif_gita': '📖 12:30 PM - મધ્યાહ્ન ગીતા શ્લોક',
          'notif_gita_sub': 'દિવસનો દિવ્ય શ્રીકૃષ્ણ સંદેશ અને અર્થ',
          'notif_evening': '🪔 07:00 PM - સંધ્યા આરતી & ભજન',
          'notif_evening_sub': 'હનુમાન ચાલીસા અને શાંતિદાયક સંધ્યા આરતી',
          'notif_streak': '🔥 09:30 PM - સાધના સ્ટ્રીક સેવર',
          'notif_streak_sub': 'દૈનિક સાધના પૂર્ણ કરો & ૨૦૦ કર્મા મેળવો',

          // Ranks
          'rank_yogi': 'પરમ યોગી',
          'rank_scholar': 'ગીતા જ્ઞાની',
          'rank_guardian': 'ધર્મ રક્ષક',
          'rank_devotee': 'ભક્ત',
          'rank_seeker': 'સાધક',

          // Auth Screens
          'sign_in_title': 'સાધના પ્રવેશ (Sign In)',
          'sign_in_sub': 'શ્રીમદ્ ભગવદ્ ગીતા અને ભક્તિ લોકમાં પ્રવેશ કરો',
          'email_label': 'ઈમેલ એડ્રેસ (Email)',
          'password_label': 'પાસવર્ડ (Password)',
          'remember_me': 'યાદ રાખો',
          'forgot_password': 'પાસવર્ડ ભૂલી ગયા?',
          'btn_login': 'પ્રવેશ કરો (Sign In) 🙏',
          'new_devotee': 'નવા ભક્ત છો? ',
          'register_now': 'નવું ખાતું બનાવો (Register)',
          'create_account_title': 'નવું ભક્તિ ખાતું',
          'name_label': 'તમારું પવિત્ર નામ (Full Name)',
          'confirm_password_label': 'પાસવર્ડ કન્ફર્મ કરો',
          'btn_register': 'ભક્તિ યાત્રા શરૂ કરો (Register)',
          'already_account': 'પહેલેથી ખાતું છે? ',

          // Forgot & Reset Password
          'forgot_pwd_title': 'પાસવર્ડ બદલો / રીસેટ કરો',
          'forgot_pwd_sub': 'ઈમેલ અને નવો પાસવર્ડ દાખલ કરીને સીધો પાસવર્ડ અપડેટ કરો.',
          'new_password_label': 'નવો પાસવર્ડ (New Password)',
          'btn_set_password': 'નવો પાસવર્ડ સેટ કરો 🔐',
          'pwd_success_title': 'પાસવર્ડ સફળતાપૂર્વક બદલાઈ ગયો! 🎉',
          'pwd_success_sub': 'તમારો નવો પાસવર્ડ સેવ થઈ ગયો છે. હવે તમે નવા પાસવર્ડ સાથે લૉગિન કરી શકો છો.',
          'btn_proceed_login': 'હવે લૉગિન કરો 🙏',

          // Common & Dialogs
          'exit_title': 'બહાર નીકળો (Exit)',
          'exit_msg': 'એપમાંથી બહાર નીકળવા માટે ફરીથી બેક બટન દબાવો.',
          'cancel': 'રદ કરો',
          'save': 'સાચવો',
          'done': 'થઈ ગયું',
          'error': 'ક્ષતિ',
          'success': 'સફળ',
          'lang_updated': 'ભાષા બદલાઈ ગઈ',
          'lang_updated_msg': 'એપની ભાષા સફળતાપૂર્વક બદલાઈ ગઈ છે.',
        },

        // ================= HINDI =================
        'hi_IN': {
          // App & Nav
          'app_name': 'BhaktiVerse',
          'app_subtitle': 'श्रीमद्भगवद्गीता एवं साधना',
          'nav_home': 'होम',
          'nav_gita': 'गीता',
          'nav_japa': 'जाप',
          'nav_bhajans': 'भजन',
          'nav_profile': 'प्रोफ़ाइल',

          // Greetings
          'greeting_morning': 'सुप्रभात 🙏',
          'greeting_afternoon': 'शुभ दोपहर 🙏',
          'greeting_evening': 'शुभ संध्या 🙏',
          'greeting_sub': 'दिव्य गीता ज्ञान एवं पवित्र मन्त्रों के साथ दिन की शुरुआत करें',
          'streak_text': 'दिनों की साधना',

          // Home Screen
          'continue_title': 'जहाँ छोड़ा था वहीं से आगे बढ़ें',
          'continue_sub': 'पढ़ें या सुनें (संस्कृत ऑडियो)',
          'daily_shloka': 'दैनिक दिव्य श्लोक',
          'listen_audio': 'श्लोक सुनें',
          'chanting_audio': 'ऑडियो चल रहा है...',
          'gita_guidance': 'श्रीकृष्ण मार्गदर्शन (Gita Guidance)',
          'gita_guidance_sub': 'जीवन प्रश्नों का दिव्य समाधान',
          'spiritual_hub': 'आध्यात्मिक साधना (Spiritual Sanctuary)',
          'spiritual_hub_sub': 'दैनिक साधना एवं गीता ज्ञान',
          'quick_japa_title': 'क्विक जाप काउंटर',
          'quick_japa_sub': 'हरे कृष्ण / ॐ नमः शिवाय मन्त्र जाप करें',
          'sadhana_checklist': 'दैनिक साधना सूची',
          'panchang_title': 'आज का वैदिक पंचांग',

          // Hub Items
          'hub_temple': 'दिव्य मन्दिर एवं पूजा',
          'hub_temple_sub': 'दीप एवं पुष्पांजलि',
          'hub_gita_18': 'गीता १८ अध्याय',
          'hub_gita_sub': 'श्लोक एवं ऑडियो',
          'hub_japa': 'जाप माला',
          'hub_japa_sub': '१०८ मनके',
          'hub_music': 'भजन एवं आरती',
          'hub_music_sub': 'ऑडियो ट्रैक्स',
          'hub_meditation': 'ध्यान एवं प्राणायाम',
          'hub_meditation_sub': 'ब्रीदिंग जेन',
          'hub_quiz': 'आध्यात्मिक प्रश्नोत्तरी',
          'hub_quiz_sub': 'ज्ञान परीक्षा',
          'hub_profile': 'भक्त प्रोफ़ाइल',
          'hub_profile_sub': 'साधना स्कोर',

          // Sadhana Tasks
          'task_morning_japa': 'प्रातः कालीन जाप (१०८ मंत्र)',
          'task_read_gita': '१ गीता श्लोक पाठ',
          'task_dhyana': '५ मिनट ध्यान एवं प्रार्थना',
          'task_evening_aarti': 'संध्या आरती एवं दीप प्रज्ज्वलन',

          // Japa Mala
          'japa_title': 'डिजिटल जाप माला',
          'chant_audio_on': '🔊 मन्त्र ध्वनि चालू • टैप करने पर सुनाई देगा',
          'silent_reading_mode': '📖 मौन पाठ • पढ़ कर टैप करें',
          'chant_on': 'चालू',
          'silent': 'मौन',
          'session_time': 'समय',
          'chants_total': 'कुल जाप',
          'target': 'लक्ष्य',
          'chant_bead_btn': 'मनका फेरें (+1)',
          'mala_completed_title': '🙏 १०८ मनके पूर्ण हुए!',
          'mala_completed_sub': 'आपकी माला भक्तिपूर्वक पूर्ण हुई है।',

          // Music & Bhajans
          'music_title': 'भजन एवं भक्ति धाम',
          'search_bhajan_hint': 'भजन, आरती, मन्त्र खोजें...',
          'cat_all': 'सभी',
          'cat_krishna': 'श्रीकृष्ण',
          'cat_shiva': 'शिव जी',
          'cat_hanuman': 'हनुमान जी',
          'cat_devi': 'माता जी',
          'cat_ganesh': 'गणेश जी',
          'cat_aarti': 'आरती',
          'cat_mantra': 'मन्त्र',

          // Profile & Settings
          'devotee_sanctuary': 'साधक प्रोफ़ाइल',
          'spiritual_level': 'आध्यात्मिक स्तर',
          'karma_points': 'कर्म पॉइंट्स',
          'total_chants': 'कुल जाप',
          'sadhana_streak': 'साधना स्ट्रीक',
          'gita_verses_read': 'गीता श्लोक',
          'mindful_dhyana': 'ध्यान',
          'daily_karma_blessing': 'दैनिक कर्म आशीर्वाद',
          'claim_reward': 'प्राप्त करें ✨',
          'watch_reward_sub': 'वीडियो देखकर +१५० कर्म पॉइंट्स पाएँ',
          'karma_rewards_store': 'कर्म पॉइंट्स भक्ति स्टोर',
          'achievements': 'साधना उपलब्धियाँ (Badges)',
          'settings': 'सेटिंग्स (Settings)',
          'theme_mode': 'थीम मोड (Theme Mode)',
          'change_language': 'भाषा चुनें (Language)',
          'sadhana_notifications': 'दैनिक साधना सूचनाएँ',
          'gita_settings': 'गीता पठन एवं वाचन सेटिंग्स',
          'saved_bookmarks': 'सहेजे गए बुकमार्क्स एवं भजन',
          'about_bhaktiverse': 'भक्तिवर्स परिचय',
          'offline_sync': 'ऑफ़लाइन डेटा सिंक',
          'sign_out': 'लॉग आउट (Sign Out)',
          'devotee_default_name': 'भक्त आनंद 🙏',
          'edit_name_title': 'साधक का नाम बदलें',
          'edit_name_hint': 'आपका पवित्र नाम',

          // Notifications Sheet
          'notif_settings_title': 'साधना सूचनाएँ एवं अनुस्मारक',
          'notif_settings_sub': 'समयबद्ध साधना, गीता एवं आरती अनुस्मारक',
          'notif_master': 'सभी सूचनाएँ (Master Toggle)',
          'notif_master_sub': 'समयबद्ध साधना, गीता एवं आरती अनुस्मारक',
          'notif_morning': '🌅 06:00 AM - प्रातः साधना एवं जाप',
          'notif_morning_sub': 'ब्रह्म मुहूर्त में १०८ मनका जाप एवं गायत्री मन्त्र',
          'notif_gita': '📖 12:30 PM - मध्याह्न गीता श्लोक',
          'notif_gita_sub': 'आज का दिव्य श्रीकृष्ण सन्देश एवं अर्थ',
          'notif_evening': '🪔 07:00 PM - संध्या आरती एवं भजन',
          'notif_evening_sub': 'हनुमान चालीसा एवं शांतिदायक संध्या आरती',
          'notif_streak': '🔥 09:30 PM - साधना स्ट्रीक सेवर',
          'notif_streak_sub': 'दैनिक साधना पूर्ण करें और २०० कर्म पॉइंट्स पाएँ',

          // Ranks
          'rank_yogi': 'परम योगी',
          'rank_scholar': 'गीता ज्ञानी',
          'rank_guardian': 'धर्म रक्षक',
          'rank_devotee': 'भक्त',
          'rank_seeker': 'साधक',

          // Auth Screens
          'sign_in_title': 'साधना प्रवेश (Sign In)',
          'sign_in_sub': 'श्रीमद्भगवद्गीता एवं भक्ति लोक में प्रवेश करें',
          'email_label': 'ईमेल एड्रेस (Email)',
          'password_label': 'पासवर्ड (Password)',
          'remember_me': 'याद रखें',
          'forgot_password': 'पासवर्ड भूल गए?',
          'btn_login': 'प्रवेश करें (Sign In) 🙏',
          'new_devotee': 'नए भक्त हैं? ',
          'register_now': 'नया खाता बनाएँ (Register)',
          'create_account_title': 'नया भक्ति खाता',
          'name_label': 'आपका पवित्र नाम (Full Name)',
          'confirm_password_label': 'पासवर्ड कन्फर्म करें',
          'btn_register': 'भक्ति यात्रा शुरू करें (Register)',
          'already_account': 'पहले से खाता है? ',

          // Forgot & Reset Password
          'forgot_pwd_title': 'पासवर्ड बदलें / रीसेट करें',
          'forgot_pwd_sub': 'ईमेल और नया पासवर्ड डालकर सीधे पासवर्ड अपडेट करें।',
          'new_password_label': 'नया पासवर्ड (New Password)',
          'btn_set_password': 'नया पासवर्ड सेट करें 🔐',
          'pwd_success_title': 'पासवर्ड सफलतापूर्वक बदल गया! 🎉',
          'pwd_success_sub': 'आपका नया पासवर्ड सुरक्षित हो गया है। अब आप नए पासवर्ड से लॉगिन कर सकते हैं।',
          'btn_proceed_login': 'अब लॉगिन करें 🙏',

          // Common & Dialogs
          'exit_title': 'बाहर निकलें (Exit)',
          'exit_msg': 'ऐप से बाहर निकलने के लिए फिर से बैक बटन दबाएं।',
          'cancel': 'रद्द करें',
          'save': 'सहेजें',
          'done': 'पूर्ण',
          'error': 'त्रुटि',
          'success': 'सफल',
          'lang_updated': 'भाषा बदल दी गई',
          'lang_updated_msg': 'ऐप की भाषा सफलतापूर्वक बदल दी गई है।',
        },

        // ================= ENGLISH =================
        'en_US': {
          // App & Nav
          'app_name': 'BhaktiVerse',
          'app_subtitle': 'Bhagavad Gita & Daily Sadhana',
          'nav_home': 'Home',
          'nav_gita': 'Gita',
          'nav_japa': 'Japa',
          'nav_bhajans': 'Bhajans',
          'nav_profile': 'Profile',

          // Greetings
          'greeting_morning': 'Good Morning 🙏',
          'greeting_afternoon': 'Good Afternoon 🙏',
          'greeting_evening': 'Good Evening 🙏',
          'greeting_sub': 'Begin your day with Divine Gita Wisdom and Sacred Mantras',
          'streak_text': 'Days Streak',

          // Home Screen
          'continue_title': 'Pick Up Where You Left Off',
          'continue_sub': 'Read or Listen with Sanskrit Audio',
          'daily_shloka': 'DAILY DIVINE SHLOKA',
          'listen_audio': 'Listen Audio',
          'chanting_audio': 'Chanting Audio...',
          'gita_guidance': 'Krishna Gita Guidance',
          'gita_guidance_sub': 'Divine solutions for life dilemmas',
          'spiritual_hub': 'Spiritual Sanctuary',
          'spiritual_hub_sub': 'Daily Sadhana & Gita Wisdom Hub',
          'quick_japa_title': 'Quick Japa Counter',
          'quick_japa_sub': 'Chant Hare Krishna / Om Namah Shivaya',
          'sadhana_checklist': 'Daily Sadhana Checklist',
          'panchang_title': 'Today’s Vedic Panchang',

          // Hub Items
          'hub_temple': 'Divine Mandir & Puja',
          'hub_temple_sub': 'Diya & Pushpanjali',
          'hub_gita_18': '18 Gita Chapters',
          'hub_gita_sub': 'Verses & Recitation',
          'hub_japa': 'Japa Mala',
          'hub_japa_sub': '108 Sacred Beads',
          'hub_music': 'Bhajans & Aarti',
          'hub_music_sub': 'Devotional Audio',
          'hub_meditation': 'Mindful Dhyana',
          'hub_meditation_sub': 'Breathing Zen',
          'hub_quiz': 'Spiritual Quiz',
          'hub_quiz_sub': 'Knowledge Challenge',
          'hub_profile': 'Devotee Profile',
          'hub_profile_sub': 'Sadhana Score',

          // Sadhana Tasks
          'task_morning_japa': 'Morning Japa (108 Chants)',
          'task_read_gita': 'Read 1 Gita Verse',
          'task_dhyana': '5-Min Mindful Dhyana',
          'task_evening_aarti': 'Evening Sandhya Aarti',

          // Japa Mala
          'japa_title': 'Digital Japa Mala',
          'chant_audio_on': '🔊 Mantra Audio ON • Speaks when tapped',
          'silent_reading_mode': '📖 Silent Reading Mode • Tap while reading',
          'chant_on': 'ON',
          'silent': 'MUTE',
          'session_time': 'Session',
          'chants_total': 'Total Chants',
          'target': 'Target',
          'chant_bead_btn': 'CHANT BEAD (+1)',
          'mala_completed_title': '🙏 108 Beads Completed!',
          'mala_completed_sub': 'You have completed your sacred Mala with pure devotion.',

          // Music & Bhajans
          'music_title': 'Bhajan & Devotional Sanctuary',
          'search_bhajan_hint': 'Search Bhajan, Mantra, Aarti...',
          'cat_all': 'All',
          'cat_krishna': 'Krishna',
          'cat_shiva': 'Shiva',
          'cat_hanuman': 'Hanuman',
          'cat_devi': 'Devi Maa',
          'cat_ganesh': 'Ganesha',
          'cat_aarti': 'Aarti',
          'cat_mantra': 'Mantra',

          // Profile & Settings
          'devotee_sanctuary': 'Devotee Sanctuary',
          'spiritual_level': 'Spiritual Level',
          'karma_points': 'Karma Points',
          'total_chants': 'Total Chants',
          'sadhana_streak': 'Sadhana Streak',
          'gita_verses_read': 'Gita Verses',
          'mindful_dhyana': 'Dhyana',
          'daily_karma_blessing': 'Daily Karma Blessing',
          'claim_reward': 'Claim ✨',
          'watch_reward_sub': 'Watch a video to earn +150 Karma Points',
          'karma_rewards_store': 'Karma Points Sacred Store',
          'achievements': 'Sacred Badges & Milestones',
          'settings': 'Settings',
          'theme_mode': 'Theme Mode',
          'change_language': 'Preferred Language',
          'sadhana_notifications': 'Daily Sadhana Reminders',
          'gita_settings': 'Gita Reading & Recitation Settings',
          'saved_bookmarks': 'Saved Bookmarks & Favorites',
          'about_bhaktiverse': 'About BhaktiVerse',
          'offline_sync': 'Offline Data Sync',
          'sign_out': 'Sign Out',
          'devotee_default_name': 'Devotee Ananda 🙏',
          'edit_name_title': 'Edit Devotee Name',
          'edit_name_hint': 'Your Sacred / Devotee Name',

          // Notifications Sheet
          'notif_settings_title': 'Sadhana Notifications & Reminders',
          'notif_settings_sub': 'Daily Timed Spiritual Reminders',
          'notif_master': 'All Notifications (Master Toggle)',
          'notif_master_sub': 'Timely reminders for Sadhana, Gita and Aarti',
          'notif_morning': '🌅 06:00 AM - Morning Sadhana & Japa',
          'notif_morning_sub': '108 Japa and Gayatri Mantra during Brahma Muhurta',
          'notif_gita': '📖 12:30 PM - Mid-day Gita Verse',
          'notif_gita_sub': 'Divine Krishna message and explanation for the day',
          'notif_evening': '🪔 07:00 PM - Evening Aarti & Bhajan',
          'notif_evening_sub': 'Hanuman Chalisa and peaceful evening Aarti',
          'notif_streak': '🔥 09:30 PM - Sadhana Streak Saver',
          'notif_streak_sub': 'Complete your daily sadhana & claim 200 Karma points',

          // Ranks
          'rank_yogi': 'Supreme Yogi',
          'rank_scholar': 'Gita Scholar',
          'rank_guardian': 'Dharma Guardian',
          'rank_devotee': 'Devotee',
          'rank_seeker': 'Seeker',

          // Auth Screens
          'sign_in_title': 'Devotee Sign In',
          'sign_in_sub': 'Enter the sacred realm of Gita wisdom',
          'email_label': 'Email Address',
          'password_label': 'Password',
          'remember_me': 'Remember Me',
          'forgot_password': 'Forgot Password?',
          'btn_login': 'Sign In 🙏',
          'new_devotee': 'New devotee? ',
          'register_now': 'Create Account (Register)',
          'create_account_title': 'Create Devotee Account',
          'name_label': 'Full Name',
          'confirm_password_label': 'Confirm Password',
          'btn_register': 'Begin Spiritual Journey',
          'already_account': 'Already have an account? ',

          // Forgot & Reset Password
          'forgot_pwd_title': 'Reset / Set New Password',
          'forgot_pwd_sub': 'Enter your email and new password to reset directly.',
          'new_password_label': 'New Password',
          'btn_set_password': 'Set New Password 🔐',
          'pwd_success_title': 'Password Updated Successfully! 🎉',
          'pwd_success_sub': 'Your new password has been saved. You can now sign in with your updated password.',
          'btn_proceed_login': 'Proceed to Sign In 🙏',

          // Common & Dialogs
          'exit_title': 'Exit App',
          'exit_msg': 'Press back again to exit BhaktiVerse.',
          'cancel': 'Cancel',
          'save': 'Save',
          'done': 'Done',
          'error': 'Error',
          'success': 'Success',
          'lang_updated': 'Language Updated',
          'lang_updated_msg': 'App language has been changed successfully.',
        },
      };
}
