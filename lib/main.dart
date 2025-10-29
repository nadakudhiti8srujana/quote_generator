import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'dart:convert';
import 'dart:ui';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

// This line is essential for making sure assets are loaded correctly.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const QuoteApp());
}

class QuoteApp extends StatelessWidget {
  const QuoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quote of the Day',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0E27),
        cardColor: const Color(0xFF1A1F3A),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          titleTextStyle: GoogleFonts.playfairDisplay(
              fontWeight: FontWeight.w700,
              fontSize: 26,
              letterSpacing: 0.5,
              color: Colors.white),
        ),
        textTheme: GoogleFonts.interTextTheme(Theme.of(context).textTheme)
            .apply(bodyColor: Colors.white70, displayColor: Colors.white70),
      ),
      home: const QuoteScreen(),
    );
  }
}

class Quote {
  final String text;
  final String author;

  Quote(this.text, this.author);

  Map<String, dynamic> toJson() => {'text': text, 'author': author};
  factory Quote.fromJson(Map<String, dynamic> json) =>
      Quote(json['text'], json['author']);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Quote &&
              runtimeType == other.runtimeType &&
              text == other.text &&
              author == other.author;

  @override
  int get hashCode => text.hashCode ^ author.hashCode;
}

class QuoteScreen extends StatefulWidget {
  const QuoteScreen({super.key});

  @override
  State<QuoteScreen> createState() => _QuoteScreenState();
}

class _QuoteScreenState extends State<QuoteScreen>
    with TickerProviderStateMixin {
  Map<String, List<Quote>> _quotes = {};
  String _selectedCategory = '';
  Quote? _currentQuote;
  bool _isLoading = true;
  List<Quote> _favoriteQuotes = [];
  int _gradientIndex = 0;
  late AnimationController _pulseController;
  late AnimationController _floatController;

  final List<Gradient> _gradients = [
    const LinearGradient(
        colors: [Color(0xFF667eea), Color(0xFF764ba2), Color(0xFFf093fb)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight),
    const LinearGradient(
        colors: [Color(0xFF4facfe), Color(0xFF00f2fe), Color(0xFF43e97b)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight),
    const LinearGradient(
        colors: [Color(0xFFfa709a), Color(0xFFfee140), Color(0xFFff6a88)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight),
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);
    _loadAllData();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    await _loadFavorites();
    await _loadQuotes();
    if (_quotes.isNotEmpty) {
      _generateRandomQuote();
    }
  }

  Future<void> _loadQuotes() async {
    try {
      final String jsonString =
      await rootBundle.loadString('assets/quotes.json');
      final Map<String, dynamic> jsonMap = json.decode(jsonString);
      final Map<String, List<Quote>> loadedQuotes = {};

      jsonMap.forEach((category, quotesList) {
        loadedQuotes[category] = (quotesList as List)
            .map((quoteJson) => Quote.fromJson(quoteJson))
            .toList();
      });
      if (mounted) {
        setState(() {
          _quotes = loadedQuotes;
          if (_quotes.keys.isNotEmpty) {
            _selectedCategory = _quotes.keys.first;
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error loading quotes: $e");
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favoriteStrings = prefs.getStringList('favoriteQuotes') ?? [];
    if (mounted) {
      setState(() {
        _favoriteQuotes = favoriteStrings
            .map((quoteString) => Quote.fromJson(json.decode(quoteString)))
            .toList();
      });
    }
  }

  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favoriteStrings =
    _favoriteQuotes.map((quote) => json.encode(quote.toJson())).toList();
    await prefs.setStringList('favoriteQuotes', favoriteStrings);
  }

  void _toggleFavorite(Quote quote) {
    setState(() {
      if (_favoriteQuotes.contains(quote)) {
        _favoriteQuotes.remove(quote);
      } else {
        _favoriteQuotes.add(quote);
      }
    });
    _saveFavorites();
  }

  void _generateRandomQuote() {
    if (_selectedCategory.isEmpty || _quotes[_selectedCategory] == null) return;
    final categoryQuotes = _quotes[_selectedCategory]!;
    if (categoryQuotes.isEmpty) {
      setState(() => _currentQuote = null);
      return;
    }
    final random = Random();
    Quote? newQuote;
    do {
      newQuote = categoryQuotes[random.nextInt(categoryQuotes.length)];
    } while (newQuote == _currentQuote && categoryQuotes.length > 1);

    setState(() {
      _currentQuote = newQuote;
      _gradientIndex = (_gradientIndex + 1) % _gradients.length;
    });
  }

  void _changeCategory(String category) {
    setState(() => _selectedCategory = category);
    _generateRandomQuote();
  }

  void _copyToClipboard() {
    if (_currentQuote == null) return;
    final quoteText = '"${_currentQuote!.text}" - ${_currentQuote!.author}';
    Clipboard.setData(ClipboardData(text: quoteText)).then((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 12),
              Text('Quote copied to clipboard!'),
            ],
          ),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
    });
  }

  void _navigateToFavorites() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) =>
              FavoritesScreen(favoriteQuotes: _favoriteQuotes)),
    );
    if (result != null && result is List<Quote>) {
      setState(() {
        _favoriteQuotes = result;
      });
      _saveFavorites();
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isFavorite =
        _currentQuote != null && _favoriteQuotes.contains(_currentQuote);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text('Quote of the Day'),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: TextButton.icon(
              onPressed: _navigateToFavorites,
              icon: const Icon(Icons.favorite_rounded, color: Colors.white, size: 20),
              label: const Text('Favorites'),
              style: TextButton.styleFrom(foregroundColor: Colors.white),
            ),
          ),
        ],
      ),
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 1500),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(gradient: _gradients[_gradientIndex]),
        child: SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: Colors.white))
              : Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8.0,
                  children: _quotes.keys.map((category) {
                    return ChoiceChip(
                      label: Text(category),
                      selected: _selectedCategory == category,
                      onSelected: (selected) => _changeCategory(category),
                    );
                  }).toList(),
                ),
                Expanded(
                  child: Center(
                    child: _currentQuote == null
                        ? Text("No quotes in this category.")
                        : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedSwitcher(
                          duration: Duration(milliseconds: 500),
                          transitionBuilder: (child, animation) {
                            return FadeTransition(opacity: animation, child: ScaleTransition(scale: animation, child: child));
                          },
                          child: Text(
                            '"${_currentQuote!.text}"',
                            key: ValueKey<String>(_currentQuote!.text),
                            style: GoogleFonts.merriweather(fontSize: 24, fontStyle: FontStyle.italic, color: Colors.white),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          '— ${_currentQuote!.author}',
                          style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? Colors.red : Colors.white),
                      onPressed: _currentQuote != null ? () => _toggleFavorite(_currentQuote!) : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.copy, color: Colors.white),
                      onPressed: _copyToClipboard,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _generateRandomQuote,
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: const Text('New Quote'),
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 30),
                      textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold)
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// --- FIX IS APPLIED BELOW ---

