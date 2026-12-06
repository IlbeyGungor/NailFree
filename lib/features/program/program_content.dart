typedef ActivityContent = ({
  List<String> title,
  List<String> objective,
  List<String> description,
  List<String> practice,
  List<String> reflection,
  int minutes,
});

typedef ContinuationContent = ({
  List<String> titlePrefix,
  List<List<String>> practiceByWeek,
});

const programTriggers = {
  'work': ['Working', 'Arbeiten', 'Trabajar', 'Travailler', 'Çalışmak'],
  'study': ['Studying', 'Lernen', 'Estudiar', 'Étudier', 'Ders çalışmak'],
  'tv': [
    'Watching TV',
    'Fernsehen',
    'Ver la tele',
    'Regarder la télé',
    'Televizyon izlemek'
  ],
  'phone': [
    'Using your phone',
    'Handy nutzen',
    'Usar el móvil',
    'Utiliser le téléphone',
    'Telefon kullanmak'
  ],
  'stress': [
    'During stress',
    'Bei Stress',
    'En momentos de estrés',
    'En situation de stress',
    'Stresli anlar'
  ],
  'boredom': [
    'When bored',
    'Bei Langeweile',
    'Cuando te aburres',
    'Quand l’ennui arrive',
    'Sıkıldığında'
  ],
  'concentration': [
    'While concentrating',
    'Beim Konzentrieren',
    'Al concentrarte',
    'En se concentrant',
    'Odaklanırken'
  ],
  'edge': [
    'A rough nail edge',
    'Eine raue Nagelkante',
    'Un borde áspero',
    'Un bord rugueux',
    'Pürüzlü tırnak kenarı'
  ],
};

const programAlternatives = {
  'object': [
    'Hold a small object',
    'Einen kleinen Gegenstand halten',
    'Sujeta un objeto pequeño',
    'Tenir un petit objet',
    'Küçük bir nesne tut'
  ],
  'lap': [
    'Rest hands on your lap',
    'Hände locker auf den Schoß legen',
    'Apoya las manos en el regazo',
    'Poser les mains sur les cuisses',
    'Ellerini kucağında dinlendir'
  ],
  'fist': [
    'Gently close your hands',
    'Hände locker schließen',
    'Cierra las manos con suavidad',
    'Fermer doucement les mains',
    'Ellerini hafifçe kapa'
  ],
  'relax': [
    'Pause and relax your hands',
    'Innehalten und die Hände entspannen',
    'Haz una pausa y relaja las manos',
    'Faire une pause et détendre les mains',
    'Dur ve ellerini gevşet'
  ],
  'file': [
    'Use a clean nail file gently',
    'Eine saubere Nagelfeile vorsichtig verwenden',
    'Usa con cuidado una lima limpia',
    'Utiliser doucement une lime propre',
    'Temiz bir törpüyü nazikçe kullan'
  ],
  'activity': [
    'Pick a comfortable hand activity',
    'Eine angenehme Handbeschäftigung wählen',
    'Elige una actividad cómoda para las manos',
    'Choisir une activité confortable pour les mains',
    'Ellerin için rahat bir etkinlik seç'
  ],
};

const evidenceContexts = {
  'prevalence': [
    'A 2022 clinical review cites an estimated 20–30% in the general population. Estimates vary by age and study. This is not a precise current worldwide adult rate.',
    'Eine klinische Übersichtsarbeit von 2022 nennt geschätzte 20–30 % in der Allgemeinbevölkerung. Die Schätzungen variieren nach Alter und Studie; dies ist keine präzise weltweite Quote für Erwachsene.',
    'Una revisión clínica de 2022 cita una estimación del 20–30 % en la población general. Varía según la edad y el estudio, y no es una tasa mundial actual precisa para adultos.',
    'Une revue clinique de 2022 cite une estimation de 20 à 30 % dans la population générale. Les estimations varient selon l’âge et l’étude. Il ne s’agit pas d’un taux mondial précis chez les adultes.',
    '2022 tarihli bir klinik derleme genel nüfus için %20–30 tahmini verir. Tahminler yaşa ve çalışmaya göre değişir. Bu, güncel ve kesin bir küresel yetişkin oranı değildir.',
  ],
  'growth': [
    'Fingernails grew an average of 3.47 mm per month among 22 healthy young adults in this 2010 study. Use this average as an illustration only.',
    'Bei 22 gesunden jungen Erwachsenen wuchsen Fingernägel in dieser Studie von 2010 durchschnittlich 3,47 mm pro Monat. Der Mittelwert dient nur der Veranschaulichung.',
    'En este estudio de 2010, las uñas de 22 adultos jóvenes sanos crecieron una media de 3,47 mm al mes. El promedio es solo ilustrativo.',
    'Dans cette étude de 2010, les ongles de 22 jeunes adultes en bonne santé ont poussé de 3,47 mm par mois en moyenne. Cette moyenne est donnée à titre illustratif.',
    '2010 çalışmasında 22 sağlıklı genç yetişkinin el tırnakları ayda ortalama 3,47 mm uzadı. Ortalama yalnızca örnek hesaplama içindir.',
  ],
  'adultHabitReversal': [
    'In a small randomized trial of 30 adults, 15 received habit reversal training across three sessions and 15 discussed nail biting as the control. Nail length increased 22% and 3%, respectively. This finding concerns the intervention studied.',
    'In einer kleinen randomisierten Studie erhielten 15 von 30 Erwachsenen drei Sitzungen Gewohnheitsumkehrtraining. Die anderen 15 besprachen als Kontrollgruppe das Nägelkauen. Die Nagellänge nahm um 22 % bzw. 3 % zu. Das Ergebnis gilt für die untersuchte Intervention.',
    'En un pequeño ensayo aleatorizado con 30 adultos, 15 asistieron a tres sesiones de reversión del hábito y los otros 15 hablaron sobre morderse las uñas como control. La longitud aumentó un 22 % y un 3 %, respectivamente. El dato se refiere a esa intervención.',
    'Dans un petit essai randomisé chez 30 adultes, 15 ont suivi trois séances de renversement des habitudes et 15 ont discuté du rongement des ongles comme groupe témoin. La longueur des ongles a augmenté de 22 % et de 3 %, respectivement. Ce résultat porte sur cette intervention.',
    '30 yetişkinle yapılan küçük bir rastgele atamalı çalışmada 15 kişi üç oturumluk alışkanlık tersine çevirme eğitimi aldı. Kontrol grubundaki 15 kişi tırnak yeme hakkında konuştu. Tırnak uzunluğu sırasıyla %22 ve %3 arttı. Sonuç, incelenen müdahaleye aittir.',
  ],
  'habitReversalComponents': [
    'The review describes awareness, competing responses, and social support as components of habit reversal training.',
    'Die Übersichtsarbeit beschreibt Bewusstwerden, alternative Reaktionen und soziale Unterstützung als Bestandteile der Gewohnheitsumkehr.',
    'La revisión describe la toma de conciencia, las respuestas alternativas y el apoyo social como elementos de la reversión del hábito.',
    'La revue décrit la prise de conscience, les réponses concurrentes et le soutien social comme composantes du renversement des habitudes.',
    'Derleme, farkındalık, alternatif tepkiler ve sosyal desteği alışkanlık tersine çevirme eğitiminin bileşenleri olarak ele alır.',
  ],
  'implementationIntentions': [
    'A meta-analysis of 94 independent tests examined how specific if–then plans support goal achievement across different settings.',
    'Eine Metaanalyse von 94 unabhängigen Tests untersuchte, wie konkrete Wenn-dann-Pläne die Zielerreichung in verschiedenen Situationen unterstützen.',
    'Un metaanálisis de 94 pruebas independientes examinó cómo los planes concretos «si… entonces…» ayudan a alcanzar metas en distintos ámbitos.',
    'Une méta-analyse de 94 tests indépendants a étudié comment des plans précis « si… alors… » aident à atteindre des objectifs dans différents contextes.',
    '94 bağımsız testi kapsayan bir meta-analiz, belirli eğer-o zaman planlarının farklı ortamlarda hedeflere ulaşmayı nasıl desteklediğini inceledi.',
  ],
};

