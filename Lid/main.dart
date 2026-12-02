import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const LiveCardGameApp());
}

class LiveCardGameApp extends StatelessWidget {
  const LiveCardGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Live & Cards Room',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF11131A),
      ),
      home: const CardGameRoomScreen(),
    );
  }
}

class PlayingCardModel {
  final String suit; // ♠ ♥ ♦ ♣
  final String label; // A, 2..10, J, Q, K
  final int value;

  const PlayingCardModel({
    required this.suit,
    required this.label,
    required this.value,
  });

  bool get isRed => suit == '♥' || suit == '♦';

  static List<PlayingCardModel> buildShuffledDeck() {
    const suits = ['♠', '♥', '♦', '♣'];
    const ranks = [
      ('2', 2),
      ('3', 3),
      ('4', 4),
      ('5', 5),
      ('6', 6),
      ('7', 7),
      ('8', 8),
      ('9', 9),
      ('10', 10),
      ('J', 11),
      ('Q', 12),
      ('K', 13),
      ('A', 14),
    ];

    final deck = <PlayingCardModel>[];
    for (final suit in suits) {
      for (final (label, value) in ranks) {
        deck.add(PlayingCardModel(suit: suit, label: label, value: value));
      }
    }
    deck.shuffle(Random());
    return deck;
  }
}

class CardGameRoomScreen extends StatefulWidget {
  const CardGameRoomScreen({super.key});

  @override
  State<CardGameRoomScreen> createState() => _CardGameRoomScreenState();
}

class _CardGameRoomScreenState extends State<CardGameRoomScreen> {
  int userCoins = 1000;
  int currentBet = 100;
  PlayingCardModel? playerCard;
  PlayingCardModel? dealerCard;
  String statusMessage = 'اختر قيمة الرهان وابدأ الجولة';
  bool isPlaying = false;

  final TextEditingController _chatController = TextEditingController();
  final List<String> chatMessages = [
    'أهلاً بكم في غرفة اللايف والورق 🔥',
    'من جاهز لتحدي الورقة الأعلى؟',
  ];

  @override
  void dispose() {
    _chatController.dispose();
    super.dispose();
  }

  void _sendChatMessage() {
    final text = _chatController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      chatMessages.insert(0, 'أنت: $text');
    });
    _chatController.clear();
  }

  Future<void> _playRound() async {
    if (isPlaying) return;
    if (userCoins < currentBet) {
      setState(() {
        statusMessage = 'رصيدك غير كافٍ، اختر قيمة أقل';
      });
      return;
    }

    setState(() {
      isPlaying = true;
      userCoins -= currentBet;
      playerCard = null;
      dealerCard = null;
      statusMessage = 'جاري سحب الأوراق...';
    });

    await Future.delayed(const Duration(milliseconds: 700));

    final deck = PlayingCardModel.buildShuffledDeck();
    final pCard = deck[0];
    final dCard = deck[1];

    setState(() {
      playerCard = pCard;
      dealerCard = dCard;
      isPlaying = false;

      if (pCard.value > dCard.value) {
        final win = currentBet * 2;
        userCoins += win;
        statusMessage = 'فوز! ربحت $win كوينز 🎉';
        chatMessages.insert(0, 'النظام: فوز بجولة الورق بقيمة $win كوينز!');
      } else if (pCard.value < dCard.value) {
        statusMessage = 'خسرت الجولة، جرّب مرة أخرى';
      } else {
        userCoins += currentBet;
        statusMessage = 'تعادل! تم إرجاع رهانك';
      }
    });
  }

  Widget _buildCardBox(String title, PlayingCardModel? card) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: const TextStyle(fontSize: 12, color: Colors.white70)),
        const SizedBox(height: 6),
        Container(
          width: 82,
          height: 116,
          decoration: BoxDecoration(
            color: card == null ? const Color(0xFF232635) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.amber.shade600, width: 1.5),
          ),
          child: card == null
              ? const Center(
                  child: Icon(Icons.style, color: Colors.amber, size: 32),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      card.label,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: card.isRed ? Colors.red.shade700 : Colors.black87,
                      ),
                    ),
                    Text(
                      card.suit,
                      style: TextStyle(
                        fontSize: 28,
                        color: card.isRed ? Colors.red.shade700 : Colors.black87,
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildVoiceSeatsBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1B1D28),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(4, (index) {
          final isHost = index == 0;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 19,
                backgroundColor:
                    isHost ? Colors.amber.shade700 : const Color(0xFF2B2F40),
                child: Icon(
                  isHost ? Icons.mic : Icons.headset_mic,
                  color: isHost ? Colors.black : Colors.amber.shade200,
                  size: 18,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isHost ? 'المضيف' : 'مايك ${index + 1}',
                style: const TextStyle(fontSize: 11, color: Colors.white70),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildQuickChatBar() {
    final recent = chatMessages.take(3).toList();
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF181A24),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...recent.map(
            (msg) => Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(
                msg,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _chatController,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _sendChatMessage(),
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: 'اكتب رسالة سريعة في الغرفة...',
                    hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
                    filled: true,
                    fillColor: const Color(0xFF232635),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                radius: 18,
                backgroundColor: Colors.amber,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.send, size: 16, color: Colors.black),
                  onPressed: _sendChatMessage,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF171923),
        title: const Text('غرفة لايف وورق', style: TextStyle(fontSize: 16)),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.amber),
            ),
            child: Row(
              children: [
                const Icon(Icons.monetization_on, color: Colors.amber, size: 16),
                const SizedBox(width: 4),
                Text(
                  '$userCoins',
                  style: const TextStyle(
                    color: Colors.amber,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              _buildVoiceSeatsBar(),
              const SizedBox(height: 10),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1B352B), Color(0xFF101F19)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.amber.shade700),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      const Text(
                        'لعبة الورق - الورقة الأعلى',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildCardBox('ورقتك', playerCard),
                          const Text(
                            'VS',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.amber,
                            ),
                          ),
                          _buildCardBox('الطاولة', dealerCard),
                        ],
                      ),
                      Text(
                        statusMessage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 13),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [50, 100, 250].map((amount) {
                          final selected = currentBet == amount;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ChoiceChip(
                              label: Text('$amount'),
                              selected: selected,
                              selectedColor: Colors.amber,
                              labelStyle: TextStyle(
                                color: selected ? Colors.black : Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                              onSelected: (_) {
                                setState(() => currentBet = amount);
                              },
                            ),
                          );
                        }).toList(),
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: isPlaying ? null : _playRound,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            isPlaying ? 'جاري اللعب...' : 'ابدأ الجولة ($currentBet)',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              _buildQuickChatBar(),
            ],
          ),
        ),
      ),
    );
  }
}
