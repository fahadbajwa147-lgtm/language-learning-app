import 'dart:convert';
import 'dart:math';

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

const List<WordCard> spanishCurated = [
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
];

// 500+ most common Spanish words for daily learning.
// Each entry is [Spanish word, English translation].
// Pronunciation is spoken by the Listen button.
const List<List<String>> spanishDailyWords = [
  // Numbers
  ['uno', 'one'], ['dos', 'two'], ['tres', 'three'], ['cuatro', 'four'],
  ['cinco', 'five'], ['seis', 'six'], ['siete', 'seven'], ['ocho', 'eight'],
  ['nueve', 'nine'], ['diez', 'ten'], ['once', 'eleven'], ['doce', 'twelve'],
  ['trece', 'thirteen'], ['catorce', 'fourteen'], ['quince', 'fifteen'],
  ['dieciséis', 'sixteen'], ['diecisiete', 'seventeen'], ['dieciocho', 'eighteen'],
  ['diecinueve', 'nineteen'], ['veinte', 'twenty'], ['treinta', 'thirty'],
  ['cuarenta', 'forty'], ['cincuenta', 'fifty'], ['sesenta', 'sixty'],
  ['setenta', 'seventy'], ['ochenta', 'eighty'], ['noventa', 'ninety'],
  ['cien', 'hundred'], ['mil', 'thousand'], ['primero', 'first'],
  ['segundo', 'second'], ['tercero', 'third'],
  // Time, days and months
  ['hoy', 'today'], ['mañana', 'tomorrow / morning'], ['ayer', 'yesterday'],
  ['ahora', 'now'], ['después', 'later / after'], ['antes', 'before'],
  ['siempre', 'always'], ['nunca', 'never'], ['lunes', 'Monday'],
  ['martes', 'Tuesday'], ['miércoles', 'Wednesday'], ['jueves', 'Thursday'],
  ['viernes', 'Friday'], ['sábado', 'Saturday'], ['domingo', 'Sunday'],
  ['semana', 'week'], ['mes', 'month'], ['año', 'year'], ['día', 'day'],
  ['noche', 'night'], ['hora', 'hour'], ['minuto', 'minute'],
  ['enero', 'January'], ['febrero', 'February'], ['marzo', 'March'],
  ['abril', 'April'], ['mayo', 'May'], ['junio', 'June'], ['julio', 'July'],
  ['agosto', 'August'], ['septiembre', 'September'], ['octubre', 'October'],
  ['noviembre', 'November'], ['diciembre', 'December'],
  // Family and people
  ['familia', 'family'], ['padre', 'father'], ['madre', 'mother'],
  ['hijo', 'son'], ['hija', 'daughter'], ['hermano', 'brother'],
  ['hermana', 'sister'], ['abuelo', 'grandfather'], ['abuela', 'grandmother'],
  ['bebé', 'baby'], ['niño', 'boy / child'], ['niña', 'girl'],
  ['hombre', 'man'], ['mujer', 'woman'], ['amigo', 'friend (male)'],
  ['amiga', 'friend (female)'], ['esposo', 'husband'], ['esposa', 'wife'],
  ['persona', 'person'], ['gente', 'people'], ['señor', 'sir / Mr.'],
  ['señora', 'madam / Mrs.'], ['nombre', 'name'],
  // Body
  ['cuerpo', 'body'], ['cabeza', 'head'], ['cara', 'face'], ['ojo', 'eye'],
  ['oreja', 'ear'], ['nariz', 'nose'], ['boca', 'mouth'], ['diente', 'tooth'],
  ['pelo', 'hair'], ['mano', 'hand'], ['brazo', 'arm'], ['pierna', 'leg'],
  ['pie', 'foot'], ['dedo', 'finger'], ['corazón', 'heart'],
  ['espalda', 'back'], ['estómago', 'stomach'], ['cuello', 'neck'],
  ['hombro', 'shoulder'], ['rodilla', 'knee'],
  // Food and drink
  ['pan', 'bread'], ['arroz', 'rice'], ['carne', 'meat'], ['pollo', 'chicken'],
  ['pescado', 'fish (food)'], ['huevo', 'egg'], ['leche', 'milk'],
  ['queso', 'cheese'], ['fruta', 'fruit'], ['manzana', 'apple'],
  ['plátano', 'banana'], ['naranja', 'orange'], ['verdura', 'vegetable'],
  ['ensalada', 'salad'], ['sopa', 'soup'], ['azúcar', 'sugar'],
  ['sal', 'salt'], ['café', 'coffee'], ['té', 'tea'], ['jugo', 'juice'],
  ['cerveza', 'beer'], ['vino', 'wine'], ['desayuno', 'breakfast'],
  ['almuerzo', 'lunch'], ['cena', 'dinner'], ['hambre', 'hunger'],
  ['sed', 'thirst'], ['delicioso', 'delicious'],
  // Home and objects
  ['puerta', 'door'], ['ventana', 'window'], ['mesa', 'table'],
  ['silla', 'chair'], ['cama', 'bed'], ['cocina', 'kitchen'],
  ['baño', 'bathroom'], ['habitación', 'room'], ['llave', 'key'],
  ['luz', 'light'], ['teléfono', 'phone'], ['computadora', 'computer'],
  ['papel', 'paper'], ['dinero', 'money'], ['reloj', 'clock / watch'],
  ['ropa', 'clothes'], ['zapato', 'shoe'], ['camisa', 'shirt'],
  ['pantalón', 'pants'], ['vestido', 'dress'],
  // Nature and weather
  ['sol', 'sun'], ['luna', 'moon'], ['estrella', 'star'], ['cielo', 'sky'],
  ['nube', 'cloud'], ['lluvia', 'rain'], ['nieve', 'snow'],
  ['viento', 'wind'], ['mar', 'sea'], ['río', 'river'],
  ['montaña', 'mountain'], ['árbol', 'tree'], ['flor', 'flower'],
  ['tierra', 'earth / land'], ['fuego', 'fire'], ['aire', 'air'],
  ['clima', 'weather'], ['calor', 'heat'], ['frío', 'cold'],
  ['verano', 'summer'], ['invierno', 'winter'], ['primavera', 'spring'],
  ['otoño', 'autumn'],
  // Animals
  ['caballo', 'horse'], ['vaca', 'cow'], ['cerdo', 'pig'], ['oveja', 'sheep'],
  ['pájaro', 'bird'], ['pez', 'fish (animal)'], ['león', 'lion'],
  ['tigre', 'tiger'], ['elefante', 'elephant'], ['mono', 'monkey'],
  ['oso', 'bear'], ['lobo', 'wolf'], ['zorro', 'fox'], ['conejo', 'rabbit'],
  ['ratón', 'mouse'], ['serpiente', 'snake'], ['mariposa', 'butterfly'],
  // Colors
  ['rojo', 'red'], ['azul', 'blue'], ['verde', 'green'],
  ['amarillo', 'yellow'], ['negro', 'black'], ['blanco', 'white'],
  ['gris', 'gray'], ['marrón', 'brown'], ['rosa', 'pink'],
  ['morado', 'purple'], ['dorado', 'golden'], ['plateado', 'silver'],
  // Places
  ['ciudad', 'city'], ['pueblo', 'town / village'], ['calle', 'street'],
  ['escuela', 'school'], ['hospital', 'hospital'], ['tienda', 'store'],
  ['mercado', 'market'], ['restaurante', 'restaurant'], ['hotel', 'hotel'],
  ['aeropuerto', 'airport'], ['estación', 'station'], ['parque', 'park'],
  ['playa', 'beach'], ['iglesia', 'church'], ['banco', 'bank'],
  ['oficina', 'office'], ['biblioteca', 'library'], ['museo', 'museum'],
  ['cine', 'cinema'], ['farmacia', 'pharmacy'], ['país', 'country'],
  ['mundo', 'world'], ['lugar', 'place'],
  // Transport and travel
  ['coche', 'car'], ['autobús', 'bus'], ['tren', 'train'],
  ['avión', 'airplane'], ['bicicleta', 'bicycle'], ['barco', 'boat / ship'],
  ['moto', 'motorcycle'], ['taxi', 'taxi'], ['viaje', 'trip'],
  ['boleto', 'ticket'], ['mapa', 'map'], ['camino', 'road / path'],
  ['puente', 'bridge'], ['gasolina', 'gasoline'],
  // Common verbs
  ['ser', 'to be'], ['estar', 'to be (location/feeling)'],
  ['tener', 'to have'], ['hacer', 'to do / make'], ['decir', 'to say'],
  ['ir', 'to go'], ['ver', 'to see'], ['saber', 'to know'],
  ['querer', 'to want'], ['llegar', 'to arrive'],
  ['pasar', 'to pass / happen'], ['deber', 'must / should'],
  ['poner', 'to put'], ['parecer', 'to seem'], ['quedar', 'to stay / remain'],
  ['creer', 'to believe'], ['hablar', 'to speak'],
  ['llevar', 'to carry / wear'], ['dejar', 'to leave / let'],
  ['seguir', 'to follow / continue'], ['encontrar', 'to find'],
  ['llamar', 'to call'], ['venir', 'to come'], ['pensar', 'to think'],
  ['salir', 'to leave / go out'], ['volver', 'to return'],
  ['tomar', 'to take / drink'], ['conocer', 'to know (a person)'],
  ['vivir', 'to live'], ['sentir', 'to feel'], ['tratar', 'to try / treat'],
  ['mirar', 'to look'], ['contar', 'to count / tell'],
  ['empezar', 'to start'], ['esperar', 'to wait / hope'],
  ['buscar', 'to look for'], ['existir', 'to exist'], ['entrar', 'to enter'],
  ['trabajar', 'to work'], ['escribir', 'to write'], ['perder', 'to lose'],
  ['producir', 'to produce'], ['ocurrir', 'to happen'],
  ['entender', 'to understand'], ['pedir', 'to ask for'],
  ['recibir', 'to receive'], ['recordar', 'to remember'],
  ['terminar', 'to finish'], ['permitir', 'to allow'],
  ['conseguir', 'to get / achieve'], ['comenzar', 'to begin'],
  ['servir', 'to serve'], ['sacar', 'to take out'],
  ['necesitar', 'to need'], ['resultar', 'to turn out'],
  ['cambiar', 'to change'], ['presentar', 'to present / introduce'],
  ['considerar', 'to consider'], ['oír', 'to hear'], ['jugar', 'to play'],
  ['comer', 'to eat'], ['beber', 'to drink'], ['dormir', 'to sleep'],
  ['leer', 'to read'], ['aprender', 'to learn'], ['enseñar', 'to teach'],
  ['comprar', 'to buy'], ['vender', 'to sell'], ['pagar', 'to pay'],
  ['abrir', 'to open'], ['cerrar', 'to close'], ['correr', 'to run'],
  ['caminar', 'to walk'], ['nadar', 'to swim'], ['cantar', 'to sing'],
  ['bailar', 'to dance'], ['cocinar', 'to cook'], ['limpiar', 'to clean'],
  ['estudiar', 'to study'], ['viajar', 'to travel'], ['ayudar', 'to help'],
  ['preguntar', 'to ask'], ['responder', 'to answer'],
  ['escuchar', 'to listen'], ['amar', 'to love'], ['gustar', 'to like'],
  ['encantar', 'to love / delight'], ['preferir', 'to prefer'],
  ['poder', 'can / to be able'], ['intentar', 'to try'],
  ['ganar', 'to win / earn'],
  // Adjectives
  ['bueno', 'good'], ['malo', 'bad'], ['grande', 'big'],
  ['pequeño', 'small'], ['nuevo', 'new'], ['viejo', 'old'],
  ['joven', 'young'], ['feliz', 'happy'], ['triste', 'sad'],
  ['rápido', 'fast'], ['lento', 'slow'], ['fácil', 'easy'],
  ['difícil', 'difficult'], ['importante', 'important'],
  ['diferente', 'different'], ['mismo', 'same'], ['otro', 'other / another'],
  ['último', 'last'], ['largo', 'long'], ['corto', 'short'],
  ['alto', 'tall / high'], ['bajo', 'low / short'], ['fuerte', 'strong'],
  ['débil', 'weak'], ['rico', 'rich'], ['pobre', 'poor'],
  ['limpio', 'clean'], ['sucio', 'dirty'], ['lleno', 'full'],
  ['vacío', 'empty'], ['abierto', 'open'], ['cerrado', 'closed'],
  ['caliente', 'hot'], ['cansado', 'tired'], ['enfermo', 'sick'],
  ['sano', 'healthy'], ['ocupado', 'busy'], ['libre', 'free'],
  ['listo', 'ready / smart'], ['seguro', 'sure / safe'],
  ['posible', 'possible'], ['necesario', 'necessary'],
  ['verdadero', 'true'], ['falso', 'false'], ['hermoso', 'beautiful'],
  ['feo', 'ugly'], ['interesante', 'interesting'], ['aburrido', 'boring'],
  ['divertido', 'fun'], ['serio', 'serious'], ['amable', 'kind'],
  ['tranquilo', 'calm'], ['peligroso', 'dangerous'],
  // Common everyday words
  ['sí', 'yes'], ['no', 'no'], ['y', 'and'], ['o', 'or'], ['pero', 'but'],
  ['porque', 'because'], ['cuando', 'when'], ['dónde', 'where'],
  ['cómo', 'how'], ['qué', 'what'], ['quién', 'who'], ['cuánto', 'how much'],
  ['muy', 'very'], ['mucho', 'much / many'], ['poco', 'little / few'],
  ['más', 'more'], ['menos', 'less'], ['también', 'also'],
  ['tampoco', 'neither'], ['ya', 'already'], ['todavía', 'still / yet'],
  ['aquí', 'here'], ['allí', 'there'], ['cerca', 'near'], ['lejos', 'far'],
  ['arriba', 'up'], ['abajo', 'down'], ['dentro', 'inside'],
  ['fuera', 'outside'], ['entre', 'between'], ['sobre', 'about / on'],
  ['sin', 'without'], ['con', 'with'], ['para', 'for'], ['por', 'by / for'],
  ['de', 'of / from'], ['en', 'in / on'], ['a', 'to'], ['el', 'the (masculine)'],
  ['la', 'the (feminine)'], ['un', 'a / an (masculine)'],
  ['una', 'a / an (feminine)'], ['este', 'this'], ['ese', 'that'],
  ['todo', 'all / everything'], ['nada', 'nothing'], ['algo', 'something'],
  ['alguien', 'someone'], ['nadie', 'nobody'], ['cada', 'each'],
  // Work, school and life
  ['trabajo', 'work / job'], ['maestro', 'teacher'],
  ['estudiante', 'student'], ['clase', 'class'], ['examen', 'exam'],
  ['pregunta', 'question'], ['respuesta', 'answer'], ['problema', 'problem'],
  ['idea', 'idea'], ['historia', 'story / history'], ['ejemplo', 'example'],
  ['grupo', 'group'], ['equipo', 'team'], ['gobierno', 'government'],
  ['empresa', 'company'], ['precio', 'price'], ['producto', 'product'],
  ['servicio', 'service'], ['salud', 'health'], ['médico', 'doctor'],
  ['medicina', 'medicine'], ['enfermedad', 'illness'],
  ['ejercicio', 'exercise'], ['deporte', 'sport'], ['fútbol', 'soccer'],
  ['música', 'music'], ['canción', 'song'], ['película', 'movie'],
  ['foto', 'photo'], ['carta', 'letter'], ['mensaje', 'message'],
  ['noticia', 'news'], ['verdad', 'truth'], ['mentira', 'lie'],
  ['amor', 'love'], ['vida', 'life'], ['muerte', 'death'],
  ['tiempo', 'time'], ['momento', 'moment'], ['parte', 'part'],
  ['lado', 'side'], ['punto', 'point'], ['forma', 'form / way'],
  ['caso', 'case'], ['tipo', 'type'], ['nivel', 'level'],
  ['sistema', 'system'], ['programa', 'program'],
  ['información', 'information'], ['desarrollo', 'development'],
  ['educación', 'education'], ['sociedad', 'society'],
  ['actividad', 'activity'], ['comunidad', 'community'],
  ['experiencia', 'experience'], ['proceso', 'process'],
  ['resultado', 'result'], ['cambio', 'change'], ['relación', 'relationship'],
  ['situación', 'situation'], ['área', 'area'], ['centro', 'center'],
  ['acción', 'action'], ['decisión', 'decision'], ['acuerdo', 'agreement'],
  ['atención', 'attention'], ['estudio', 'study'],
  ['conocimiento', 'knowledge'], ['lenguaje', 'language'],
  ['palabra', 'word'], ['frase', 'sentence / phrase'],
  ['idioma', 'language (foreign)'], ['diccionario', 'dictionary'],
];