const _descriptions0 = [
  'Observe one detail without judging the moment. Awareness can develop before, during, or after a movement.',
  'Beobachte ein Detail ohne Wertung. Bewusstsein kann vor, während oder nach einer Bewegung entstehen.',
  'Observa un detalle sin juzgar. Puedes darte cuenta antes, durante o después del movimiento.',
  'Observe un détail sans jugement. La prise de conscience peut arriver avant, pendant ou après le geste.',
  'Bir ayrıntıyı yargılamadan gözlemle. Farkındalık hareketten önce, hareket sırasında ya da sonrasında oluşabilir.'
];

const _descriptions1 = [
  'Rehearsing a comfortable response at a calm time gives you something familiar to try later.',
  'Eine ruhige Probe macht eine angenehme Reaktion vertrauter.',
  'Ensayar una respuesta cómoda en calma te prepara para probarla más adelante.',
  'Répéter une réponse confortable au calme permet de la retrouver plus facilement ensuite.',
  'Rahat bir karşılığı sakin bir anda prova etmek, daha sonra denemeni kolaylaştırabilir.'
];

const _descriptions2 = [
  'A small physical change can make the next response easier to remember or use.',
  'Eine kleine Änderung im Umfeld kann die nächste Reaktion erleichtern.',
  'Un cambio pequeño en el entorno puede ayudarte a recordar o usar tu próxima respuesta.',
  'Un petit changement dans l’environnement peut aider à se rappeler ou utiliser la prochaine réponse.',
  'Çevrendeki küçük bir değişiklik bir sonraki karşılığı hatırlamayı veya uygulamayı kolaylaştırabilir.'
];

const _descriptions3 = [
  'A plan can include missed days and changes of routine. Earlier practice stays part of your progress.',
  'Ein Plan kann Pausen und Routinewechsel berücksichtigen. Frühere Übungen bleiben Teil deines Fortschritts.',
  'Un plan puede incluir pausas y cambios de rutina. La práctica anterior sigue formando parte de tu progreso.',
  'Un plan peut prévoir des pauses et des changements de routine. Les exercices précédents restent acquis.',
  'Bir plan ara verilen günleri ve rutin değişikliklerini kapsayabilir. Önceki çalışmalar ilerlemenin parçası olarak kalır.'
];

const _descriptions4 = [
  'Choose what you want to keep practicing based on what you actually found useful.',
  'Wähle anhand deiner Erfahrungen aus, was du weiter üben möchtest.',
  'Decide qué seguir practicando según lo que de verdad te resultó útil.',
  'Choisis ce que tu veux continuer à pratiquer selon ce qui t’a réellement aidé.',
  'Gerçekten yararlı bulduğun şeylere göre neye devam etmek istediğini seç.'
];

const _reflections0 = [
  'What detail would be easiest to notice again?',
  'Welches Detail könntest du leicht wieder bemerken?',
  '¿Qué detalle te sería fácil volver a notar?',
  'Quel détail serait facile à remarquer de nouveau ?',
  'Hangi ayrıntıyı yeniden fark etmek kolay olurdu?'
];

const _reflections1 = [
  'What made the response comfortable or awkward?',
  'Was machte die Reaktion angenehm oder umständlich?',
  '¿Qué hizo que la respuesta resultara cómoda o difícil?',
  'Qu’est-ce qui a rendu la réponse confortable ou difficile ?',
  'Bu karşılığı ne rahat ya da zor kıldı?'
];

const _reflections2 = [
  'Was the new option within easy reach?',
  'War die neue Möglichkeit leicht erreichbar?',
  '¿La nueva opción estaba a mano?',
  'La nouvelle option était-elle à portée de main ?',
  'Yeni seçenek elinin altında mıydı?'
];

const _reflections3 = [
  'What would make your next attempt easier?',
  'Was würde den nächsten Versuch erleichtern?',
  '¿Qué facilitaría tu próximo intento?',
  'Qu’est-ce qui rendrait le prochain essai plus facile ?',
  'Bir sonraki denemeni ne kolaylaştırırdı?'
];

const _reflections4 = [
  'What is one next step you can realistically repeat?',
  'Welchen nächsten Schritt kannst du realistisch wiederholen?',
  '¿Qué paso siguiente podrías repetir de forma realista?',
  'Quelle prochaine étape peux-tu réellement répéter ?',
  'Gerçekçi biçimde tekrar edebileceğin bir sonraki adım nedir?'
];

