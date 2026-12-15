import 'package:flutter/material.dart';

class Ux020160T3Screen extends StatelessWidget {
  const Ux020160T3Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Prática em andamento'), leading: const Icon(Icons.arrow_back)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Row(children: [Text('3/6')]),
            const LinearProgressIndicator(value: 0.5),
            const SizedBox(height: 24),
            const Align(alignment: Alignment.centerLeft, child: Text('Situação: Check-in no hotel', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
            const SizedBox(height: 16),
            ListTile(leading: const Icon(Icons.smart_toy), title: const Text('Hello! Welcome to our hotel. Do you have a reservation?'), tileColor: Colors.grey[100]),
            const SizedBox(height: 16),
            ListTile(title: const Text('Yes, I have a reservation under Ana Silva.'), tileColor: Colors.green[100]),
            const Spacer(),
            Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(12)), child: const Column(children: [Text('Gravando...'), SizedBox(height: 8), Icon(Icons.graphic_eq, size: 50), Text('00:12')])),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                IconButton(onPressed: () {}, icon: const Icon(Icons.refresh)),
                const CircleAvatar(radius: 30, backgroundColor: Colors.red, child: Icon(Icons.mic, color: Colors.white)),
                IconButton(onPressed: () {}, icon: const Icon(Icons.help_outline)),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Learning'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Progress'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
        currentIndex: 1,
        selectedItemColor: Colors.purple,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
