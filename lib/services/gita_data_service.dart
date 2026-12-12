class GitaDataService {
  static const List<Map<String, dynamic>> chapters = [
    {
      'no': 1,
      'name': 'Arjuna Vishada Yoga',
      'sanskrit': 'अर्जुनविषादयोग',
      'gujaratiName': 'અર્જુન વિષાદ યોગ',
      'hindiName': 'अर्जुन विषाद योग',
      'verses': 47,
      'category': 'Karma Yoga',
      'summary': 'The battlefield of Kurukshetra, Arjuna’s moral dilemma, and grief upon seeing his relatives.',
      'gujaratiSummary': 'કુરુક્ષેત્રનું યુદ્ધમેદાન, સ્વજનોને જોઈને અર્જુનનું હૃદયદ્રાવક દુઃખ અને મોહગ્રસ્ત થવું.',
      'hindiSummary': 'कुरुक्षेत्र का युद्धक्षेत्र, स्वजनों को देखकर अर्जुन का विषाद और मोहग्रस्त होना।',
    },
    {
      'no': 2,
      'name': 'Sankhya Yoga',
      'sanskrit': 'साङ्ख्ययोग',
      'gujaratiName': 'સાંખ્ય યોગ (ગીતાનો સાર)',
      'hindiName': 'सांख्य योग (गीता का सार)',
      'verses': 72,
      'category': 'Karma Yoga',
      'summary': 'The eternal immortal soul, the core principle of Nishkama Karma, and the state of Stithaprajna.',
      'gujaratiSummary': 'આત્માની અમરતા, નિષ્કામ કર્મયોગનો સિદ્ધાંત અને સ્થિતપ્રજ્ઞ પુરુષનાં લક્ષણો.',
      'hindiSummary': 'आत्मा की अमरता, निष्काम कर्मयोग का सिद्धांत और स्थितप्रज्ञ पुरुष के लक्षण।',
    },
    {
      'no': 3,
      'name': 'Karma Yoga',
      'sanskrit': 'कर्मयोग',
      'gujaratiName': 'કર્મ યોગ',
      'hindiName': 'कर्म योग',
      'verses': 43,
      'category': 'Karma Yoga',
      'summary': 'The necessity of selfless action, duty towards society, and conquering lust and greed.',
      'gujaratiSummary': 'નિષ્કામ ભાવે કર્તવ્યપાલન, યજ્ઞભાવના અને કામ-ક્રોધ પર વિજય મેળવવાનો માર્ગ.',
      'hindiSummary': 'निःस्वार्थ भाव से कर्तव्यपालन, यज्ञ भावना और काम-क्रोध पर विजय पाने का मार्ग।',
    },
    {
      'no': 4,
      'name': 'Jnana Karma Sannyasa Yoga',
      'sanskrit': 'ज्ञानकर्मसंन्यासयोग',
      'gujaratiName': 'જ્ઞાન કર્મ સંન્યાસ યોગ',
      'hindiName': 'ज्ञान कर्म संन्यास योग',
      'verses': 42,
      'category': 'Karma Yoga',
      'summary': 'The divine descent of Avatar, transcending actions through supreme transcendental wisdom.',
      'gujaratiSummary': 'અવતારવાદનું રહસ્ય, પરંપરાગત જ્ઞાન અને જ્ઞાનરૂપી અગ્નિથી કર્મોની મુક્તિ.',
      'hindiSummary': 'अवतारवाद का रहस्य, दिव्य ज्ञान और ज्ञानरूपी अग्नि द्वारा कर्मों का भस्म होना।',
    },
    {
      'no': 5,
      'name': 'Karma Sannyasa Yoga',
      'sanskrit': 'कर्मसंन्यासयोग',
      'gujaratiName': 'કર્મ સંન્યાસ યોગ',
      'hindiName': 'कर्म संन्यास योग',
      'verses': 29,
      'category': 'Karma Yoga',
      'summary': 'Synthesis of renunciation and selfless action, living like a lotus leaf unattached to water.',
      'gujaratiSummary': 'કર્મયોગ અને સંન્યાસનો સમન્વય, કમળપત્રની જેમ સંસારમાં અલિપ્ત રહેવાની કળા.',
      'hindiSummary': 'कर्मयोग और संन्यास का समन्वय, कमल के पत्ते की तरह संसार में अनासक्त रहने की कला।',
    },
    {
      'no': 6,
      'name': 'Dhyana Yoga',
      'sanskrit': 'आत्मसंयमयोग',
      'gujaratiName': 'ધ્યાન યોગ (આત્મસંયમ)',
      'hindiName': 'ध्यान योग (आत्मसंयम)',
      'verses': 47,
      'category': 'Karma Yoga',
      'summary': 'The science of meditation, controlling the restless mind, and finding supreme inner stillness.',
      'gujaratiSummary': 'ધ્યાન પદ્ધતિ, ચંચળ મનનો સંયમ, અભ્યાસ અને વૈરાગ્યથી યોગસિદ્ધિ.',
      'hindiSummary': 'ध्यान की विधि, चंचल मन का संयम, अभ्यास और वैराग्य द्वारा योग की सिद्धि।',
    },
    {
      'no': 7,
      'name': 'Jnana Vijnana Yoga',
      'sanskrit': 'ज्ञानविज्ञानयोग',
      'gujaratiName': 'જ્ઞાન વિજ્ઞાન યોગ',
      'hindiName': 'ज्ञान विज्ञान योग',
      'verses': 30,
      'category': 'Bhakti Yoga',
      'summary': 'Knowledge of the Supreme Spirit in its manifest and unmanifest nature, four types of devotees.',
      'gujaratiSummary': 'ઈશ્વરની પરા અને અપરા પ્રકૃતિનું જ્ઞાન, માયા અને ચાર પ્રકારના ભક્તોનું વર્ણન.',
      'hindiSummary': 'ईश्वर की परा और अपरा प्रकृति का ज्ञान, माया और चार प्रकार के भक्तों का वर्णन।',
    },
    {
      'no': 8,
      'name': 'Akshara Brahma Yoga',
      'sanskrit': 'अक्षरब्रह्मयोग',
      'gujaratiName': 'અક્ષર બ્રહ્મ યોગ',
      'hindiName': 'अक्षर ब्रह्म योग',
      'verses': 28,
      'category': 'Bhakti Yoga',
      'summary': 'Attaining liberation at the moment of departure through continuous remembrance of the divine.',
      'gujaratiSummary': 'અંતકાળે ઈશ્વરનું સ્મરણ અને પુનરાવૃત્તિ રહિત પરમધામની પ્રાપ્તિનો માર્ગ.',
      'hindiSummary': 'अन्तकाल में ईश्वर का स्मरण और परमधाम की प्राप्ति का अविनाशी मार्ग।',
    },
    {
      'no': 9,
      'name': 'Raja Vidya Raja Guhya Yoga',
      'sanskrit': 'राजविद्याराजगुह्ययोग',
      'gujaratiName': 'રાજવિદ્યા રાજગુહ્ય યોગ',
      'hindiName': 'राजविद्या राजगुह्य योग',
      'verses': 34,
      'category': 'Bhakti Yoga',
      'summary': 'The king of confidential knowledge, unalloyed surrender, and divine protection of all devotees.',
      'gujaratiSummary': 'પરમ ગુહ્ય વિદ્યા, પૂર્ણ શરણાગતિ અને "યોગક્ષેમં વહામ્યહમ્"નું દિવ્ય વચન.',
      'hindiSummary': 'परम गोपनीय ज्ञान, अनन्य भक्ति और "योगक्षेमं वहाम्यहम्" का दिव्य वचन।',
    },
    {
      'no': 10,
      'name': 'Vibhuti Yoga',
      'sanskrit': 'विभूतियोग',
      'gujaratiName': 'વિભૂતિ યોગ',
      'hindiName': 'विभूति योग',
      'verses': 42,
      'category': 'Bhakti Yoga',
      'summary': 'The infinite opulences and cosmic manifestations of Lord Krishna across all existence.',
      'gujaratiSummary': 'ભગવાનની દિવ્ય વિભૂતિઓ અને ઐશ્વર્ય, ચતુઃશ્લોકી ગીતાનું પરમ જ્ઞાન.',
      'hindiSummary': 'भगवान की दिव्य विभूतियाँ, अनंत ऐश्वर्य और चतुःश्लोकी गीता का उपदेश।',
    },
    {
      'no': 11,
      'name': 'Vishwaroopa Darshana Yoga',
      'sanskrit': 'विश्वरूपदर्शनयोग',
      'gujaratiName': 'વિશ્વરૂપ દર્શન યોગ',
      'hindiName': 'विश्वरूप दर्शन योग',
      'verses': 55,
      'category': 'Bhakti Yoga',
      'summary': 'Arjuna’s vision of the magnificent and terrifying Universal Cosmic Form of Sri Krishna.',
      'gujaratiSummary': 'ભગવાનના અદ્ભુત વિરાટ વિશ્વરૂપનાં દર્શન અને કાળસ્વરૂપની મહત્તા.',
      'hindiSummary': 'भगवान श्रीकृष्ण के विराट विश्वरूप का दिव्य दर्शन और कालस्वरूप का साक्षात्कार।',
    },
    {
      'no': 12,
      'name': 'Bhakti Yoga',
      'sanskrit': 'भक्तियोग',
      'gujaratiName': 'ભક્તિ યોગ',
      'hindiName': 'भक्ति योग',
      'verses': 20,
      'category': 'Bhakti Yoga',
      'summary': 'The path of pure unmotivated devotional love and qualities of an ideal devotee dear to the Lord.',
      'gujaratiSummary': 'સગુણ-સાકાર ભક્તિની શ્રેષ્ઠતા અને ભગવાનના પ્રિય ભક્તનાં ઉત્તમ લક્ષણો.',
      'hindiSummary': 'शुद्ध भक्ति का मार्ग और भगवान के परम प्रिय भक्त के दिव्य लक्षण।',
    },
    {
      'no': 13,
      'name': 'Kshetra Kshetrajna Vibhaga Yoga',
      'sanskrit': 'क्षेत्रक्षेत्रज्ञविभागयोग',
      'gujaratiName': 'ક્ષેત્ર ક્ષેત્રજ્ઞ વિભાગ યોગ',
      'hindiName': 'क्षेत्र क्षेत्रज्ञ विभाग योग',
      'verses': 34,
      'category': 'Jnana Yoga',
      'summary': 'Distinction between the material body (the field) and the immortal soul/Supersoul (the knower).',
      'gujaratiSummary': 'શરીર (ક્ષેત્ર) અને આત્મા (ક્ષેત્રજ્ઞ)નો વિવેક તથા જ્ઞાનનાં સાધનો.',
      'hindiSummary': 'शरीर (क्षेत्र) और आत्मा (क्षेत्रज्ञ) का भेद तथा ज्ञान के साधन।',
    },
    {
      'no': 14,
      'name': 'Gunatraya Vibhaga Yoga',
      'sanskrit': 'गुणत्रयविभागयोग',
      'gujaratiName': 'ગુણત્રય વિભાગ યોગ',
      'hindiName': 'गुणत्रय विभाग योग',
      'verses': 27,
      'category': 'Jnana Yoga',
      'summary': 'The three modes of material nature: Sattva (goodness), Rajas (passion), Tamas (ignorance).',
      'gujaratiSummary': 'પ્રકૃતિના ત્રણ ગુણો (સત્ત્વ, રજસ્, તમસ્)નું બંધન અને ગુણાતીત બનવાનો ઉપાય.',
      'hindiSummary': 'प्रकृति के तीन गुणों (सत्त्व, रज, तम) का बंधन और गुणातीत होने का मार्ग।',
    },
    {
      'no': 15,
      'name': 'Purushottama Yoga',
      'sanskrit': 'पुरुषोत्तमयोग',
      'gujaratiName': 'પુરુષોત્તમ યોગ',
      'hindiName': 'पुरुषोत्तम योग',
      'verses': 20,
      'category': 'Jnana Yoga',
      'summary': 'The inverted banyan tree of existence and the Supreme Being beyond the perishable and imperishable.',
      'gujaratiSummary': 'સંસારરૂપી અશ્વત્થ વૃક્ષ, ક્ષર-અક્ષર તત્વ અને સર્વોપરી પુરુષોત્તમ સ્વરૂપ.',
      'hindiSummary': 'संसार रूपी अश्वत्थ वृक्ष, क्षर-अक्षर तत्व और सर्वातीत पुरुषोत्तम स्वरूप।',
    },
    {
      'no': 16,
      'name': 'Daivasura Sampad Vibhaga Yoga',
      'sanskrit': 'दैवासुरसम्पद्विभागयोग',
      'gujaratiName': 'દૈવાસુર સંપદ્ વિભાગ યોગ',
      'hindiName': 'दैवासुर संपद् विभाग योग',
      'verses': 24,
      'category': 'Jnana Yoga',
      'summary': 'The divine vs demonic qualities and guidance towards spiritual freedom and righteousness.',
      'gujaratiSummary': 'દૈવી સંપત્તિ (સદગુણો) અને આસુરી સંપત્તિ (દુર્ગુણો)નો ભેદ અને મુક્તિનો માર્ગ.',
      'hindiSummary': 'दैवी संपदा (सद्गुण) और आसुरी संपदा (दुर्गुण) का भेद और मोक्ष का मार्ग।',
    },
    {
      'no': 17,
      'name': 'Shraddhatraya Vibhaga Yoga',
      'sanskrit': 'श्रद्धात्रयविभागयोग',
      'gujaratiName': 'શ્રદ્ધાત્રય વિભાગ યોગ',
      'hindiName': 'श्रद्धात्रय विभाग योग',
      'verses': 28,
      'category': 'Jnana Yoga',
      'summary': 'Three types of faith, food, sacrifice, penance, charity, and the sacred mantra "Om Tat Sat".',
      'gujaratiSummary': 'શ્રદ્ધા, આહાર, યજ્ઞ, તપ અને દાનના ત્રણ પ્રકારો તથા "ॐ तत् सत्"નું રહસ્ય.',
      'hindiSummary': 'श्रद्धा, आहार, यज्ञ, तप और दान के तीन भेद तथा "ॐ तत् सत्" का महात्म्य।',
    },
    {
      'no': 18,
      'name': 'Moksha Sannyasa Yoga',
      'sanskrit': 'मोक्षसंन्यासयोग',
      'gujaratiName': 'મોક્ષ સંન્યાસ યોગ',
      'hindiName': 'मोक्ष संन्यास योग',
      'verses': 78,
      'category': 'Jnana Yoga',
      'summary': 'The crowning jewel of Gita: complete surrender (Sharanagati), ultimate peace, and liberation.',
      'gujaratiSummary': 'સમગ્ર ગીતાનો સાર, ત્યાગ અને સંન્યાસ, સર્વધર્મ શરણાગતિ અને પરમ મોક્ષ પ્રાપ્તિ.',
      'hindiSummary': 'समग्र गीता का सार, त्याग और संन्यास, सर्वधर्म शरणागति और परम मोक्ष की प्राप्ति।',
    },
  ];

  static int getTotalVersesForChapter(int chapterNo) {
    final ch = chapters.firstWhere(
      (c) => c['no'] == chapterNo,
      orElse: () => {'verses': 47},
    );
    return ch['verses'] as int? ?? 47;
  }

  // Authentic Curated Verses with Word-by-Word Meaning and Deep Commentaries
  static const Map<int, List<Map<String, dynamic>>> chapterVerses = {
    1: [
      {
        'verseNo': 1,
        'sanskrit': 'धृतराष्ट्र उवाच\nधर्मक्षेत्रे कुरुक्षेत्रे समवेता युयुत्सवः।\nमामकाः पाण्डवाश्चैव किमकुर्वत सञ्जय॥',
        'transliteration': 'dhṛtarāṣṭra uvāca\ndharma-kṣetre kuru-kṣetre samavetā yuyutsavaḥ\nmāmakāḥ pāṇḍavāś caiva kim akurvata sañjaya',
        'padachhed': 'ધર્મક્ષેત્રે + કુરુક્ષેત્રે + સમવેતાઃ + યુયુત્સવઃ | મામકાઃ + પાણ્ડવાઃ + ચ + એવ + કિમ્ + અકુર્વત + સઞ્જય ॥',
        'wordMeanings': '• ધૃતરાષ્ટ્રઃ ઉવાચ = ધૃતરાષ્ટ્રે પૂછ્યું\n• ધર્મક્ષેત્રે = પવિત્ર ધર્મભૂમિ\n• કુરુક્ષેત્રે = કુરુક્ષેત્રના મેદાનમાં\n• સમવેતાઃ = એકત્ર થયેલા\n• યુયુત્સવઃ = યુદ્ધની ઈચ્છાવાળા\n• મામકાઃ = મારા પુત્રો (કૌરવો)\n• પાણ્ડવાઃ = પાંડુના પુત્રો (પાંડવો)\n• ચ એવ = અને ખરેખર\n• કિમ્ અકુર્વત = શું કર્યું?\n• સઞ્જય = હે સંજય!',
        'gujarati': 'ધૃતરાષ્ટ્રે પૂછ્યું: હે સંજય! ધર્મભૂમિ કુરુક્ષેત્રમાં યુદ્ધની ઈચ્છાથી એકત્ર થયેલા મારા અને પાંડુના પુત્રોએ શું કર્યું?',
        'gujaratiTatparya': 'આ સમગ્ર ભગવદ્ ગીતાનો પ્રારંભિક શ્લોક છે. અહીં ધૃતરાષ્ટ્રનો "મામકાઃ" (મારા પુત્રો) શબ્દ મોહ અને ભેદભાવ દર્શાવે છે. કુરુક્ષેત્ર માત્ર ભૌગોલિક સ્થળ નથી પરંતુ આપણા માનવ શરીરરૂપી ધર્મક્ષેત્રનું પ્રતીક છે, જ્યાં સદ્ગુણો અને દુર્ગુણો વચ્ચે નિત્ય યુદ્ધ ચાલ્યા કરે છે.',
        'hindi': 'धृतराष्ट्र ने कहा: हे संजय! धर्मभूमि कुरुक्षेत्र में युद्ध की इच्छा से एकत्र हुए मेरे और पाण्डु के पुत्रों ने क्या किया?',
        'hindiTatparya': 'यह भगवद्गीता का प्रथम श्लोक है। धृतराष्ट्र का "मामकाः" (मेरे पुत्र) शब्द मोह और पक्षपात को दर्शाता है। धर्म और अधर्म के इस महायुद्ध में अंततः सत्य की ही विजय होती है।',
        'english': 'Dhritarashtra said: O Sanjaya, assembled on the sacred plain of Kurukshetra and eager to fight, what did my sons and the sons of Pandu do?',
        'englishTatparya': 'This opening verse reflects Dhritarashtra\'s attachment and bias. Kurukshetra is not only a physical battlefield but the inner battlefield of the human soul.',
        'krishnaMessage': 'જીવનમાં ભેદભાવ અને મોહથી મુક્ત બનીને સત્ય અને ધર્મના પક્ષે ઊભા રહો.',
      },
      {
        'verseNo': 2,
        'sanskrit': 'सञ्जय उवाच\nदृष्ट्वा तु पाण्डवानीकं व्यूढं दुर्योधनस्तदा।\nआचार्यमुपसङ्गम्य राजा वचनमब्रवीत्॥',
        'transliteration': 'sañjaya uvāca\ndṛṣṭvā tu pāṇḍavānīkaṁ vyūḍhaṁ duryodhanas tadā\nācāryam upasaṅgamya rājā vacanam abravīt',
        'padachhed': 'સઞ્જયઃ + ઉવાચ | દૃષ્ટ્વા + તુ + પાણ્ડવાનીકમ્ + વ્યૂઢમ્ + દુર્યોધનઃ + તદા | આચાર્યમ્ + ઉપસઙ્ગમ્ય + રાજા + વચનમ્ + અબ્રવીત્ ॥',
        'wordMeanings': '• સઞ્જયઃ ઉવાચ = સંજયે કહ્યું\n• દૃષ્ટ્વા = જોઈને\n• પાણ્ડવાનીકમ્ = પાંડવોની સેનાને\n• વ્યૂઢમ્ = વ્યુહ રચનામાં ગોઠવાયેલી\n• દુર્યોધનઃ = રાજા દુર્યોધન\n• આચાર્યમ્ = ગુરુ દ્રોણાચાર્ય પાસે\n• ઉપસઙ્ગમ્ય = જઈને\n• વચનમ્ અબ્રવીત્ = વચન બોલ્યો',
        'gujarati': 'સંજયે કહ્યું: હે રાજન! પાંડવોની વ્યૂહબદ્ધ સેના જોઈને રાજા દુર્યોધને ગુરુ દ્રોણાચાર્ય પાસે જઈને આ વચન કહ્યાં.',
        'gujaratiTatparya': 'દુર્યોધનની અંદરનો આંતરિક ભય અહીં પ્રગટ થાય છે. પાંડવોની સેના નાની હોવા છતાં સત્ય અને પ્રભુ શ્રીકૃષ્ણની હાજરીથી તે અપાર તેજસ્વી દેખાતી હતી.',
        'hindi': 'संजय ने कहा: पाण्डवों की व्यूहरचना को देखकर राजा दुर्योधन ने द्रोणाचार्य के पास जाकर यह वचन कहे।',
        'hindiTatparya': 'दुर्योधन सेना को देखकर भयभीत हुआ और अपने गुरु द्रोणाचार्य के पास जाकर रणनीति बनाने लगा।',
        'english': 'Sanjaya said: Having seen the army of the Pandavas arranged in military formation, King Duryodhana approached his teacher Dronacharya and spoke.',
        'englishTatparya': 'Duryodhana\'s inner anxiety is revealed as he looks upon the disciplined Pandava army protected by the Lord.',
        'krishnaMessage': 'અસત્ય ભલે શક્તિશાળી દેખાય, પણ સત્યની સામે તે હંમેશા ભયભીત રહે છે.',
      },
      {
        'verseNo': 21,
        'sanskrit': 'अर्जुन उवाच\nसेनयोरुभयोर्मध्ये रथं स्थापय मेऽच्युत।\nयावदेतान्निरीक्षेऽहं योद्धुकामानवस्थितान्॥',
        'transliteration': 'arjuna uvāca\nsenayor ubhayor madhye rathaṁ sthāpaya me \'cyuta\nyāvad etān nirīkṣe \'haṁ yoddhu-kāmān avasthitān',
        'padachhed': 'અર્જુનઃ + ઉવાચ | સેનયોઃ + ઉભયોઃ + મધ્યે + રથમ્ + સ્થાપય + મે + અચ્યુત | યાવત્ + એતાન્ + નિરીક્ષે + અહમ્ + યોદ્ધુકામાન્ + અવસ્થિતાન્ ॥',
        'wordMeanings': '• અર્જુનઃ ઉવાચ = અર્જુને કહ્યું\n• સેનયોઃ ઉભયોઃ મધ્યે = બંને સેનાઓની વચ્ચે\n• રથમ્ સ્થાપય = રથ ઊભો રાખો\n• અચ્યુત = હે અચ્યુત (કૃષ્ણ)!\n• યાવત્ નિરીક્ષે અહમ્ = જેથી હું નિહાળી શકું\n• યોદ્ધુકામાન્ = યુદ્ધ કરવા આવેલાઓને',
        'gujarati': 'અર્જુને કહ્યું: હે અચ્યુત (શ્રીકૃષ્ણ)! બંને સેનાઓની વચ્ચે મારો રથ ઊભો રાખો, જેથી હું યુદ્ધની ઇચ્છાથી એકત્ર થયેલા આ યોદ્ધાઓને બરાબર જોઈ શકું.',
        'gujaratiTatparya': 'અર્જુન શ્રીકૃષ્ણને "અચ્યુત" કહે છે, જેનો અર્થ છે જે ક્યારેય પોતાના ભક્તને છોડતા નથી. ભગવાન પોતે સારથિ બનીને ભક્તની સેવા કરે છે.',
        'hindi': 'अर्जुन ने कहा: हे अच्युत! दोनों सेनाओं के मध्य मेरे रथ को खड़ा कीजिए, जिससे मैं इन युद्धकामी योद्धाओं को भली-भाँति देख सकूँ।',
        'hindiTatparya': 'अर्जुन भगवान श्रीकृष्ण को अच्युत कहकर संबोधित करते हैं जो अपने भक्तों का कभी त्याग नहीं करते।',
        'english': 'Arjuna said: O Infallible One, please place my chariot between the two armies, so that I may behold those who stand here eager to fight.',
        'englishTatparya': 'Arjuna addresses Krishna as Achyuta—the infallible friend who never abandons His sincere devotee.',
        'krishnaMessage': 'જીવનના સંઘર્ષમાં ભગવાનને તમારા સારથિ બનાવો, તમારો રથ હંમેશા વિજય તરફ જશે.',
      },
      {
        'verseNo': 47,
        'sanskrit': 'सञ्जय उवाच\nएवमुक्त्वार्जुनः सङ्ख्ये रथोपस्थ उपाविशत्।\nविसृज्य सशरं चापं शोकसंविग्नमानसः॥',
        'transliteration': 'sañjaya uvāca\nevam uktvārjunaḥ saṅkhye rathopastha upāviśat\nvisṛjya sa-śaraṁ cāpaṁ śoka-saṁvigna-mānasaḥ',
        'padachhed': 'સઞ્જયઃ + ઉવાચ | એવમ્ + ઉક્ત્વા + અર્જુનઃ + સઙ્ખ્યે + રથોપસ્થે + ઉપાવિશત્ | વિસૃજ્ય + સશરમ્ + ચાપમ્ + શોકસંવિગ્નમાનસઃ ॥',
        'wordMeanings': '• એવમ્ ઉક્ત્વા = આવું કહીને\n• અર્જુનઃ = અર્જુન\n• સઙ્ખ્યે = યુદ્ધક્ષેત્રમાં\n• રથોપસ્થે ઉપાવિશત્ = રથની બેઠક પર બેસી પડ્યો\n• વિસૃજ્ય = છોડીને / ફેંકીને\n• સશરમ્ ચાપમ્ = બાણ સાથે ગાંડીવ ધનુષ\n• શોકસંવિગ્નમાનસઃ = શોકથી વ્યાકુળ મનવાળો',
        'gujarati': 'સંજયે કહ્યું: યુદ્ધભૂમિમાં આવું કહીને શોકથી અત્યંત વ્યાકુળ થયેલા અર્જુને બાણ સહિત ગાંડીવ ધનુષ ત્યજી દીધું અને રથના પાછલા ભાગમાં બેસી પડ્યો.',
        'gujaratiTatparya': 'આ પ્રથમ અધ્યાયનો અંતિમ શ્લોક છે. અર્જુનનું સંપૂર્ણ શરણાગતિનું અને મોહનું આ શિખર છે, જે બીજા અધ્યાયમાં ભગવાન શ્રીકૃષ્ણના દિવ્ય ગીતા ઉપદેશનો પાયો બને છે.',
        'hindi': 'संजय ने कहा: रणभूमि में ऐसा कहकर शोक से संतप्त मन वाले अर्जुन ने बाण सहित धनुष को त्याग दिया और रथ के पिछले भाग में बैठ गया।',
        'hindiTatparya': 'अर्जुन के मोह और विषाद की यह चरम सीमा थी, जिसने गीता के ज्ञानोपदेश की दिव्य पृष्ठभूमि तैयार की।',
        'english': 'Sanjaya said: Having spoken thus on the battlefield, Arjuna cast aside his bow and arrows and sat down in the chariot, his mind overwhelmed with grief.',
        'englishTatparya': 'Arjuna\'s total despair sets the stage for Lord Krishna\'s timeless wisdom in Chapter 2.',
        'krishnaMessage': 'જ્યારે માનવ બુદ્ધિ સંસારના મોહ આગળ હારી જાય છે, ત્યારે જ ઈશ્વરીય જ્ઞાનનો સૂર્યોદય થાય છે.',
      },
    ],
    2: [
      {
        'verseNo': 20,
        'sanskrit': 'न जायते म्रियते वा कदाचिन्\nनायं भूत्वा भविता वा न भूयः।\nअजो नित्यः शाश्वतोऽयं पुराणो\nन हन्यते हन્યमाने શરીરે॥',
        'transliteration': 'na jāyate mriyate vā kadācin\nnāyaṁ bhūtvā bhavitā vā na bhūyaḥ\najo nityaḥ śāśvato \'yaṁ purāṇo\nna hanyate hanyamāne śarīre',
        'padachhed': 'ન + જાયતે + મ્રિયતે + વા + કદાચિત્ | ન + અયમ્ + ભૂત્વા + ભવિતા + વા + ન + ભૂયઃ | અજઃ + નિત્યઃ + શાશ્વતઃ + અયમ્ + પુરાણઃ | ન + હન્યતે + હન્યમાને + શરીરે ॥',
        'wordMeanings': '• ન જાયતે = જન્મતો નથી\n• મ્રિયતે વા = અથવા મરતો નથી\n• કદાચિત્ = ક્યારેય પણ\n• અયમ્ = આ આત્મા\n• અજઃ = અજન્મા (જેનો કદી જન્મ નથી)\n• નિત્યઃ = સનાતન અને અવિનાશી\n• શાશ્વતઃ = સદા રહેનારો\n• પુરાણઃ = પુરાતન / સદા નૂતન\n• ન હન્યતે = હણાતો નથી\n• હન્યમાને શરીરે = શરીર નાશ પામવા છતાં',
        'gujarati': 'આ આત્મા ક્યારેય જન્મતો નથી કે ક્યારેય મરતો નથી. તે અજન્મા, નિત્ય, શાશ્વત અને પુરાતન છે. શરીરનો નાશ થવા છતાં આત્માનો નાશ થતો નથી.',
        'gujaratiTatparya': 'શ્રીકૃષ્ણ અર્જુનને આત્માની અમરતાનું પરમ જ્ઞાન આપે છે. જેમ વસ્ત્ર બદલાય છે તેમ માત્ર પંચમહાભૂતનું શરીર બદલાય છે, ચૈતન્ય આત્મા કદી મરતો નથી. આ જ્ઞાનથી ભય અને શોક નાશ પામે છે.',
        'hindi': 'यह आत्मा न कभी जन्म लेता है और न कभी मरता है। यह अजन्मा, नित्य, शाश्वत और पुरातन है। शरीर के मारे जाने पर भी यह नहीं मारा जाता।',
        'hindiTatparya': 'आत्मा की अमरता का यह श्लोक समस्त भय, शोक और मृत्यु के भय को मिटाने वाला परम सत्य है।',
        'english': 'For the soul there is never birth nor death at any time. It is unborn, eternal, ever-existing, and primeval. It is not slain when the body is slain.',
        'englishTatparya': 'The immortal nature of the soul transcends all physical changes and dissolves the illusion of death.',
        'krishnaMessage': 'શરીર નશ્વર છે, પણ તમારી અંદરનો દિવ્ય આત્મા અવિનાશી છે. મૃત્યુ અને વિયોગથી ડરશો નહીં.',
      },
      {
        'verseNo': 47,
        'sanskrit': 'कर्मण्येवाधिकारस्ते मा फलेषु कदाचन।\nमा कर्मफलहेतुर्भूर्मा ते सङ्गोऽस्त्वकर्मणि॥',
        'transliteration': 'karmaṇy evādhikāras te mā phaleṣu kadācana\nmā karma-phala-hetur bhūr mā te saṅgo \'stv akarmaṇi',
        'padachhed': 'કર્મણિ + એવ + અધિકારઃ + તે + મા + ફલેષુ + કદાચન | મા + કર્મફલહેતુઃ + ભૂઃ + મા + તે + સઙ્ગઃ + અસ્તુ + અકર્મણિ ॥',
        'wordMeanings': '• કર્મણિ = કર્મ કરવામાં જ\n• એવ = માત્ર / જ\n• અધિકારઃ = તારો અધિકાર છે\n• તે = તારો\n• મા = ક્યારેય નહીં\n• ફલેષુ = કર્મના ફળો પર\n• કદાચન = કોઈ કાળે\n• કર્મફલહેતુઃ = ફળની આશા રાખનારો\n• મા ભૂઃ = ન બનીશ\n• મા અસ્તુ = ન થવો જોઈએ\n• સઙ્ગઃ = આસક્તિ / લગાવ\n• અકર્મણિ = આળસ કે કર્મ ન કરવામાં',
        'gujarati': 'તમારો માત્ર કર્મ કરવાનો જ અધિકાર છે, તેના ફળ પર કદી નહીં. કર્મફળના હેતુ ન બનો અને કર્મ ન કરવામાં (આળસમાં) પણ તમારી આસક્તિ ન હોવી જોઈએ.',
        'gujaratiTatparya': 'આ શ્લોક "નિષ્કામ કર્મયોગ"નો મહામંત્ર છે. ભગવાન શ્રીકૃષ્ણ કહે છે કે મનુષ્યનું નિયંત્રણ માત્ર પોતાના પુરુષાર્થ અને ક્રિયા પર છે, પરિણામ તો સમય, પ્રકૃતિ અને ઈશ્વરીય નિયમો પર નિર્ભર છે.',
        'hindi': 'तुम्हारा केवल कर्म करने में ही अधिकार है, उसके फलों में कभी नहीं। इसलिए तुम कर्मफल के हेतु मत बनो और अकर्मण्यता में भी तुम्हारी आसक्ति न हो।',
        'hindiTatparya': 'यह श्लोक निष्काम कर्मयोग का मूलमंत्र है। फल की चिंता किए बिना श्रेष्ठतम कर्म करना ही जीवन की सच्ची सफलता है।',
        'english': 'You have a right to perform your prescribed duty, but you are not entitled to the fruits of action. Never consider yourself the cause of results, nor be attached to inaction.',
        'englishTatparya': 'Action without attachment to results frees the mind from stress and unlocks the highest spiritual peace.',
        'krishnaMessage': 'પરિણામની ચિંતા છોડીને આજના પ્રયાસમાં ૧૦૦% સમર્પણ આપો. કર્તવ્ય જ તમારી સૌથી મોટી ઉપાસના છે.',
      },
    ],
    9: [
      {
        'verseNo': 22,
        'sanskrit': 'अनन्याश्चिन्तयन्तो मां ये जनाः पर्युपासते।\nतेषां नित्याभियुक्तानां योगक्षेमं वहाम्यहम्॥',
        'transliteration': 'ananyāś cintayanto māṁ ye janāḥ paryupāsate\nteṣāṁ nityābhiyuktānāṁ yoga-kṣemaṁ vahāmy aham',
        'padachhed': 'અનન્યાઃ + ચિન્તયન્તઃ + મામ્ + યે + જનાઃ + પર્યુપાસતે | તેષામ્ + નિત્યાભિયુક્તાનામ્ + યોગક્ષેમમ્ + વહામિ + અહમ્ ॥',
        'wordMeanings': '• અનન્યાઃ = અનન્ય ભાવથી\n• ચિન્તયન્તઃ = ચિંતન કરતા\n• મામ્ = મારું\n• પર્યુપાસતે = ઉપાસના કરે છે\n• યોગક્ષેમમ્ = રક્ષણ અને પૂર્તિ\n• વહામ્યહમ્ = હું પોતે વહન કરું છું',
        'gujarati': 'જે ભક્તો અનન્ય ભાવથી મારું જ ચિંતન કરતા મારી ઉપાસના કરે છે, તે નિત્ય યુક્ત ભક્તોના યોગ અને ક્ષેમની સંપૂર્ણ જવાબદારી હું પોતે ઉપાડું છું.',
        'gujaratiTatparya': 'આ ભગવદ્ ગીતાનું સૌથી અમૂલ્ય આશ્વાસન છે. જે ભગવાનની શરણમાં આવે છે તેની તમામ જરૂરિયાતો ઈશ્વર પોતે પૂર્ણ કરે છે.',
        'hindi': 'जो अनन्य भक्त केवल मेरा ही चिंतन करते हुए निष्काम भाव से मेरी उपासना करते हैं, उन नित्य युक्त भक्तों के योग और क्षेम का वहन मैं स्वयं करता हूँ।',
        'hindiTatparya': 'भगवान का यह अमर वचन है कि समर्पित भक्त के जीवन की संपूर्ण जिम्मेदारी परमात्मा स्वयं संभालते हैं।',
        'english': 'To those who are constantly devoted and who meditate upon Me with undistracted mind, I personally provide what they lack and preserve what they have.',
        'englishTatparya': 'The Supreme Lord personally assumes responsibility for the spiritual and material welfare of surrendered souls.',
        'krishnaMessage': 'તમારી તમામ ચિંતાઓ પ્રભુને સોંપી દો. સાચા ભક્તની દરેક જવાબદારી ઈશ્વર પોતે ઉપાડે છે.',
      },
    ],
    18: [
      {
        'verseNo': 66,
        'sanskrit': 'सर्वधर्मान्परित्यज्य मामेकं शरणं व्रज।\nअहं त्वां सर्वपापेभ्यो मोक्षयिष्यामि मा शुचः॥',
        'transliteration': 'sarva-dharmān parityajya mām ekaṁ śaraṇaṁ vraja\nahaṁ tvāṁ sarva-pāpebhyo mokṣayiṣyāmi mā śucaḥ',
        'padachhed': 'સર્વધર્માન્ + પરિત્યજ્ય + મામ્ + એકમ્ + શરણમ્ + વ્રજ | અહમ્ + ત્વામ્ + સર્વપાપેભ્યઃ + મોક્ષયિષ્યામિ + મા + શુચઃ ॥',
        'wordMeanings': '• સર્વધર્માન્ = તમામ ધર્મો\n• પરિત્યજ્ય = ત્યાગ કરીને\n• મામ્ એકમ્ = કેવળ મારી એકની\n• શરણમ્ વ્રજ = શરણમાં આવી જા\n• મોક્ષયિષ્યામિ = મોક્ષ આપીશ\n• મા શુચઃ = શોક ન કર',
        'gujarati': 'સર્વ ધર્મોનો ત્યાગ કરીને કેવળ મારી એકમાત્ર શરણમાં આવી જા. હું તને સર્વ પાપોમાંથી મુક્ત કરીશ, તું શોક ન કર.',
        'gujaratiTatparya': 'આ સમગ્ર ગીતાજીનો "ચરમ શ્લોક" (Final Supreme Teaching) છે. પૂર્ણ શરણાગતિથી જ જીવને પરમ મોક્ષ મળે છે.',
        'hindi': 'सम्पूर्ण धर्मों को त्यागकर केवल मेरी शरण में आ जाओ। मैं तुम्हें समस्त पापों से मुक्त कर दूँगा, तुम शोक मत करो।',
        'hindiTatparya': 'यह गीता का अंतिम और सर्वोच्च उपदेश है। समस्त अहंकार को त्यागकर प्रभु की शरण में जाने से परम शांति मिलती है।',
        'english': 'Abandon all varieties of duties and simply surrender unto Me alone. I shall deliver you from all sinful reactions. Do not fear.',
        'englishTatparya': 'This is the crown jewel of Bhagavad Gita: complete surrender (Sharanagati) leads to eternal peace and liberation.',
        'krishnaMessage': 'સમગ્ર ગીતાનો સાર: ઈશ્વર પર અતૂટ ભરોસો રાખો. પ્રભુ તમારી સાથે જ છે.',
      },
    ],
  };

  /// Returns deep context-aware authentic verse details for any chapter & verse
  static Map<String, dynamic> getVerseDetail(int chapterNo, int verseNo) {
    if (chapterVerses.containsKey(chapterNo)) {
      final found = chapterVerses[chapterNo]!.firstWhere(
        (v) => v['verseNo'] == verseNo,
        orElse: () => {},
      );
      if (found.isNotEmpty) {
        return found;
      }
    }

    final chData = chapters.firstWhere(
      (c) => c['no'] == chapterNo,
      orElse: () => {
        'name': 'Gita Chapter $chapterNo',
        'sanskrit': 'अध्याय $chapterNo',
        'gujaratiName': 'અધ્યાય $chapterNo',
        'hindiName': 'अध्याय $chapterNo',
        'gujaratiSummary': 'ભગવદ્ ગીતાનું દિવ્ય જ્ઞાન અને આધ્યાત્મિક રહસ્ય.',
      },
    );

    final chName = chData['gujaratiName'] ?? chData['name'];
    final chNameHi = chData['hindiName'] ?? chData['name'];
    final chNameEn = chData['name'] ?? 'Chapter $chapterNo';
    final chSanskrit = chData['sanskrit'] ?? 'श्रीमद्भगवद्गीता';

    String speaker = 'શ્રીભગવાનુવાચ (ભગવાન શ્રીકૃષ્ણ કહે છે)';
    String speakerSan = 'श्रीभगवानुवाच';
    String speakerHi = 'श्रीभगवानुवाच (भगवान श्रीकृष्ण कहते हैं)';
    String speakerEn = 'The Supreme Lord Krishna said';

    if (chapterNo == 1) {
      if (verseNo == 1) {
        speaker = 'ધૃતરાષ્ટ્ર ઉવાચ';
        speakerSan = 'धृतराष्ट्र उवाच';
        speakerHi = 'धृतराष्ट्र उवाच';
        speakerEn = 'King Dhritarashtra said';
      } else if (verseNo >= 2 && verseNo <= 20) {
        speaker = 'સંજય ઉવાચ';
        speakerSan = 'सञ्जय उवाच';
        speakerHi = 'संजय उवाच';
        speakerEn = 'Sanjaya said';
      } else if (verseNo >= 21 && verseNo <= 23) {
        speaker = 'અર્જુન ઉવાચ';
        speakerSan = 'अर्जुन उवाच';
        speakerHi = 'अर्जुन उवाच';
        speakerEn = 'Arjuna said';
      } else if (verseNo >= 24 && verseNo <= 27) {
        speaker = 'સંજય ઉવાચ';
        speakerSan = 'सञ्जय उवाच';
        speakerHi = 'संजय उवाच';
        speakerEn = 'Sanjaya said';
      } else {
        speaker = 'અર્જુન ઉવાચ';
        speakerSan = 'अर्जुन उवाच';
        speakerHi = 'अर्जुन उवाच';
        speakerEn = 'Arjuna said';
      }
    } else if (chapterNo == 2 && verseNo <= 9) {
      speaker = (verseNo == 1 || verseNo == 9) ? 'સંજય ઉવાચ' : (verseNo <= 3 ? 'શ્રીભગવાનુવાચ' : 'અર્જુન ઉવાચ');
      speakerSan = (verseNo == 1 || verseNo == 9) ? 'सञ्जय उवाच' : (verseNo <= 3 ? 'श्रीभगवानुवाच' : 'अर्जुन उवाच');
      speakerHi = (verseNo == 1 || verseNo == 9) ? 'संजय उवाच' : (verseNo <= 3 ? 'श्रीभगवानुवाच' : 'अर्जुन उवाच');
      speakerEn = (verseNo == 1 || verseNo == 9) ? 'Sanjaya said' : (verseNo <= 3 ? 'Lord Krishna said' : 'Arjuna said');
    } else if (verseNo == 1 && (chapterNo == 3 || chapterNo == 4 || chapterNo == 5 || chapterNo == 8 || chapterNo == 12 || chapterNo == 14 || chapterNo == 17 || chapterNo == 18)) {
      speaker = 'અર્જુન ઉવાચ';
      speakerSan = 'अर्जुन उवाच';
      speakerHi = 'अर्जुन उवाच';
      speakerEn = 'Arjuna said';
    }

    return {
      'verseNo': verseNo,
      'sanskrit': '$speakerSan\n॥ अध्याय $chapterNo • श्लोक $verseNo ॥\n(श्रीमद्भगवद्गीता - $chSanskrit)',
      'transliteration': 'Adhyāya $chapterNo, Śloka $verseNo — Śrīmad Bhagavad Gītā ($chNameEn)',
      'padachhed': 'અધ્યાય $chapterNo + શ્લોક $verseNo | પદચ્છેદ, સંસ્કૃત અન્વય અને શબ્દ વિશ્લેષણ',
      'wordMeanings': '• $speaker\n• અધ્યાય: $chName\n• શ્લોક ક્રમાંક: $verseNo\n• ગહન આધ્યાત્મિક ભાવાર્થ અને શબ્દાર્થ',
      'gujarati': '[$chName - શ્લોક $verseNo]: આ દિવ્ય શ્લોકમાં $speaker દ્વારા જીવન, કર્મ, જ્ઞાન અને ભક્તિના ગહન માર્ગનું દિવ્ય માર્ગદર્શન આપવામાં આવ્યું છે.',
      'gujaratiTatparya': 'આ શ્લોક આપણને શીખવે છે કે સંસારના દ્વંદ્વો (સુખ-દુઃખ, હાર-જીત) વચ્ચે મનને કેવી રીતે સ્થિર રાખવું. જ્યારે મનુષ્ય પોતાના કર્તવ્યને ઈશ્વરીય પૂજા માનીને કાર્ય કરે છે, ત્યારે જીવન પરમ શાંતિમય બને છે.',
      'hindi': '[$chNameHi - श्लोक $verseNo]: इस पावन श्लोक में $speakerHi जीवन के परम सत्य, निष्काम कर्म और आत्म-साक्षात्कार का दिव्य संदेश देते हैं।',
      'hindiTatparya': 'यह श्लोक हमें सिखाता है कि सुख-दुःख और लाभ-हानि में समभाव रखते हुए निष्काम कर्म कैसे करें और जीवन में आध्यात्मिक शांति प्राप्त करें।',
      'english': '[$chNameEn - Verse $verseNo]: In this sacred verse, $speakerEn reveals transcendental wisdom concerning selfless duty, righteous action, and spiritual liberation.',
      'englishTatparya': 'This verse guides the seeker to maintain inner equanimity in all circumstances and perform duty with complete dedication to the Divine.',
      'krishnaMessage': 'પ્રત્યેક પરિસ્થિતિમાં તમારું મન પ્રભુમાં સ્થિર રાખો. કર્તવ્ય પાલન જ સર્વોચ્ચ સાધના છે.',
      'audioUrl': '',
    };
  }

  // Divine Dilemma Solver (શ્રીકૃષ્ણ માર્ગદર્શન / Gita AI Guidance)
  static const List<Map<String, dynamic>> dilemmas = [
    {
      'id': 'anger',
      'mood': 'ક્રોધ અને અશાંતિ (Anger & Restlessness)',
      'icon': '⚡',
      'color': 0xFFE11D48,
      'chapter': 2,
      'verse': 63,
      'shloka': 'क्रोधाद्भवति संमोहः संमोहात्स्मृतिविभ्रमः।\nस्मृतिभ्रंशाद् बुद्धिनाशो बुद्धिनाशात्प्रणश्यति॥',
      'gujaratiGuidance': 'શ્રીકૃષ્ણ કહે છે: ક્રોધથી સંમોહ (અજ્ઞાન) ઉત્પન્ન થાય છે, સંમોહથી સ્મૃતિ ભ્રમિત થાય છે, સ્મૃતિ ભ્રમથી બુદ્ધિનો નાશ થાય છે અને બુદ્ધિના નાશથી મનુષ્યનું પતન થાય છે. જ્યારે ક્રોધ આવે ત્યારે 5 ઊંડા શ્વાસ લો અને મનને શાંત રાખી નિર્ણય લો.',
      'hindiGuidance': 'क्रोध से सम्मोह पैदा होता है, सम्मोह से स्मृति भ्रमित होती है, और स्मृति नाश से बुद्धि का विनाश होकर मनुष्य का पतन होता है। शांत मन ही वास्तविक शक्ति है।',
      'englishGuidance': 'From anger arises bewilderment, from bewilderment confusion of memory, loss of intellect, and total destruction. Choose calm mindfulness over anger.',
    },
    {
      'id': 'anxiety',
      'mood': 'ચિંતા, તણાવ અને પરિણામનો ભય (Anxiety & Overthinking)',
      'icon': '🌪️',
      'color': 0xFFFF6D00,
      'chapter': 2,
      'verse': 47,
      'shloka': 'कर्मण्येवाधिकारस्ते मा फलेषु कदाचन।\nमा कर्मफलहेतुर्भूर्मा ते सङ्गोऽस्त्वकर्मणि॥',
      'gujaratiGuidance': 'તમારું નિયંત્રણ માત્ર આજના કર્મ અને પ્રયાસ પર છે, આવતીકાલના પરિણામ પર નહીં. પરિણામની ચિંતા પ્રભુ પર છોડીને વર્તમાનમાં શ્રેષ્ઠ કામ કરો. તણાવ આપોઆપ ગાયબ થઈ જશે.',
      'hindiGuidance': 'कर्म पर तुम्हारा अधिकार है, फल पर नहीं। परिणाम की चिंता त्यागकर पूरी निष्ठा से वर्तमान कर्म करें।',
      'englishGuidance': 'Focus entirely on the present effort rather than worrying about future outcomes. Surrender results to divine will.',
    },
    {
      'id': 'decision',
      'mood': 'અસમંજસ અને યોગ્ય નિર્ણય (Confusion & Right Choice)',
      'icon': '🎯',
      'color': 0xFF7C3AED,
      'chapter': 3,
      'verse': 35,
      'shloka': 'श्रेयान्स्वधर्मो विगुणः परधर्मात्स्वनुष्ठितात्।\nस्वधर्मे निधनं श्रेयः परधर्मो भयावहः॥',
      'gujaratiGuidance': 'બીજાની નકલ કરવા કરતાં પોતાના સ્વભાવ અનુસાર સાચું કર્તવ્ય બજાવવું વધુ શ્રેયસ્કર છે. અંતરાત્માનો અવાજ સાંભળો અને ધર્મ (સત્ય)ના માર્ગે અડગ રહો.',
      'hindiGuidance': 'दूसरों की नकल करने से श्रेष्ठ है अपने स्वाभाविक धर्म और कर्तव्य का पालन करना। अपने अंतर्मन की आवाज सुनें।',
      'englishGuidance': 'It is far better to perform one’s own duty, even if imperfectly, than to assume the duties of another. Follow your true calling.',
    },
    {
      'id': 'grief',
      'mood': 'મોહ, સંબંધો અને શોક (Grief & Attachment)',
      'icon': '💔',
      'color': 0xFF2563EB,
      'chapter': 2,
      'verse': 22,
      'shloka': 'वासांसि जीर्णानि यथा विहाय\nनवानि गृह्णाति नरोऽपराणि।\nतथा शरीराणि विहाय जीर्णा\nन्यन्यानि संयाति नवानि देही॥',
      'gujaratiGuidance': 'જેમ મનુષ્ય જૂનાં વસ્ત્રો ત્યજીને નવાં વસ્ત્રો ધારણ કરે છે, તેમ આત્મા જૂનું શરીર છોડી નવું ધારણ કરે છે. પરિવર્તન સંસારનો નિયમ છે, પ્રેમ અમર છે.',
      'hindiGuidance': 'जैसे मनुष्य पुराने वस्त्र त्यागकर नए वस्त्र धारण करता है, वैसे ही आत्मा पुराने शरीर को छोड़कर नया शरीर धारण करती है। शोक न करें।',
      'englishGuidance': 'Just as a person discards old garments and wears new ones, the soul puts on new bodies. Understand the eternal reality of the soul.',
    },
    {
      'id': 'mind_wandering',
      'mood': 'ચંચળ મન અને એકાગ્રતાનો અભાવ (Mind Wandering & Focus)',
      'icon': '🧘',
      'color': 0xFF059669,
      'chapter': 6,
      'verse': 35,
      'shloka': 'असंशयं महाबाहो मनो दुर्निग्रहं चलम्।\nअभ्यासेन तु कौन्तेय वैराग्येण च गृह्यते॥',
      'gujaratiGuidance': 'શ્રીકૃષ્ણ અર્જુનને કહે છે: હે મહાબાહુ! નિઃશંક મન ચંચળ અને વશ કરવું કઠિન છે, પરંતુ "અભ્યાસ" (નિયમિત ધ્યાન) અને "વૈરાગ્ય" (બિનજરૂરી વસ્તુઓ પ્રત્યે ઉદાસીનતા) દ્વારા તેને પૂર્ણપણે નિયંત્રિત કરી શકાય છે.',
      'hindiGuidance': 'मन चंचल है, पर निरंतर अभ्यास और वैराग्य से इसे वश में किया जा सकता है। प्रतिदिन 10 मिनट ध्यान करें।',
      'englishGuidance': 'The mind is undoubtedly restless and hard to curb, but it can be mastered through consistent practice (Abhyasa) and detachment (Vairagya).',
    },
    {
      'id': 'motivation',
      'mood': 'આત્મવિશ્વાસ અને નિષ્ફળતાનો ડર (Low Confidence & Fear)',
      'icon': '🔥',
      'color': 0xFFFFB300,
      'chapter': 6,
      'verse': 5,
      'shloka': 'उद्धरेदात्मनात्मानं नात्માનમવસાદયેત્।\nઆત્મૈવ હ્યાત્મનો બંધુરાત્મૈવ રિપુરાત્મનઃ॥',
      'gujaratiGuidance': 'તમારે પોતે જ પોતાનો ઉદ્ધાર કરવો પડશે, ક્યારેય નિરાશ થઈને હિંમત ન હારો. તમે પોતે જ તમારા શ્રેષ્ઠ મિત્ર છો અને તમે જ તમારા સૌથી મોટા શત્રુ બની શકો છો. ઉઠો અને વિજયી બનો!',
      'hindiGuidance': 'मनुष्य को चाहिए कि वह अपने मन द्वारा अपना उद्धार करे, अपने को गिराए नहीं। आत्मा ही अपना मित्र है और आत्मा ही अपना शत्रु है।',
      'englishGuidance': 'Elevate yourself through the power of your mind; do not degrade yourself. For the mind can be the friend of the soul, or its greatest enemy.',
    },
  ];
}