const List<ActivityContent> programActivities = [
  // Day 1
  (
    title: [
      'Notice your hands',
      'Die Hände wahrnehmen',
      'Observa tus manos',
      'Observer ses mains',
      'Ellerini fark et',
    ],
    objective: [
      'Identify your usual hand position.',
      'Die gewohnte Handposition erkennen.',
      'Identifica la posición habitual de tus manos.',
      'Repérer la position habituelle de ses mains.',
      'Ellerinin olağan konumunu belirle.',
    ],
    description: _descriptions0,
    practice: [
      'Pause once while doing an ordinary task and notice where each hand is resting. Write down what you were doing if you want to.',
      'Halte bei einer Alltagstätigkeit kurz inne und achte darauf, wo deine Hände liegen. Halte auf Wunsch fest, was du gerade machst.',
      'Haz una pausa en una tarea normal y observa dónde descansa cada mano. Si quieres, anota lo que hacías.',
      'Fais une pause pendant une tâche ordinaire et regarde où reposent tes mains. Note ton activité si tu le souhaites.',
      'Gündelik bir iş sırasında dur ve her elinin nerede durduğunu fark et. İstersen ne yaptığını not al.',
    ],
    reflection: _reflections0,
    minutes: 2,
  ),
  // Day 2
  (
    title: [
      'Follow the first movement',
      'Die erste Bewegung erkennen',
      'Observa el primer movimiento',
      'Repérer le premier geste',
      'İlk hareketi izle',
    ],
    objective: [
      'Recall the earliest movement you remember.',
      'Sich an die früheste erinnerte Bewegung erinnern.',
      'Recuerda el primer movimiento que puedas identificar.',
      'Se rappeler le premier geste dont on se souvient.',
      'Hatırlayabildiğin en erken hareketi belirle.',
    ],
    description: _descriptions0,
    practice: [
      'Think of a recent episode and trace the first movement you remember, such as a hand leaving the desk.',
      'Denke an eine kürzliche Situation und erinnere dich an die erste Bewegung, etwa eine Hand, die sich vom Tisch hebt.',
      'Recuerda un episodio reciente y busca el primer movimiento que recuerdes, como separar la mano de la mesa.',
      'Pense à un épisode récent et repère le premier geste dont tu te souviens, comme une main qui quitte le bureau.',
      'Yakın zamandaki bir olayı düşün ve elin masadan kalkması gibi hatırladığın ilk hareketi belirle.',
    ],
    reflection: _reflections0,
    minutes: 2,
  ),
  // Day 3
  (
    title: [
      'Spot the setting',
      'Den Ort erkennen',
      'Identifica el entorno',
      'Repérer le lieu',
      'Ortamı fark et',
    ],
    objective: [
      'Identify a physical context where biting tends to happen.',
      'Eine Umgebung erkennen, in der Nägelkauen häufig vorkommt.',
      'Identifica un lugar donde suela ocurrir.',
      'Identifier un cadre où le rongement arrive souvent.',
      'Tırnak yemenin sık gerçekleştiği bir ortamı belirle.',
    ],
    description: _descriptions0,
    practice: [
      'Choose one setting where you often bite. Observe where you sit or stand and what your hands usually do there.',
      'Wähle einen Ort, an dem du oft kaust. Beobachte, wo du sitzt oder stehst und was deine Hände dort tun.',
      'Elige un lugar donde suelas morderte las uñas. Observa dónde te sientas o estás de pie y qué hacen tus manos.',
      'Choisis un endroit où tu te ronges souvent les ongles. Observe ta position et l’activité de tes mains.',
      'Tırnaklarını sık yediğin bir ortam seç. Nerede durduğunu ve ellerinin genellikle ne yaptığını gözlemle.',
    ],
    reflection: _reflections0,
    minutes: 3,
  ),
  // Day 4
  (
    title: [
      'Name the sensation',
      'Ein Gefühl benennen',
      'Nombra la sensación',
      'Nommer la sensation',
      'Duyumu adlandır',
    ],
    objective: [
      'Describe one body sensation without needing to act on it.',
      'Eine Körperempfindung benennen, ohne darauf reagieren zu müssen.',
      'Describe una sensación corporal sin tener que actuar.',
      'Décrire une sensation corporelle sans avoir à y réagir.',
      'Bir bedensel duyumu ona göre hareket etmek zorunda kalmadan anlat.',
    ],
    description: _descriptions0,
    practice: [
      'If you notice an urge, name one physical sensation in a few words. If none comes up, practice during a calm moment.',
      'Wenn du einen Impuls bemerkst, benenne eine körperliche Empfindung. Du kannst auch in einem ruhigen Moment üben.',
      'Si notas un impulso, describe con pocas palabras una sensación física. Puedes practicar en un momento tranquilo.',
      'Si tu remarques une envie, nomme une sensation physique en quelques mots. Tu peux aussi t’exercer au calme.',
      'Bir dürtüyü fark edersen bedensel bir duyumu birkaç sözcükle anlat. Olmazsa sakin bir anda pratik yap.',
    ],
    reflection: _reflections0,
    minutes: 2,
  ),
  // Day 5
  (
    title: [
      'Catch a transition',
      'Einen Übergang bemerken',
      'Detecta una transición',
      'Repérer une transition',
      'Bir geçişi yakala',
    ],
    objective: [
      'Observe hand position during a routine transition.',
      'Die Handposition bei einem gewohnten Wechsel beobachten.',
      'Observa la posición de las manos durante una transición habitual.',
      'Observer la position des mains lors d’un changement habituel.',
      'Olağan bir geçişte ellerinin konumunu gözlemle.',
    ],
    description: _descriptions0,
    practice: [
      'Notice your hand position when switching tasks today, such as when closing a meeting or picking up your phone.',
      'Achte beim Aufgabenwechsel auf deine Handposition, etwa nach einem Meeting oder wenn du dein Handy nimmst.',
      'Fíjate en tus manos al cambiar de actividad, como al terminar una reunión o coger el móvil.',
      'Observe la position de tes mains en changeant d’activité, par exemple à la fin d’une réunion ou en prenant ton téléphone.',
      'Toplantıyı bitirirken veya telefonu eline alırken olduğu gibi bir iş değişiminde ellerinin konumuna dikkat et.',
    ],
    reflection: _reflections0,
    minutes: 2,
  ),
  // Day 6
  (
    title: [
      'Compare two moments',
      'Zwei Momente vergleichen',
      'Compara dos momentos',
      'Comparer deux moments',
      'İki anı karşılaştır',
    ],
    objective: [
      'Distinguish a possible cue from what is common in both moments.',
      'Ein mögliches Signal von Gemeinsamkeiten unterscheiden.',
      'Distingue una posible señal de lo que comparten los dos momentos.',
      'Distinguer un signal possible des éléments communs aux deux moments.',
      'Olası bir işareti iki anda ortak olan ayrıntılardan ayır.',
    ],
    description: _descriptions0,
    practice: [
      'Compare a moment with an urge to one without. Look for an observable difference, such as hand position or what you were doing.',
      'Vergleiche einen Moment mit und einen ohne Impuls. Achte auf einen sichtbaren Unterschied, etwa die Handposition oder Tätigkeit.',
      'Compara un momento con impulso y otro sin él. Busca una diferencia observable, como la posición de las manos o tu actividad.',
      'Compare un moment avec une envie et un autre sans envie. Cherche une différence observable, comme la position des mains ou l’activité.',
      'Dürtü yaşadığın bir anı yaşamadığın bir anla karşılaştır. El konumu veya yaptığın iş gibi gözlemlenebilir bir fark ara.',
    ],
    reflection: _reflections0,
    minutes: 4,
  ),
  // Day 7
  (
    title: [
      'Keep one useful cue',
      'Ein Signal behalten',
      'Conserva una señal útil',
      'Garder un signal utile',
      'Yararlı bir işareti sakla',
    ],
    objective: [
      'Select one cue that can guide tomorrow’s practice.',
      'Ein Signal für die morgige Übung auswählen.',
      'Elige una señal que te sirva para la práctica de mañana.',
      'Choisir un signal qui guidera l’exercice de demain.',
      'Yarınki pratiğe yol gösterecek bir işaret seç.',
    ],
    description: _descriptions0,
    practice: [
      'Pick the clearest clue you noticed this week. Choose an ordinary moment tomorrow to look for it once.',
      'Wähle das deutlichste Signal dieser Woche. Nimm dir morgen einen Alltagsmoment vor, in dem du darauf achtest.',
      'Elige la señal más clara de esta semana. Escoge un momento cotidiano mañana para buscarla una vez.',
      'Garde le signal le plus clair de ta semaine. Choisis demain un moment ordinaire pour y prêter attention une fois.',
      'Bu hafta fark ettiğin en belirgin işareti seç. Yarın sıradan bir anda onu bir kez gözlemlemeyi dene.',
    ],
    reflection: _reflections0,
    minutes: 3,
  ),
  // Day 8
  (
    title: [
      'Rehearse at rest',
      'In Ruhe üben',
      'Ensaya en reposo',
      'S’exercer au calme',
      'Dinlenirken prova et',
    ],
    objective: [
      'Find a resting position that feels comfortable.',
      'Eine bequeme Ruheposition für die Hände finden.',
      'Encuentra una postura de descanso cómoda.',
      'Trouver une position de repos confortable.',
      'Ellerin için rahat bir dinlenme konumu bul.',
    ],
    description: _descriptions1,
    practice: [
      'Rest your hands comfortably for 30 seconds. Notice whether the position suits you and adjust it if needed.',
      'Lege deine Hände 30 Sekunden bequem ab. Prüfe, ob die Position passt, und ändere sie bei Bedarf.',
      'Apoya tus manos cómodamente durante 30 segundos. Ajusta la postura si lo necesitas.',
      'Laisse tes mains reposer confortablement pendant 30 secondes. Ajuste leur position si nécessaire.',
      'Ellerini 30 saniye rahatça dinlendir. Konumun sana uyup uymadığına bak ve gerekirse değiştir.',
    ],
    reflection: _reflections1,
    minutes: 2,
  ),
  // Day 9
  (
    title: [
      'Test a quiet object',
      'Einen leisen Gegenstand testen',
      'Prueba un objeto silencioso',
      'Tester un objet discret',
      'Sessiz bir nesne dene',
    ],
    objective: [
      'Learn whether a simple object fits your routine.',
      'Herausfinden, ob ein einfacher Gegenstand zur Routine passt.',
      'Averigua si un objeto sencillo encaja en tu rutina.',
      'Vérifier si un objet simple convient à ta routine.',
      'Basit bir nesnenin rutinine uyup uymadığını öğren.',
    ],
    description: _descriptions1,
    practice: [
      'Pick a small safe object you already own. Hold it lightly for a short time and check if it fits your task.',
      'Wähle einen kleinen sicheren Gegenstand, den du schon hast. Halte ihn kurz locker fest und prüfe, ob er zu deiner Tätigkeit passt.',
      'Elige un objeto pequeño y seguro que ya tengas. Sujétalo suavemente un rato y comprueba si encaja con tu actividad.',
      'Choisis un petit objet sûr que tu possèdes déjà. Tiens-le doucement un instant et vérifie s’il convient à ta tâche.',
      'Elinde bulunan küçük ve güvenli bir nesne seç. Kısa süre hafifçe tut ve yaptığın işe uyup uymadığına bak.',
    ],
    reflection: _reflections1,
    minutes: 3,
  ),
  // Day 10
  (
    title: [
      'Make an if–then plan',
      'Einen Wenn-dann-Plan bilden',
      'Crea un plan si-entonces',
      'Préparer un plan si-alors',
      'Eğer-o zaman planı kur',
    ],
    objective: [
      'Connect a recognizable cue to a safe response.',
      'Ein erkennbares Signal mit einer sicheren Reaktion verbinden.',
      'Vincula una señal reconocible con una respuesta segura.',
      'Associer un signal reconnaissable à une réponse sûre.',
      'Tanıyabileceğin bir işareti güvenli bir karşılıkla eşleştir.',
    ],
    description: _descriptions1,
    practice: [
      'Write one short plan: “If I notice my hand rising during this activity, I will rest it comfortably.” Use a response you can safely do.',
      'Schreibe einen kurzen Plan: „Wenn meine Hand bei dieser Tätigkeit hochgeht, lege ich sie bequem ab.“ Wähle eine sichere Reaktion.',
      'Escribe un plan breve: «Si noto que levanto la mano durante esta actividad, la apoyaré cómodamente». Usa una respuesta segura.',
      'Écris un plan bref : « Si je remarque ma main qui se lève pendant cette activité, je la pose confortablement. » Choisis un geste sûr.',
      'Kısa bir plan yaz: “Bu iş sırasında elimin kalktığını fark edersem onu rahat bir yere koyacağım.” Güvenli bir karşılık seç.',
    ],
    reflection: _reflections1,
    minutes: 4,
  ),
  // Day 11
  (
    title: [
      'Try a discreet alternative',
      'Eine unauffällige Alternative testen',
      'Prueba una alternativa discreta',
      'Tester une alternative discrète',
      'Dikkat çekmeyen bir seçenek dene',
    ],
    objective: [
      'Choose a response that works during conversation.',
      'Eine passende Reaktion für Gespräche finden.',
      'Elige una respuesta que funcione durante una conversación.',
      'Choisir une réponse adaptée à une conversation.',
      'Sohbet sırasında uygulayabileceğin bir karşılık seç.',
    ],
    description: _descriptions1,
    practice: [
      'Practice resting both hands on your lap or the desk during a quiet part of a conversation.',
      'Lege deine Hände in einem ruhigen Gesprächsmoment auf den Schoß oder Tisch.',
      'Practica dejar las manos en el regazo o la mesa en un momento tranquilo de una conversación.',
      'Pendant un moment calme d’une conversation, pose les deux mains sur tes cuisses ou le bureau.',
      'Bir sohbetin sakin anında iki elini kucağında ya da masada dinlendirmeyi dene.',
    ],
    reflection: _reflections1,
    minutes: 2,
  ),
  // Day 12
  (
    title: [
      'Practice while watching',
      'Beim Zuschauen üben',
      'Practica mientras miras',
      'S’exercer en regardant un écran',
      'İzlerken pratik yap',
    ],
    objective: [
      'Test a response that fits seated leisure time.',
      'Eine Reaktion für ruhige Freizeit im Sitzen testen.',
      'Prueba una respuesta que encaje con el ocio sentado.',
      'Essayer une réponse adaptée aux loisirs assis.',
      'Oturduğun boş vakitlere uygun bir karşılık dene.',
    ],
    description: _descriptions1,
    practice: [
      'When sitting down to watch something, choose a comfortable hand activity you can stop at any moment.',
      'Wenn du etwas anschaust, wähle eine angenehme Handbeschäftigung, die du jederzeit unterbrechen kannst.',
      'Al sentarte a ver algo, elige una actividad cómoda para las manos que puedas interrumpir cuando quieras.',
      'En t’installant pour regarder quelque chose, choisis une activité manuelle confortable que tu peux interrompre à tout moment.',
      'Bir şey izlemek için oturduğunda istediğin an bırakabileceğin rahat bir el etkinliği seç.',
    ],
    reflection: _reflections1,
    minutes: 3,
  ),
  // Day 13
  (
    title: [
      'Prepare a backup response',
      'Eine Ersatzreaktion vorbereiten',
      'Prepara una respuesta de reserva',
      'Préparer une réponse de secours',
      'Yedek bir karşılık hazırla',
    ],
    objective: [
      'Prepare a response that needs little or no equipment.',
      'Eine Reaktion mit wenig oder ohne Hilfsmittel vorbereiten.',
      'Prepara una respuesta que apenas necesite material.',
      'Préparer une réponse qui nécessite peu ou pas de matériel.',
      'Az araç gerektiren ya da araçsız bir karşılık hazırla.',
    ],
    description: _descriptions1,
    practice: [
      'Choose an alternative for when your favorite object or familiar seat is unavailable. Rehearse it once.',
      'Wähle eine Alternative für den Fall, dass dein Gegenstand oder Sitzplatz nicht verfügbar ist. Übe sie einmal.',
      'Elige una alternativa para cuando no tengas a mano tu objeto o asiento habitual. Ensáyala una vez.',
      'Choisis une alternative pour les moments où ton objet ou ton siège habituel est indisponible. Répète-la une fois.',
      'Sevdiğin nesne ya da oturduğun yer elinin altında olmadığında kullanabileceğin bir seçenek belirle. Bir kez prova et.',
    ],
    reflection: _reflections1,
    minutes: 3,
  ),
  // Day 14
  (
    title: [
      'Review comfort',
      'Komfort überprüfen',
      'Evalúa la comodidad',
      'Évaluer le confort',
      'Rahatlığı değerlendir',
    ],
    objective: [
      'Evaluate responses for comfort and distraction.',
      'Reaktionen auf Komfort und Ablenkung prüfen.',
      'Evalúa la comodidad y la distracción de tus respuestas.',
      'Évaluer le confort et la distraction liés aux réponses.',
      'Karşılıkları rahatlık ve dikkat dağılması açısından değerlendir.',
    ],
    description: _descriptions1,
    practice: [
      'Compare the alternatives you tried. Keep one that felt comfortable and swap out one that caused strain or distraction.',
      'Vergleiche die Alternativen. Behalte eine angenehme und ersetze eine, die angestrengt oder abgelenkt hat.',
      'Compara tus alternativas. Conserva una cómoda y cambia la que te causó tensión o distracción.',
      'Compare les alternatives essayées. Garde celle qui est confortable et remplace celle qui crée de la tension ou distrait.',
      'Denediklerini karşılaştır. Rahat olan bir seçeneği sürdür ve zorlayan ya da dikkat dağıtan bir seçeneği değiştir.',
    ],
    reflection: _reflections1,
    minutes: 4,
  ),
  // Day 15
  (
    title: [
      'Set up your space',
      'Den Platz vorbereiten',
      'Prepara tu espacio',
      'Préparer son espace',
      'Alanını hazırla',
    ],
    objective: [
      'Put a useful tool where it is easy to reach.',
      'Ein hilfreiches Hilfsmittel griffbereit platzieren.',
      'Coloca una herramienta útil al alcance.',
      'Placer un outil utile à portée de main.',
      'Yararlı bir aracı kolay ulaşılacak bir yere koy.',
    ],
    description: _descriptions2,
    practice: [
      'Put a safe alternative response within reach at a desk or seat you use often. Check that it does not interfere with the task.',
      'Lege eine sichere Alternative griffbereit an einen häufig genutzten Platz. Sie soll deine Tätigkeit nicht stören.',
      'Deja una alternativa segura al alcance en un sitio frecuente. Comprueba que no estorbe la actividad.',
      'Place une alternative sûre à portée de main dans un endroit fréquenté. Vérifie qu’elle ne gêne pas l’activité.',
      'Güvenli bir alternatif nesneyi sık kullandığın bir yerde yakına koy. İşini engellemediğini kontrol et.',
    ],
    reflection: _reflections2,
    minutes: 3,
  ),
  // Day 16
  (
    title: [
      'Choose a neutral reminder',
      'Eine neutrale Erinnerung wählen',
      'Elige un recordatorio neutro',
      'Choisir un rappel discret',
      'Tarafsız bir hatırlatıcı seç',
    ],
    objective: [
      'Choose a cue that protects your privacy.',
      'Ein Signal wählen, das die Privatsphäre wahrt.',
      'Elige una señal que proteja tu privacidad.',
      'Choisir un signal qui préserve ta vie privée.',
      'Gizliliğini koruyan bir işaret seç.',
    ],
    description: _descriptions2,
    practice: [
      'Pick a discreet cue, such as a plain sticky note. Pair it with one hand check during a usual break.',
      'Wähle ein unauffälliges Signal, etwa einen neutralen Zettel. Verbinde es mit einem Hand-Check in deiner üblichen Pause.',
      'Elige una señal discreta, como una nota neutra. Úsala para observar tus manos en una pausa habitual.',
      'Choisis un signal discret, comme un pense-bête neutre. Associe-le à un bref contrôle de la position de tes mains pendant une pause.',
      'Sade bir not gibi gizliliğini koruyan bir işaret seç. Alıştığın bir molada ellerini bir kez kontrol etmeyle eşleştir.',
    ],
    reflection: _reflections2,
    minutes: 3,
  ),
  // Day 17
  (
    title: [
      'Plan for rough edges',
      'Raue Kanten einplanen',
      'Planifica cómo cuidar bordes ásperos',
      'Anticiper les bords rugueux',
      'Pürüzlü kenarlar için plan yap',
    ],
    objective: [
      'Prepare a safe option for a rough nail edge.',
      'Eine sichere Möglichkeit für raue Nagelkanten vorbereiten.',
      'Prepara una opción segura para un borde de uña áspero.',
      'Préparer une option sûre face à un bord rugueux.',
      'Pürüzlü tırnak kenarı için güvenli bir seçenek hazırla.',
    ],
    description: _descriptions2,
    practice: [
      'If a rough edge often draws your attention, keep a clean file nearby. Use it gently on the nail edge if comfortable and leave sore skin alone.',
      'Wenn raue Kanten deine Aufmerksamkeit auf sich ziehen, halte eine saubere Feile bereit. Feile die Kante sanft, sofern angenehm, und schone wunde Haut.',
      'Si un borde rugoso llama tu atención, ten a mano una lima limpia. Úsala con suavidad en el borde si te resulta cómodo y evita la piel dolorida.',
      'Si un bord rugueux attire ton attention, garde une lime propre à proximité. Lime doucement l’ongle si c’est confortable et évite la peau douloureuse.',
      'Pürüzlü bir kenar sıkça dikkatini çekiyorsa temiz bir törpüyü yakında bulundur. Rahatsa kenarı nazikçe törpüle, ağrılı deriye dokunma.',
    ],
    reflection: _reflections2,
    minutes: 4,
  ),
  // Day 18
  (
    title: [
      'Adjust phone posture',
      'Die Handyhaltung ändern',
      'Ajusta tu postura con el móvil',
      'Adapter sa position au téléphone',
      'Telefon tutuşunu değiştir',
    ],
    objective: [
      'Find a comfortable place for your free hand.',
      'Eine bequeme Position für die freie Hand finden.',
      'Encuentra un lugar cómodo para la mano libre.',
      'Trouver une position confortable pour la main libre.',
      'Boştaki elin için rahat bir konum bul.',
    ],
    description: _descriptions2,
    practice: [
      'Sit somewhere safe and try a different comfortable position for your free hand while using your phone.',
      'Setz dich sicher hin und probiere beim Handygebrauch eine andere bequeme Position für deine freie Hand.',
      'Siéntate en un lugar seguro y prueba otra posición cómoda para la mano libre al usar el móvil.',
      'Assieds-toi en sécurité et essaie une autre position confortable pour ta main libre en utilisant ton téléphone.',
      'Güvenli bir yerde otur ve telefonu kullanırken boştaki elin için farklı bir rahat konum dene.',
    ],
    reflection: _reflections2,
    minutes: 3,
  ),
  // Day 19
  (
    title: [
      'Choose a study reset',
      'Eine Lernpause gestalten',
      'Elige una pausa de estudio',
      'Choisir une pause d’étude',
      'Bir ders molası seç',
    ],
    objective: [
      'Pair a short reset with a natural task boundary.',
      'Eine kurze Pause an ein natürliches Aufgabenende koppeln.',
      'Asocia una pausa breve con el final natural de una tarea.',
      'Associer une courte pause à la fin naturelle d’une tâche.',
      'Kısa bir molayı işin doğal bitiş noktasıyla eşleştir.',
    ],
    description: _descriptions2,
    practice: [
      'At the end of one paragraph or task, let your hands rest briefly and return to what you were doing.',
      'Lass nach einem Absatz oder einer Aufgabe kurz die Hände ruhen und mache dann weiter.',
      'Al acabar un párrafo o tarea, deja descansar unos segundos las manos y vuelve a lo que hacías.',
      'Après un paragraphe ou une tâche, laisse brièvement reposer tes mains puis reprends ton activité.',
      'Bir paragrafın ya da görevin sonunda ellerini kısa süre dinlendir, sonra yaptığın işe dön.',
    ],
    reflection: _reflections2,
    minutes: 2,
  ),
  // Day 20
  (
    title: [
      'Ask for support if wanted',
      'Bei Wunsch um Unterstützung bitten',
      'Pide apoyo si lo deseas',
      'Demander du soutien si tu le souhaites',
      'İstersen destek iste',
    ],
    objective: [
      'Name a specific kind of encouragement you would welcome.',
      'Eine konkrete gewünschte Ermutigung benennen.',
      'Identifica una forma concreta de apoyo que agradecerías.',
      'Nommer une forme concrète d’encouragement que tu apprécierais.',
      'Seni destekleyecek belirli bir cesaretlendirme biçimini tanımla.',
    ],
    description: _descriptions2,
    practice: [
      'If you want support, tell a trusted person one encouraging thing they can do. You can also write it for yourself.',
      'Wenn du Unterstützung möchtest, sag einer vertrauten Person, wie sie dich ermutigen kann. Du kannst es auch für dich aufschreiben.',
      'Si quieres apoyo, cuéntale a una persona de confianza cómo puede animarte. También puedes escribirlo para ti.',
      'Si tu souhaites du soutien, dis à une personne de confiance ce qui t’encouragerait. Tu peux aussi l’écrire pour toi.',
      'Destek istersen güvendiğin birine seni nasıl cesaretlendirebileceğini söyle. Kendin için de yazabilirsin.',
    ],
    reflection: _reflections2,
    minutes: 5,
  ),
  // Day 21
  (
    title: [
      'Check accessibility of your setup',
      'Den Aufbau überprüfen',
      'Revisa tu entorno',
      'Vérifier l’accessibilité de ton installation',
      'Düzeninin erişilebilirliğini kontrol et',
    ],
    objective: [
      'Check which parts of your setup are easy to use.',
      'Prüfen, welche Teile des Aufbaus leicht nutzbar sind.',
      'Comprueba qué partes de tu preparación son fáciles de usar.',
      'Repérer les éléments faciles à utiliser.',
      'Düzeninin hangi parçalarının kolay kullanıldığını kontrol et.',
    ],
    description: _descriptions2,
    practice: [
      'Use your setup in one everyday situation. Move, replace, or remove anything that gets in the way.',
      'Nutze deinen Aufbau in einer Alltagssituation. Verschiebe oder entferne alles, was stört.',
      'Prueba tu preparación en una situación habitual. Mueve, cambia o retira lo que estorbe.',
      'Teste ton installation dans une situation du quotidien. Déplace, remplace ou retire ce qui gêne.',
      'Düzenini günlük bir durumda dene. Engel oluşturan her şeyi taşı, değiştir veya kaldır.',
    ],
    reflection: _reflections2,
    minutes: 3,
  ),
  // Day 22
  (
    title: [
      'Respond to a setback',
      'Mit einem Rückschlag umgehen',
      'Responde a un tropiezo',
      'Réagir à un écart',
      'Bir aksaklıkla başa çık',
    ],
    objective: [
      'Name a supportive next step after biting.',
      'Einen unterstützenden nächsten Schritt nach dem Nägelkauen finden.',
      'Identifica un paso de apoyo tras morderte las uñas.',
      'Trouver une prochaine étape bienveillante après avoir rongé ses ongles.',
      'Tırnak yedikten sonra atabileceğin destekleyici bir adım belirle.',
    ],
    description: _descriptions3,
    practice: [
      'Write a kind one-sentence response you could use after biting. Add one small next action you can take immediately.',
      'Schreibe einen freundlichen Satz für den Fall, dass du kaust. Ergänze einen kleinen nächsten Schritt, den du sofort machen kannst.',
      'Escribe una frase amable para después de morderte. Añade un pequeño paso que puedas dar enseguida.',
      'Écris une phrase bienveillante pour un moment où tu te ronges les ongles. Ajoute une petite action que tu peux faire aussitôt.',
      'Tırnaklarını yedikten sonra kendine söyleyebileceğin nazik bir cümle yaz. Hemen atabileceğin küçük bir adım ekle.',
    ],
    reflection: _reflections3,
    minutes: 3,
  ),
  // Day 23
  (
    title: [
      'Practice away from home',
      'Unterwegs üben',
      'Practica fuera de casa',
      'S’exercer hors de chez soi',
      'Ev dışında pratik yap',
    ],
    objective: [
      'Find a practice you can take into another setting.',
      'Eine Übung für eine andere Umgebung finden.',
      'Encuentra una práctica que puedas llevar a otro lugar.',
      'Trouver un exercice transposable dans un autre lieu.',
      'Başka bir ortama taşıyabileceğin bir pratik bul.',
    ],
    description: _descriptions3,
    practice: [
      'Choose a comfortable hand response you can use while seated in a safe public setting. Practice once when convenient.',
      'Wähle eine angenehme Handreaktion für einen sicheren öffentlichen Sitzplatz. Übe sie einmal, wenn es passt.',
      'Elige una respuesta cómoda para usar sentado en un sitio público seguro. Practícala cuando te convenga.',
      'Choisis une réponse confortable à utiliser en étant assis dans un lieu public sûr. Pratique-la quand c’est possible.',
      'Güvenli bir kamusal yerde otururken uygulayabileceğin rahat bir karşılık seç. Uygun olduğunda bir kez dene.',
    ],
    reflection: _reflections3,
    minutes: 3,
  ),
  // Day 24
  (
    title: [
      'Change the plan for busy days',
      'Den Plan für volle Tage anpassen',
      'Adapta el plan a días ocupados',
      'Adapter le plan aux journées chargées',
      'Yoğun günler için planı değiştir',
    ],
    objective: [
      'Link a small practice to an existing habit.',
      'Eine kleine Übung mit einer bestehenden Gewohnheit verbinden.',
      'Vincula una práctica breve con un hábito existente.',
      'Associer un petit exercice à une habitude existante.',
      'Küçük bir pratiği var olan bir alışkanlıkla ilişkilendir.',
    ],
    description: _descriptions3,
    practice: [
      'Choose a practice that takes less than a minute and connect it to something you already do every day.',
      'Wähle eine Übung unter einer Minute und verbinde sie mit einer täglichen Gewohnheit.',
      'Elige una práctica de menos de un minuto y únela a algo que ya haces cada día.',
      'Choisis un exercice de moins d’une minute et associe-le à une habitude quotidienne.',
      'Bir dakikadan kısa bir pratik seç ve onu her gün zaten yaptığın bir şeyle ilişkilendir.',
    ],
    reflection: _reflections3,
    minutes: 2,
  ),
  // Day 25
  (
    title: [
      'Look at what you tracked',
      'Auf deine Einträge schauen',
      'Revisa tus registros',
      'Relire ses notes',
      'Kaydettiklerine bak',
    ],
    objective: [
      'Draw one observation from the data you actually recorded.',
      'Eine Beobachtung aus den tatsächlichen Einträgen ableiten.',
      'Extrae una observación de lo que realmente registraste.',
      'Tirer une observation des données réellement consignées.',
      'Gerçekten kaydettiğin verilerden bir gözlem çıkar.',
    ],
    description: _descriptions3,
    practice: [
      'Review any notes you chose to keep. Pick one useful observation and leave uncertain or missing entries unresolved.',
      'Schau deine freiwilligen Notizen durch. Wähle eine nützliche Beobachtung und lasse unsichere oder fehlende Einträge offen.',
      'Revisa tus notas si las guardaste. Escoge una observación útil y deja sin resolver lo que falte o sea incierto.',
      'Relis les notes que tu as gardées. Choisis une observation utile et laisse les entrées manquantes ou incertaines telles quelles.',
      'Varsa tuttuğun notları gözden geçir. Yararlı bir gözlem seç ve belirsiz veya eksik kayıtları olduğu gibi bırak.',
    ],
    reflection: _reflections3,
    minutes: 5,
  ),
  // Day 26
  (
    title: [
      'Choose a small reduction goal',
      'Ein kleines Reduktionsziel wählen',
      'Elige una meta pequeña de reducción',
      'Choisir un petit objectif de réduction',
      'Küçük bir azaltma hedefi seç',
    ],
    objective: [
      'Set a modest goal you can observe directly.',
      'Ein kleines direkt beobachtbares Ziel setzen.',
      'Fija una meta modesta que puedas observar directamente.',
      'Fixer un objectif modeste et directement observable.',
      'Doğrudan gözlemleyebileceğin küçük bir hedef belirle.',
    ],
    description: _descriptions3,
    practice: [
      'Define a behavior you can observe, such as trying an alternative once during a usual TV break this week.',
      'Bestimme ein beobachtbares Verhalten, etwa diese Woche in einer Fernsehpause einmal eine Alternative auszuprobieren.',
      'Define una conducta observable, como probar una alternativa una vez en una pausa habitual al ver la tele esta semana.',
      'Définis un comportement observable, par exemple essayer une alternative pendant une pause télé cette semaine.',
      'Bu hafta normal bir televizyon molasında bir kez alternatif denemek gibi gözlemleyebileceğin bir davranış belirle.',
    ],
    reflection: _reflections3,
    minutes: 4,
  ),
  // Day 27
  (
    title: [
      'Compare practice, if you choose',
      'Übungen nach Wunsch vergleichen',
      'Compara tu práctica si quieres',
      'Comparer sa pratique, si tu le souhaites',
      'İstersen çalışmalarını karşılaştır',
    ],
    objective: [
      'Recognize one change in the way you practice.',
      'Eine Veränderung beim Üben erkennen.',
      'Identifica un cambio en tu manera de practicar.',
      'Repérer un changement dans ta manière de pratiquer.',
      'Pratik yapma biçimindeki bir değişimi fark et.',
    ],
    description: _descriptions3,
    practice: [
      'Name one thing that changed in your practice. If you have photos, view them only if you find it helpful and avoid drawing health conclusions.',
      'Benenne eine Änderung beim Üben. Falls du Fotos hast, sieh sie dir nur an, wenn es dir hilft, und ziehe daraus keine gesundheitlichen Schlüsse.',
      'Nombra un cambio en tu práctica. Mira tus fotos solo si te ayudan y evita sacar conclusiones médicas.',
      'Nomme un changement dans ta pratique. Regarde tes photos si cela t’aide et évite d’en tirer des conclusions médicales.',
      'Pratiğinde değişen bir şeyi söyle. Fotoğrafların varsa yalnızca yararlı geliyorsa bak ve sağlıkla ilgili sonuç çıkarmaktan kaçın.',
    ],
    reflection: _reflections3,
    minutes: 4,
  ),
  // Day 28
  (
    title: [
      'Write your reset plan',
      'Den Wiedereinstieg planen',
      'Escribe tu plan de vuelta',
      'Écrire son plan de reprise',
      'Yeniden başlama planını yaz',
    ],
    objective: [
      'Plan a gentle return after an interruption.',
      'Einen sanften Wiedereinstieg nach einer Unterbrechung planen.',
      'Planifica una vuelta amable después de una interrupción.',
      'Prévoir une reprise en douceur après une interruption.',
      'Ara verdikten sonra nazikçe geri dönmeyi planla.',
    ],
    description: _descriptions3,
    practice: [
      'Choose one cue, one response, and one supportive phrase you can use after an interrupted week.',
      'Wähle ein Signal, eine Reaktion und einen freundlichen Satz für den Wiedereinstieg nach einer unterbrochenen Woche.',
      'Elige una señal, una respuesta y una frase de apoyo para después de una semana interrumpida.',
      'Choisis un signal, une réponse et une phrase encourageante après une semaine interrompue.',
      'Ara verdiğin bir haftadan sonra kullanabileceğin bir işaret, bir karşılık ve bir destek cümlesi seç.',
    ],
    reflection: _reflections3,
    minutes: 5,
  ),
  // Day 29
  (
    title: [
      'Pick what to keep',
      'Auswählen, was bleibt',
      'Elige qué conservar',
      'Choisir quoi garder',
      'Neyi sürdüreceğini seç',
    ],
    objective: [
      'Choose a practice worth repeating next month.',
      'Eine Übung für den nächsten Monat auswählen.',
      'Elige una práctica que merezca repetirse el mes próximo.',
      'Choisir un exercice à reprendre le mois prochain.',
      'Önümüzdeki ay tekrarlamaya değer bir pratik seç.',
    ],
    description: _descriptions4,
    practice: [
      'Choose one practice from the past month you want to keep. Decide when and where you will try it next.',
      'Wähle eine Übung des letzten Monats aus, die du beibehalten möchtest. Entscheide, wann und wo du sie wieder probierst.',
      'Elige una práctica del mes anterior que quieras mantener. Decide cuándo y dónde la probarás de nuevo.',
      'Choisis un exercice du mois passé à conserver. Décide quand et où tu le referas.',
      'Geçen aydan sürdürmek istediğin bir pratik seç. Ne zaman ve nerede yeniden deneyeceğine karar ver.',
    ],
    reflection: _reflections4,
    minutes: 4,
  ),
  // Day 30
  (
    title: [
      'Set a next check-in',
      'Den nächsten Check-in planen',
      'Fija tu próxima revisión',
      'Prévoir le prochain bilan',
      'Sonraki kontrolü belirle',
    ],
    objective: [
      'Set a check-in that fits your preferred level of tracking.',
      'Einen Check-in passend zur gewünschten Erfassung planen.',
      'Fija una revisión acorde al seguimiento que prefieras.',
      'Prévoir un bilan adapté au suivi que tu souhaites.',
      'İstediğin takip düzeyine uygun bir kontrol günü belirle.',
    ],
    description: _descriptions4,
    practice: [
      'Pick a realistic date to revisit your plan. Decide whether you want a brief reflection, a private photo, or a pause from tracking.',
      'Wähle ein realistisches Datum für die nächste Überprüfung. Entscheide dich für eine kurze Reflexion, ein privates Foto oder eine Pause beim Erfassen.',
      'Elige una fecha realista para revisar tu plan. Decide si prefieres una reflexión breve, una foto privada o una pausa en el seguimiento.',
      'Choisis une date réaliste pour revoir ton plan. Décide si tu veux une courte réflexion, une photo privée ou une pause dans le suivi.',
      'Planını yeniden değerlendirmek için gerçekçi bir tarih belirle. Kısa düşünme, özel fotoğraf veya takibe ara verme seçeneklerinden birini seç.',
    ],
    reflection: _reflections4,
    minutes: 4,
  ),
];

