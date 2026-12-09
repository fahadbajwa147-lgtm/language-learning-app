import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class WordCard {
  final String category;
  final String word;
  final String translation;
  final String pronunciation;
  const WordCard(this.category, this.word, this.translation, this.pronunciation);
}

class QuizQuestion {
  final String word;
  final String correct;
  final List<String> options;
  QuizQuestion(this.word, this.correct, this.options);
}

const Map<String, List<WordCard>> languageData = {
  'spanish': [
    WordCard('Greetings', 'Hola', 'Hello', 'OH-lah'),
    WordCard('Greetings', 'Buenos días', 'Good morning', 'BWEH-nohs DEE-ahs'),
    WordCard('Greetings', 'Buenas noches', 'Good night', 'BWEH-nahs NOH-chehs'),
    WordCard('Greetings', 'Gracias', 'Thank you', 'GRAH-see-ahs'),
    WordCard('Greetings', 'Por favor', 'Please', 'por fah-VOR'),
    WordCard('Greetings', 'Adiós', 'Goodbye', 'ah-dee-OHS'),
    WordCard('Vocabulary', 'Agua', 'Water', 'AH-gwah'),
    WordCard('Vocabulary', 'Casa', 'House', 'KAH-sah'),
    WordCard('Vocabulary', 'Libro', 'Book', 'LEE-broh'),
    WordCard('Vocabulary', 'Perro', 'Dog', 'PEH-rroh'),
    WordCard('Vocabulary', 'Gato', 'Cat', 'GAH-toh'),
    WordCard('Vocabulary', 'Comida', 'Food', 'koh-MEE-dah'),
    WordCard('Phrases', '¿Cómo estás?', 'How are you?', 'KOH-moh ehs-TAHS'),
    WordCard('Phrases', 'Muy bien, gracias', 'Very well, thank you', 'mwee bee-EN, GRAH-see-ahs'),
    WordCard('Phrases', '¿Dónde está el baño?', 'Where is the bathroom?', 'DOHN-deh ehs-TAH el BAH-nyoh'),
    WordCard('Phrases', 'No entiendo', "I don't understand", 'noh en-tee-EN-doh'),
    WordCard('Phrases', '¿Cuánto cuesta?', 'How much does it cost?', 'KWAHN-toh KWES-tah'),
    WordCard('Phrases', 'Me llamo...', 'My name is...', 'meh YAH-moh'),
    WordCard('Grammar', 'Yo soy', 'I am', 'yoh soy'),
    WordCard('Grammar', 'Tú eres', 'You are', 'too EH-rehs'),
    WordCard('Grammar', 'Él / Ella es', 'He / She is', 'el / EH-yah es'),
    WordCard('Grammar', 'Nosotros somos', 'We are', 'noh-SOH-trohs SOH-mohs'),
    WordCard('Grammar', 'Yo tengo', 'I have', 'yoh TEN-goh'),
    WordCard('Grammar', 'Yo quiero', 'I want', 'yoh kee-EH-roh'),
  ],
  'french': [
    WordCard('Greetings', 'Bonjour', 'Hello / Good morning', 'bon-ZHOOR'),
    WordCard('Greetings', 'Bonsoir', 'Good evening', 'bon-SWAHR'),
    WordCard('Greetings', 'Bonne nuit', 'Good night', 'bon NWEE'),
    WordCard('Greetings', 'Merci', 'Thank you', 'mehr-SEE'),
    WordCard('Greetings', "S'il vous plaît", 'Please', 'seel voo PLEH'),
    WordCard('Greetings', 'Au revoir', 'Goodbye', 'oh ruh-VWAHR'),
    WordCard('Vocabulary', 'Eau', 'Water', 'oh'),
    WordCard('Vocabulary', 'Maison', 'House', 'meh-ZON'),
    WordCard('Vocabulary', 'Livre', 'Book', 'LEE-vruh'),
    WordCard('Vocabulary', 'Chien', 'Dog', 'shee-EN'),
    WordCard('Vocabulary', 'Chat', 'Cat', 'shah'),
    WordCard('Vocabulary', 'Nourriture', 'Food', 'noo-ree-TOOR'),
    WordCard('Phrases', 'Comment allez-vous ?', 'How are you?', 'koh-mahn tah-leh-VOO'),
    WordCard('Phrases', 'Très bien, merci', 'Very well, thank you', 'treh bee-EN, mehr-SEE'),
    WordCard('Phrases', 'Où sont les toilettes ?', 'Where is the bathroom?', 'oo son leh twah-LET'),
    WordCard('Phrases', 'Je ne comprends pas', "I don't understand", 'zhuh nuh kom-PRAHN pah'),
    WordCard('Phrases', 'Combien ça coûte ?', 'How much does it cost?', 'kom-bee-EN sah KOOT'),
    WordCard('Phrases', "Je m'appelle...", 'My name is...', 'zhuh mah-PEL'),
    WordCard('Grammar', 'Je suis', 'I am', 'zhuh SWEE'),
    WordCard('Grammar', 'Tu es', 'You are', 'too EH'),
    WordCard('Grammar', 'Il / Elle est', 'He / She is', 'eel / el EH'),
    WordCard('Grammar', 'Nous sommes', 'We are', 'noo SOM'),
    WordCard('Grammar', "J'ai", 'I have', 'zheh'),
    WordCard('Grammar', 'Je veux', 'I want', 'zhuh VUH'),
  ],
};

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Language Learning',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4527A0)),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