class FavoritesScreen extends StatefulWidget {
  final List<Quote> favoriteQuotes;
  const FavoritesScreen({super.key, required this.favoriteQuotes});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late List<Quote> _favoriteQuotes;

  @override
  void initState() {
    super.initState();
    _favoriteQuotes = List.from(widget.favoriteQuotes);
  }

  void _removeFavorite(Quote quote) {
    setState(() {
      _favoriteQuotes.remove(quote);
    });
  }

  @override
  Widget build(BuildContext context) {
    // PopScope is the modern way to handle back navigation and return data.
    return PopScope(
      // This informs the navigator whether the back action can happen.
      // We pass the updated list of favorites as the result.
      canPop: true,
      onPopInvoked: (didPop) {
        // This callback is invoked after the pop has happened.
        // We manually pop with our result data if it hasn't been popped yet by other means.
        if (didPop) return;
        Navigator.of(context).pop(_favoriteQuotes);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Favorite Quotes'),
          // *** FIX: REMOVED the custom 'leading' IconButton. ***
          // Flutter will automatically add a back arrow that respects the PopScope.
        ),
        body: Container(
          decoration: const BoxDecoration(
              gradient: LinearGradient(
                  colors: [Color(0xFFfa709a), Color(0xFFfee140)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight)),
          child: _favoriteQuotes.isEmpty
              ? const Center(
            child: Text('No favorites yet.', style: TextStyle(color: Colors.white, fontSize: 18)),
          )
              : ListView.builder(
            padding: const EdgeInsets.all(8.0),
            itemCount: _favoriteQuotes.length,
            itemBuilder: (context, index) {
              final quote = _favoriteQuotes[index];
              return Card(
                color: Colors.white.withOpacity(0.1),
                child: ListTile(
                  title: Text(quote.text, style: TextStyle(color: Colors.white)),
                  subtitle: Text(quote.author, style: TextStyle(color: Colors.white70)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    onPressed: () => _removeFavorite(quote),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