const List<ContinuationContent> programContinuations = [
  (titlePrefix: ['', '', '', '', ''], practiceByWeek: []),
  (
    titlePrefix: [
      'Adapt · ',
      'Anpassen · ',
      'Adaptar · ',
      'Adapter · ',
      'Uyarla · '
    ],
    practiceByWeek: [
      [
        'Repeat today’s exercise in a different familiar setting. Compare one cue across the two settings.',
        'Wiederhole die Übung in einer anderen vertrauten Umgebung. Vergleiche ein Signal in beiden Situationen.',
        'Repite el ejercicio en otro entorno familiar. Compara una señal en los dos lugares.',
        'Répète l’exercice dans un autre cadre familier. Compare un signal entre les deux situations.',
        'Bugünkü çalışmayı tanıdık başka bir ortamda tekrarla. İki ortamdaki bir işareti karşılaştır.'
      ],
      [
        'Test your response during a different activity today. Keep a backup for when either hand is busy.',
        'Teste die Reaktion bei einer anderen Tätigkeit. Halte eine Ersatzreaktion für beschäftigte Hände bereit.',
        'Prueba la respuesta en otra actividad. Conserva una alternativa para cuando tengas una mano ocupada.',
        'Teste la réponse dans une autre activité. Prévois une solution de secours quand une main est occupée.',
        'Karşılığını farklı bir iş sırasında dene. Bir elin doluyken kullanabileceğin bir yedek belirle.'
      ],
      [
        'Try an arrangement that works away from your usual setup. Use something you already have.',
        'Teste einen Aufbau, der außerhalb deines üblichen Platzes funktioniert. Nutze etwas Vorhandenes.',
        'Prueba una preparación que funcione fuera de tu sitio habitual. Usa algo que ya tengas.',
        'Essaie un aménagement utilisable ailleurs. Utilise ce que tu as déjà.',
        'Her zamanki düzeninin dışında işe yarayan bir düzen dene. Elindekilerden faydalan.'
      ],
      [
        'Imagine a changed schedule next week. Move today’s practice to an available moment and test it once.',
        'Stelle dir einen geänderten Wochenplan vor. Verschiebe die Übung auf einen passenden Zeitpunkt und teste sie einmal.',
        'Imagina un cambio de horario la próxima semana. Coloca la práctica en un momento libre y pruébala una vez.',
        'Imagine un changement d’horaire la semaine prochaine. Déplace l’exercice à un moment disponible et essaie-le une fois.',
        'Gelecek hafta programının değiştiğini düşün. Bugünkü pratiği uygun bir ana taşı ve bir kez dene.'
      ],
      [
        'Pick one adaptation that made practice easier this month. Decide whether it replaces or complements your original routine.',
        'Wähle eine Anpassung, die diesen Monat geholfen hat. Entscheide, ob sie deine ursprüngliche Routine ergänzt oder ersetzt.',
        'Elige una adaptación útil de este mes. Decide si complementa o sustituye tu rutina original.',
        'Choisis une adaptation utile ce mois-ci. Décide si elle remplace ou complète ta routine initiale.',
        'Bu ay pratiği kolaylaştıran bir uyarlama seç. İlk rutinini destekleyeceğine mi yoksa değiştireceğine mi karar ver.'
      ],
    ],
  ),
  (
    titlePrefix: [
      'Maintain · ',
      'Beibehalten · ',
      'Mantener · ',
      'Maintenir · ',
      'Sürdür · '
    ],
    practiceByWeek: [
      [
        'Choose an early cue that still matters. Plan to check it once this week during an ordinary routine you expect to keep.',
        'Wähle ein frühes Signal, das weiterhin wichtig ist. Prüfe es einmal in einer gewohnten Situation in dieser Woche.',
        'Elige una señal temprana que aún te sirva. Revísala una vez esta semana en una rutina que puedas mantener.',
        'Choisis un signal précoce encore utile. Observe-le une fois cette semaine pendant une routine durable.',
        'Hâlâ önem taşıyan erken bir işareti seç. Bu hafta sürdürmeyi beklediğin sıradan bir rutinde onu bir kez kontrol et.'
      ],
      [
        'Do the briefest comfortable version of today’s response. Write an if–then sentence you can remember without opening the app.',
        'Übe die kürzeste angenehme Version dieser Reaktion. Formuliere einen Wenn-dann-Satz, den du ohne App im Kopf behältst.',
        'Haz la versión más breve y cómoda de la respuesta. Escribe una frase si-entonces que puedas recordar sin abrir la aplicación.',
        'Fais la version la plus brève et confortable de cette réponse. Formule une phrase si-alors que tu peux retenir sans ouvrir l’application.',
        'Bugünkü karşılığın en kısa ve rahat biçimini dene. Uygulamayı açmadan hatırlayabileceğin bir eğer-o zaman cümlesi yaz.'
      ],
      [
        'Remove one cue or tool you rarely use. Keep the simplest part of your setup and see whether it is sufficient.',
        'Entferne ein selten genutztes Signal oder Hilfsmittel. Prüfe, ob der einfachste Teil deines Aufbaus genügt.',
        'Retira una señal o herramienta que apenas uses. Conserva la parte más simple y comprueba si basta.',
        'Retire un signal ou un outil rarement utilisé. Garde l’élément le plus simple et vérifie si cela suffit.',
        'Nadiren kullandığın bir işareti ya da aracı kaldır. Düzeninin en sade parçasını koru ve yeterli olup olmadığına bak.'
      ],
      [
        'Create a minimal version of this exercise for a week when you have less energy. Choose one gentle way to restart afterward.',
        'Entwirf eine Minimalversion für eine Woche mit weniger Energie. Wähle einen schonenden Wiedereinstieg danach.',
        'Crea una versión mínima para una semana con menos energía. Elige una forma amable de retomarla después.',
        'Crée une version minimale pour une semaine où tu as moins d’énergie. Prévois une reprise en douceur.',
        'Daha az enerjin olduğu bir hafta için çalışmanın en basit hâlini hazırla. Sonrasında nazikçe yeniden başlama yolu seç.'
      ],
      [
        'Pick one long-term routine to keep and one form of tracking you can pause. Set your own date to revisit the decision.',
        'Wähle eine langfristige Routine und eine Form der Erfassung, die pausieren kann. Plane selbst eine erneute Überprüfung.',
        'Elige una rutina a mantener y un registro que puedas pausar. Fija tu propia fecha para revisar la decisión.',
        'Choisis une routine à garder et un suivi que tu peux mettre en pause. Fixe ta date pour revoir cette décision.',
        'Sürdüreceğin uzun vadeli bir rutin ve ara verebileceğin bir takip biçimi seç. Kararını yeniden değerlendireceğin tarihi belirle.'
      ],
    ],
  ),
];