// Decides the first screen: if a user is already logged in on this
// phone, go straight to Home; otherwise show Login / Sign Up.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  String? loggedInName;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  Future<void> checkLogin() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      loggedInName = prefs.getString('loggedInName');
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (loggedInName != null) {
      return HomePage(userName: loggedInName!);
    }
    return const AuthPage();
  }
}

// Login and Sign Up screen. Accounts are saved in local storage
// on the phone (shared_preferences).
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isLogin = true;
  bool hidePassword = true;
  String errorMessage = '';

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  Future<Map<String, dynamic>> loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('users');
    if (raw == null) return {};
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> saveUsers(Map<String, dynamic> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('users', jsonEncode(users));
  }

  Future<void> goHome(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('loggedInName', name);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => HomePage(userName: name)),
    );
  }

  Future<void> signUp() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text;

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      setState(() => errorMessage = 'Please fill in all fields.');
      return;
    }
    if (!email.contains('@')) {
      setState(() => errorMessage = 'Please enter a valid email.');
      return;
    }
    if (password.length < 6) {
      setState(() => errorMessage = 'Password must be at least 6 characters.');
      return;
    }

    final users = await loadUsers();
    if (users.containsKey(email)) {
      setState(() => errorMessage = 'This email is already registered. Please login.');
      return;
    }
    users[email] = {'name': name, 'password': password};
    await saveUsers(users);
    await goHome(name);
  }

  Future<void> login() async {
    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() => errorMessage = 'Please fill in all fields.');
      return;
    }

    final users = await loadUsers();
    final user = users[email];
    if (user == null) {
      setState(() => errorMessage = 'No account found with this email. Please sign up.');
      return;
    }
    if (user['password'] != password) {
      setState(() => errorMessage = 'Wrong password. Please try again.');
      return;
    }
    await goHome(user['name'] as String);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4527A0), Color(0xFF7E57C2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(26),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.school, size: 56, color: Color(0xFF4527A0)),
                    const SizedBox(height: 10),
                    const Text(
                      'Language Learning',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF311B92),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isLogin ? 'Welcome back! Login to continue.' : 'Create your account to start learning.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 22),
                    if (!isLogin) ...[
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Full Name',
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: passwordController,
                      obscureText: hidePassword,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock),
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(
                            hidePassword ? Icons.visibility : Icons.visibility_off,
                          ),
                          onPressed: () =>
                              setState(() => hidePassword = !hidePassword),
                        ),
                      ),
                    ),
                    if (errorMessage.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        errorMessage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xFFC62828)),
                      ),
                    ],
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: isLogin ? login : signUp,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4527A0),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: Text(
                        isLogin ? 'Login' : 'Sign Up',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => setState(() {
                        isLogin = !isLogin;
                        errorMessage = '';
                      }),
                      child: Text(
                        isLogin
                            ? "Don't have an account? Sign Up"
                            : 'Already have an account? Login',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final String userName;
  const HomePage({super.key, required this.userName});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FlutterTts tts = FlutterTts();

  String currentLang = 'spanish';
  String currentCategory = 'All';
  int cardIndex = 0;
  bool showTranslation = false;
  int mode = 0; // 0 = flashcards, 1 = quiz

  // Learning progress saved in local storage on the phone.
  Set<String> learned = {};
  int bestScore = 0;

  // Quiz state
  bool quizStarted = false;
  bool quizFinished = false;
  List<QuizQuestion> questions = [];
  int quizIndex = 0;
  int quizScore = 0;
  bool quizAnswered = false;
  String? selectedOption;

  @override
  void initState() {
    super.initState();
    loadProgress();
  }

  Future<void> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      learned = (prefs.getStringList('learnedWords') ?? []).toSet();
      bestScore = prefs.getInt('quizBestScore') ?? 0;
    });
  }

  Future<void> saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('learnedWords', learned.toList());
    await prefs.setInt('quizBestScore', bestScore);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('loggedInName');
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AuthPage()),
    );
  }

  List<WordCard> get filteredCards => languageData[currentLang]!
      .where((c) => currentCategory == 'All' || c.category == currentCategory)
      .toList();

  void setLanguage(String lang) {
    setState(() {
      currentLang = lang;
      cardIndex = 0;
      showTranslation = false;
      quizStarted = false;
      quizFinished = false;
    });
  }

  Future<void> speakWord() async {
    final card = filteredCards[cardIndex];
    await tts.setLanguage(currentLang == 'spanish' ? 'es-ES' : 'fr-FR');
    await tts.speak(card.word.replaceAll('...', ''));
  }

  void toggleLearned() {
    final card = filteredCards[cardIndex];
    final key = '$currentLang|${card.word}';
    setState(() {
      if (learned.contains(key)) {
        learned.remove(key);
      } else {
        learned.add(key);
      }
    });
    saveProgress();
  }

  void startQuiz() {
    final pool = [...languageData[currentLang]!]..shuffle();
    final picked = pool.take(10).toList();
    questions = picked.map((card) {
      final wrong = languageData[currentLang]!
          .where((c) => c.translation != card.translation)
          .toList()
        ..shuffle();
      final options = [card.translation, ...wrong.take(3).map((c) => c.translation)]
        ..shuffle();
      return QuizQuestion(card.word, card.translation, options);
    }).toList();
    setState(() {
      quizStarted = true;
      quizFinished = false;
      quizIndex = 0;
      quizScore = 0;
      quizAnswered = false;
      selectedOption = null;
    });
  }

  void answerQuestion(String option) {
    if (quizAnswered) return;
    setState(() {
      quizAnswered = true;
      selectedOption = option;
      if (option == questions[quizIndex].correct) quizScore++;
    });
  }

  void nextQuestion() {
    if (quizIndex < questions.length - 1) {
      setState(() {
        quizIndex++;
        quizAnswered = false;
        selectedOption = null;
      });
    } else {
      setState(() {
        quizFinished = true;
        if (quizScore > bestScore) bestScore = quizScore;
      });
      saveProgress();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Language Learning'),
        backgroundColor: const Color(0xFF4527A0),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: logout,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Hello, ${widget.userName}! 👋',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF311B92),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Text('Spanish'),
                    selected: currentLang == 'spanish',
                    onSelected: (_) => setLanguage('spanish'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChoiceChip(
                    label: const Text('French'),
                    selected: currentLang == 'french',
                    onSelected: (_) => setLanguage('french'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Text('Flashcards'),
                    selected: mode == 0,
                    onSelected: (_) => setState(() => mode = 0),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChoiceChip(
                    label: const Text('Quiz'),
                    selected: mode == 1,
                    onSelected: (_) => setState(() => mode = 1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            mode == 0 ? buildLearnTab() : buildQuizTab(),
          ],
        ),
      ),
    );
  }

  Widget buildLearnTab() {
    final cards = filteredCards;
    final card = cards[cardIndex];
    final isLearned = learned.contains('$currentLang|${card.word}');
    final total = languageData[currentLang]!.length;
    final done = languageData[currentLang]!
        .where((c) => learned.contains('$currentLang|${c.word}'))
        .length;
    final percent = total == 0 ? 0 : (done / total * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          children: ['All', 'Greetings', 'Vocabulary', 'Phrases', 'Grammar']
              .map((cat) => ChoiceChip(
                    label: Text(cat),
                    selected: currentCategory == cat,
                    onSelected: (_) => setState(() {
                      currentCategory = cat;
                      cardIndex = 0;
                      showTranslation = false;
                    }),
                  ))
              .toList(),
        ),
        const SizedBox(height: 16),
        Text('Progress: $done of $total words learned ($percent%)'),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: total == 0 ? 0 : done / total,
          minHeight: 14,
          borderRadius: BorderRadius.circular(8),
          color: const Color(0xFF4527A0),
          backgroundColor: const Color(0xFFE0E0E0),
        ),
        const SizedBox(height: 18),
        Card(
          color: const Color(0xFFF3E5F5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFCE93D8), width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
            child: Column(
              children: [
                Text(
                  '${card.category} · Card ${cardIndex + 1} of ${cards.length}',
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(height: 14),
                Text(
                  card.word,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF311B92),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '(${card.pronunciation})',
                  style: const TextStyle(fontSize: 16, color: Color(0xFF7E57C2)),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 30,
                  child: showTranslation
                      ? Text(
                          card.translation,
                          style: const TextStyle(
                            fontSize: 22,
                            color: Color(0xFF2E7D32),
                          ),
                        )
                      : null,
                ),
                SizedBox(
                  height: 22,
                  child: isLearned
                      ? const Text(
                          '✓ Learned',
                          style: TextStyle(
                            color: Color(0xFF2E7D32),
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            ElevatedButton(
              onPressed: cardIndex == 0
                  ? null
                  : () => setState(() {
                        cardIndex--;
                        showTranslation = false;
                      }),
              child: const Text('Previous'),
            ),
            ElevatedButton.icon(
              onPressed: speakWord,
              icon: const Icon(Icons.volume_up),
              label: const Text('Listen'),
            ),
            ElevatedButton(
              onPressed: () =>
                  setState(() => showTranslation = !showTranslation),
              child: Text(showTranslation ? 'Hide Translation' : 'Show Translation'),
            ),
            ElevatedButton(
              onPressed: cardIndex == cards.length - 1
                  ? null
                  : () => setState(() {
                        cardIndex++;
                        showTranslation = false;
                      }),
              child: const Text('Next'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: toggleLearned,
          style: ElevatedButton.styleFrom(
            backgroundColor:
                isLearned ? Colors.grey : const Color(0xFF2E7D32),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: Text(isLearned ? 'Learned ✓ (tap to undo)' : 'Mark as Learned'),
        ),
      ],
    );
  }

  Widget buildQuizTab() {
    if (!quizStarted) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Test yourself with 10 questions.\nPick the correct English translation.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16),
          ),
          if (bestScore > 0) ...[
            const SizedBox(height: 10),
            Text(
              'Your best score: $bestScore / 10',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: startQuiz,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4527A0),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('Start Quiz'),
          ),
        ],
      );
    }

    if (quizFinished) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'You scored $quizScore / ${questions.length}\nBest score: $bestScore / 10',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              color: Color(0xFF311B92),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: startQuiz,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4527A0),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('Play Again'),
          ),
        ],
      );
    }

    final q = questions[quizIndex];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Question ${quizIndex + 1} of ${questions.length} · Score: $quizScore',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 14),
        Text(
          q.word,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFF311B92),
          ),
        ),
        const SizedBox(height: 20),
        ...q.options.map((option) {
          Color? bg;
          Color? fg;
          if (quizAnswered && option == q.correct) {
            bg = const Color(0xFF2E7D32);
            fg = Colors.white;
          } else if (quizAnswered && option == selectedOption) {
            bg = const Color(0xFFC62828);
            fg = Colors.white;
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ElevatedButton(
              onPressed: () => answerQuestion(option),
              style: ElevatedButton.styleFrom(
                backgroundColor: bg ?? const Color(0xFFEDE7F6),
                foregroundColor: fg ?? const Color(0xFF311B92),
                padding: const EdgeInsets.symmetric(vertical: 14),
                alignment: Alignment.centerLeft,
              ),
              child: Text(option, style: const TextStyle(fontSize: 16)),
            ),
          );
        }),
        if (quizAnswered)
          ElevatedButton(
            onPressed: nextQuestion,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4527A0),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text(
              quizIndex == questions.length - 1 ? 'See Result' : 'Next Question',
            ),
          ),
      ],
    );
  }
}