final Map<String, List<WordCard>> languageData = {
  'spanish': [
    ...spanishCurated,
    ...spanishDailyWords
        .map((p) => WordCard('Daily Words', p[0], p[1], '')),
  ],
  'french': const [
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
  final Random random = Random();

  String currentLang = 'spanish';
  String currentCategory = 'All';
  int cardIndex = 0;
  bool showTranslation = false;
  int mode = 0; // 0 = flashcards, 1 = quiz

  // Learning progress saved in local storage on the phone.
  Set<String> learned = {};
  int bestScoreSpanish = 0;
  int bestScoreFrench = 0;

  int get bestScore =>
      currentLang == 'spanish' ? bestScoreSpanish : bestScoreFrench;
  int get quizQuestionCount => currentLang == 'spanish' ? 20 : 10;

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
      bestScoreSpanish = prefs.getInt('quizBestScoreSpanish') ?? 0;
      bestScoreFrench = prefs.getInt('quizBestScoreFrench') ?? 0;
    });
  }

  Future<void> saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('learnedWords', learned.toList());
    await prefs.setInt('quizBestScoreSpanish', bestScoreSpanish);
    await prefs.setInt('quizBestScoreFrench', bestScoreFrench);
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

  // A different word every day, rotating through the word bank.
  WordCard get wordOfTheDay {
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year)).inDays;
    if (currentLang == 'spanish') {
      final pair = spanishDailyWords[dayOfYear % spanishDailyWords.length];
      return WordCard('Daily Words', pair[0], pair[1], '');
    }
    final cards = languageData['french']!;
    return cards[dayOfYear % cards.length];
  }

  void setLanguage(String lang) {
    setState(() {
      currentLang = lang;
      if (lang == 'french' && currentCategory == 'Daily Words') {
        currentCategory = 'All';
      }
      cardIndex = 0;
      showTranslation = false;
      quizStarted = false;
      quizFinished = false;
    });
  }

  Future<void> speak(String text) async {
    await tts.setLanguage(currentLang == 'spanish' ? 'es-ES' : 'fr-FR');
    await tts.speak(text.replaceAll('...', ''));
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

  void shuffleCard() {
    final cards = filteredCards;
    if (cards.length < 2) return;
    int next;
    do {
      next = random.nextInt(cards.length);
    } while (next == cardIndex);
    setState(() {
      cardIndex = next;
      showTranslation = false;
    });
  }

  void startQuiz() {
    // Spanish quiz: 20 questions, all from the 513 Daily Words.
    // French quiz: 10 questions from the French cards.
    final List<WordCard> source = currentLang == 'spanish'
        ? spanishDailyWords
            .map((p) => WordCard('Daily Words', p[0], p[1], ''))
            .toList()
        : languageData[currentLang]!;
    final pool = [...source]..shuffle();
    final picked = pool.take(quizQuestionCount).toList();
    questions = picked.map((card) {
      final wrong = source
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
        if (currentLang == 'spanish') {
          if (quizScore > bestScoreSpanish) bestScoreSpanish = quizScore;
        } else {
          if (quizScore > bestScoreFrench) bestScoreFrench = quizScore;
        }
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
    final daily = wordOfTheDay;
    final categories = currentLang == 'spanish'
        ? ['All', 'Greetings', 'Vocabulary', 'Phrases', 'Grammar', 'Daily Words']
        : ['All', 'Greetings', 'Vocabulary', 'Phrases', 'Grammar'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: const Color(0xFF4527A0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Word of the Day',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        daily.word,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        daily.translation,
                        style: const TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.volume_up, color: Colors.white, size: 30),
                  onPressed: () => speak(daily.word),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: categories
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
                  card.pronunciation.isEmpty
                      ? 'Tap Listen to hear it'
                      : '(${card.pronunciation})',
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
              onPressed: () => speak(card.word),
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
            ElevatedButton.icon(
              onPressed: shuffleCard,
              icon: const Icon(Icons.shuffle),
              label: const Text('Shuffle'),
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
          Text(
            'Test yourself with $quizQuestionCount questions.\nPick the correct English translation.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
          if (bestScore > 0) ...[
            const SizedBox(height: 10),
            Text(
              'Your best score: $bestScore / $quizQuestionCount',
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
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () => setState(() => mode = 0),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('Back'),
          ),
        ],
      );
    }

    if (quizFinished) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'You scored $quizScore / ${questions.length}\nBest score: $bestScore / $quizQuestionCount',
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
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () => setState(() {
              quizStarted = false;
              quizFinished = false;
            }),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('Back'),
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
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: () => setState(() {
            quizStarted = false;
            quizFinished = false;
          }),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: const Text('Back'),
        ),
      ],
    );
  }
}
