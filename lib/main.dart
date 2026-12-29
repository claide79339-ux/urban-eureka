import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WrapLabChatApp());
}

class WrapLabChatApp extends StatelessWidget {
  const WrapLabChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WrapLab Chat Support',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFD9480F)),
        useMaterial3: true,
      ),
      home: const ChatScreen(),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  const ChatMessage({required this.text, required this.isUser});
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _awaitingComplaintDetails = false;
  String _lastIssueType = '';

  final List<ChatMessage> _messages = const [
    ChatMessage(
      text:
          'Assalam-o-Alaikum! WrapLab Online Food & Support Chat mein khush aamdeed.\n\nAap mujh se yeh pooch sakte hain:\n• WrapLab ki details aur menu\n• Branches kahan hain (Islamabad / Rawalpindi)\n• Kisi order ya food ka issue / complaint',
      isUser: false,
    ),
  ].toList();

  final List<String> _quickButtons = const [
    'WrapLab kya hai?',
    'Branches kahan hain?',
    'Menu aur prices',
    'Order thanda aaya',
    'Item missing hai',
    'Delivery late hai',
  ];

  void _sendMessage(String rawText) {
    final text = rawText.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
    });
    _controller.clear();
    _scrollToBottom();

    final reply = _generateReply(text);

    Future.delayed(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() {
        _messages.add(ChatMessage(text: reply, isUser: false));
      });
      _scrollToBottom();
    });
  }

  String _generateReply(String input) {
    final msg = input.toLowerCase();

    // Agar customer pichli complaint ki details (Order ID / Branch / Phone) bhej raha ho
    if (_awaitingComplaintDetails) {
      final hasNumber = RegExp(r'\d{3,}').hasMatch(msg);
      if (hasNumber || msg.length >= 10) {
        _awaitingComplaintDetails = false;
        final ticketId = 'WL-${1000 + Random().nextInt(9000)}';
        final issueLabel =
            _lastIssueType.isNotEmpty ? _lastIssueType : 'Food / Order Issue';
        _lastIssueType = '';
        return 'Shukriya! Aapki complaint note kar li gayi hai.\n\n'
            'Ticket ID: #$ticketId\n'
            'Issue: $issueLabel\n'
            'Details: $input\n\n'
            'WrapLab team aapki details verify kar ke jald rabta karegi. (Koi aur sawal ho to zaroor poochein!)';
      }
    }

    // Secret recipe block
    if (msg.contains('recipe') ||
        msg.contains('recpie') ||
        msg.contains('kaise banate') ||
        msg.contains('banane ka tariqa') ||
        msg.contains('formula')) {
      return 'Maazrat! WrapLab ki secret recipes aur banane ka tariqa hum share nahi karte. Lekin main aapko yeh zaroor bata sakta hoon ke kisi dish mein kaun se ingredients aur sauces shamil hain.';
    }

    // Branches location
    if (msg.contains('branch') ||
        msg.contains('brach') ||
        msg.contains('location') ||
        msg.contains('kidher') ||
        msg.contains('kidhar') ||
        msg.contains('kahan') ||
        msg.contains('address') ||
        msg.contains('islamabad') ||
        msg.contains('rawalpindi') ||
        msg.contains('saddar') ||
        msg.contains('bahria')) {
      return 'WrapLab ki branches Islamabad aur Rawalpindi mein mojood hain:\n\n'
          'Islamabad:\n'
          '• Blue Area\n'
          '• F-11 Markaz\n'
          '• I-8 Markaz\n\n'
          'Rawalpindi:\n'
          '• Saddar\n'
          '• Commercial Market (Satellite Town)\n'
          '• Bahria Town Phase 7 (Shop 9, Plot 68, Theme Park, Bahria Springs Commercial)\n\n'
          'Phase 7 contact: 0347 1898763 (Timing listings ke mutabiq raat 2 baje tak; order se pehle confirm kar lein).';
    }

    // About WrapLab / Online Food
    if (msg.contains('wraplab kya') ||
        msg.contains('wrap lab kya') ||
        msg.contains('detail') ||
        msg.contains('about') ||
        msg.contains('online food') ||
        msg.contains('order kaise')) {
      return 'WrapLab ek Arabic Fusion & Fast Food brand hai jo fresh Wraps, Al-Arab Shawarma, Rice Bowls, Hummus, Loaded Fries, aur Chicken Mandi/Madbi serve karta hai.\n\n'
          'Aap wraplab.pk ya Foodpanda se online delivery order kar sakte hain (Islamabad aur Rawalpindi mein).';
    }

    // Menu & Prices
    if (msg.contains('menu') ||
        msg.contains('price') ||
        msg.contains('rate') ||
        msg.contains('kya hai') ||
        msg.contains('dish')) {
      return 'WrapLab Menu (approx. prices — branch ke hisaab se farq ho sakta hai):\n\n'
          '• Al-Arab Shawarma — Rs. 749+\n'
          '• Chicken Wraps (Mexican, Chipotle, Jalapeno, Texas BBQ) — Rs. 749+\n'
          '• Rice Bowls (Shawarma / Crispy / Shish Tawook) — Rs. 699 se 749\n'
          '• Hummus with Pita / Shawarma Chicken — Rs. 699 / 849+\n'
          '• Chicken Mandi / Madbi — Rs. 990+ / 1,090+\n'
          '• Loaded Fries — Rs. 749\n'
          '• Single Shawarma Platter — Rs. 1,199+\n'
          '• Family Platter — Rs. 3,649+\n'
          '• All Wrap Box — Rs. 3,499+\n\n'
          'Kisi khas dish ke ingredients jaanne hon to uska naam likhein!';
    }

    // Specific food complaints
    if (msg.contains('thanda') ||
        msg.contains('cold') ||
        msg.contains('garam nahi')) {
      _awaitingComplaintDetails = true;
      _lastIssueType = 'Food thanda deliver hua';
      return 'Bahut maazrat ke aapka khana thanda aaya! Yeh hargiz nahi hona chahiye tha.\n\n'
          'Complaint log karne ke liye mujhe yeh 3 cheezein likh kar bhejein:\n'
          '1. Order Number\n'
          '2. Branch ka naam\n'
          '3. Aapka Phone Number';
    }

    if (msg.contains('missing') ||
        msg.contains('nahi aaya') ||
        msg.contains('dip') ||
        msg.contains('drink') ||
        msg.contains('fries')) {
      _awaitingComplaintDetails = true;
      _lastIssueType = 'Order mein item missing hai';
      return 'Maazrat ke aapke order mein se koi item missing tha.\n\n'
          'Please bata dein:\n'
          '1. Kaun sa item missing hai?\n'
          '2. Order Number aur Branch name\n'
          '3. Aapka Phone Number';
    }

    if (msg.contains('wrong') ||
        msg.contains('ghalat') ||
        msg.contains('galat')) {
      _awaitingComplaintDetails = true;
      _lastIssueType = 'Ghalat item / wrap deliver hua';
      return 'Is pareshani ke liye dil se maazrat! Agar aapko ghalat order ya wrap mila hai, to neeche details bhej dein:\n'
          '1. Order Number\n'
          '2. Aapne kya order kiya tha aur kya mila\n'
          '3. Branch name aur Phone Number';
    }

    if (msg.contains('late') ||
        msg.contains('der') ||
        msg.contains('delay') ||
        msg.contains('time')) {
      _awaitingComplaintDetails = true;
      _lastIssueType = 'Delivery late hui';
      return 'Delivery late hone par hum maazrat khwah hain.\n\n'
          'Check karne ke liye apna Order Number, Branch name, aur Phone Number bhej dein taake team follow-up kar sake.';
    }

    if (msg.contains('issue') ||
        msg.contains('masla') ||
        msg.contains('complain') ||
        msg.contains('shikayat') ||
        msg.contains('kharab') ||
        msg.contains('taste') ||
        msg.contains('spicy') ||
        msg.contains('mirch') ||
        msg.contains('quality')) {
      _awaitingComplaintDetails = true;
      _lastIssueType = 'Food quality / general complaint';
      return 'Aapko jo masla pesh aaya uske liye maazrat! Hum foran isay log karte hain.\n\n'
          'Baraye meherbani likh kar bhejein:\n'
          '1. Food ke sath exact kya masla hai?\n'
          '2. Order Number aur Branch name\n'
          '3. Aapka Phone Number';
    }

    // Ingredients for popular items
    if (msg.contains('al-arab') || msg.contains('shawarma')) {
      return 'Al-Arab Shawarma (Rs. 749+) mein grilled rod chicken, fresh tortilla, garlic sauce, chipotle sauce, aur pickles shamil hote hain.';
    }
    if (msg.contains('mexican')) {
      return 'Mexican Wrap (Rs. 749+) mein crispy chicken fillet, sweet and spicy sauce, aur fresh tortilla hoti hai.';
    }
    if (msg.contains('chipotle')) {
      return 'Chipotle Wrap (Rs. 749+) mein crispy chicken fillet, signature chipotle sauce, aur fresh tortilla hoti hai.';
    }
    if (msg.contains('jalapeno')) {
      return 'Jalapeno Wrap (Rs. 749+) mein crispy chicken fillet, tangy jalapeno sauce, aur fresh tortilla shamil hai.';
    }
    if (msg.contains('bbq') || msg.contains('texas')) {
      return 'Texas BBQ Wrap (Rs. 749) mein crispy chicken fillet, smoky Texas BBQ sauce, aur fresh tortilla shamil hai.';
    }
    if (msg.contains('loaded fries')) {
      return 'Loaded Fries (Rs. 749) mein french fries, crispy chicken, cheese sauce, aur upar ricotta cheese hoti hai.';
    }

    // Greetings
    if (msg.contains('salam') ||
        msg.contains('hello') ||
        msg.contains('hi') ||
        msg.contains('aoa')) {
      return 'Wa-Alaikum-Assalam! WrapLab Support hazir hai. Aap WrapLab ki branches, menu, ya kisi food issue ke baare mein pooch sakte hain.';
    }

    // Default helpful fallback
    return 'Main WrapLab ke online food, menu/prices, branches (Islamabad & Rawalpindi), aur order complaints mein madad karta hoon.\n\n'
        'Maslan poochein:\n'
        '• "Branches kahan hain?"\n'
        '• "Menu aur prices"\n'
        '• "Mera order thanda aaya hai"';
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WrapLab Support Chat'),
        backgroundColor: const Color(0xFFD9480F),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              scrollDirection: Axis.horizontal,
              itemCount: _quickButtons.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final q = _quickButtons[index];
                return ActionChip(
                  label: Text(q, style: const TextStyle(fontSize: 12)),
                  onPressed: () => _sendMessage(q),
                );
              },
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return Align(
                  alignment: msg.isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.80,
                    ),
                    decoration: BoxDecoration(
                      color: msg.isUser
                          ? const Color(0xFFD9480F)
                          : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      msg.text,
                      style: TextStyle(
                        color: msg.isUser ? Colors.white : Colors.black87,
                        fontSize: 14,
                        height: 1.35,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _sendMessage,
                      decoration: InputDecoration(
                        hintText: 'Branches, menu, ya complaint likhein...',
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFD9480F),
                    ),
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: () => _sendMessage(_controller.text),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
