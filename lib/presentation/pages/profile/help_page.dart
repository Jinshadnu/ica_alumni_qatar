import 'package:flutter/material.dart';

class HelpPage extends StatefulWidget {
  const HelpPage({super.key});

  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> {
  bool _isFaqSelected = true;

  final List<String> _faqs = [
    'How to activate privilege card',
    'How to add dependent to privilege card',
    'How to contact support?',
    'How can I reset my password if I forget it?',
    'How can add services and souq',
    'How can enter in career',
    'How can I delete my account?',
    'How do I access and edit my batch?',
    'Can I use the app offline?',
  ];

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF0D3B36);

    return Scaffold(
      backgroundColor: darkGreen,
      appBar: AppBar(
        backgroundColor: darkGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Help & FAQS',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Stack(
        children: [
          // White Container
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 60),
            padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            child: Column(
              children: [
                const Text(
                  'How Can We Help You?',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: ListView.builder(
                    itemCount: _faqs.length,
                    itemBuilder: (context, index) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          dividerColor: Colors.transparent, // Remove default dividers
                        ),
                        child: ExpansionTile(
                          tilePadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                          title: Text(
                            _faqs[index],
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          trailing: Icon(Icons.keyboard_arrow_down, color: Colors.black54),
                          children: const [
                             Padding(
                               padding: EdgeInsets.only(left: 0, bottom: 16),
                               child: Text(
                                 'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.',
                                 style: TextStyle(color: Colors.grey, fontSize: 13),
                               ),
                             ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          
          // Tab Toggle overlapping
          Positioned(
            top: 15,
            left: 50,
            right: 50,
            child: Container(
              height: 45,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFF072A25), // Slightly darker green background for tab track
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                children: [
                  // FAQ Tab
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isFaqSelected = true),
                      child: Container(
                        decoration: BoxDecoration(
                          color: _isFaqSelected ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'FAQ',
                          style: TextStyle(
                            color: _isFaqSelected ? Colors.black : Colors.white60,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Contacts Tab
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isFaqSelected = false),
                      child: Container(
                        decoration: BoxDecoration(
                          color: !_isFaqSelected ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Contacts',
                          style: TextStyle(
                            color: !_isFaqSelected ? Colors.black : Colors.white60,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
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
