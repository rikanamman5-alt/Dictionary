import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: DictionaryHome(),
    );
  }
}

class DictionaryHome extends StatefulWidget {
  const DictionaryHome({super.key});

  @override
  State<DictionaryHome> createState() => _DictionaryHomeState();
}

class _DictionaryHomeState extends State<DictionaryHome> {
  final TextEditingController controller = TextEditingController();
  final AudioPlayer player = AudioPlayer();

  String meaning = "";
  String searchedWord = "";
  String audioUrl = "";
  List<String> relatedWords = [];

  List<Map<String, String>> wordList = [
    {"word": "Apple", "meaning": "A fruit"},
    {"word": "Book", "meaning": "A set of pages"},
    {"word": "Computer", "meaning": "Electronic device"},
    {"word": "Dream", "meaning": "Thought during sleep"},
  ];

  // 📖 GET MEANING
  Future<void> getMeaning(String inputWord) async {
    setState(() {
      meaning = "Searching...";
      searchedWord = inputWord;
      audioUrl = "";
      relatedWords = [];
    });

    try {
      final url = "https://api.dictionaryapi.dev/api/v2/entries/en/$inputWord";

      final res = await http.get(Uri.parse(url));
      final data = jsonDecode(res.body);

      if (data is List && data.isNotEmpty) {
        final first = data[0];

        final definition = first["meanings"][0]["definitions"][0]["definition"];

        // 🎧 AUDIO
        String tempAudio = "";
        final phonetics = first["phonetics"];

        for (var p in phonetics) {
          if (p["audio"] != null && p["audio"] != "") {
            tempAudio = p["audio"];
            break;
          }
        }

        setState(() {
          meaning = definition;
          audioUrl = tempAudio;
        });

        await getRelatedWords(inputWord);
      } else {
        setState(() {
          meaning = "No meaning found";
        });
      }
    } catch (e) {
      setState(() {
        meaning = "Error fetching meaning";
      });
    }
  }

  // 🔗 RELATED WORDS
  Future<void> getRelatedWords(String inputWord) async {
    try {
      final url = "https://api.datamuse.com/words?ml=$inputWord&max=5";

      final res = await http.get(Uri.parse(url));
      final data = jsonDecode(res.body);

      List<String> temp = [];

      for (var item in data) {
        temp.add(item["word"]);
      }

      setState(() {
        relatedWords = temp;
      });
    } catch (e) {
      setState(() {
        relatedWords = ["Error"];
      });
    }
  }

  // 🔊 PLAY AUDIO
  Future<void> playAudio() async {
    try {
      if (audioUrl.isNotEmpty) {
        await player.play(UrlSource(audioUrl));
      }
    } catch (e) {
      debugPrint("Audio error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dictionary"),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
      ),
      body: Column(
        children: [
          // 🔍 SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: controller,
              onSubmitted: (value) {
                if (value.isNotEmpty) getMeaning(value);
              },
              decoration: InputDecoration(
                hintText: "Search word...",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.volume_up),
                  onPressed: playAudio,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),

          // 🔘 SEARCH BUTTON
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                getMeaning(controller.text);
              }
            },
            child: const Text("Search"),
          ),

          const SizedBox(height: 10),

          // 📖 RESULT
          if (searchedWord.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        searchedWord,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(meaning),
                    ],
                  ),
                ),
              ),
            ),

          // 🔗 RELATED WORDS
          if (relatedWords.isNotEmpty)
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: relatedWords.length,
                itemBuilder: (context, index) {
                  final w = relatedWords[index];
                  return GestureDetector(
                    onTap: () {
                      controller.text = w;
                      getMeaning(w);
                    },
                    child: Container(
                      margin: const EdgeInsets.all(8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.deepPurple.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(child: Text(w)),
                    ),
                  );
                },
              ),
            ),

          const Divider(),

          // 📋 WORD LIST
          Expanded(
            child: ListView.builder(
              itemCount: wordList.length,
              itemBuilder: (context, index) {
                final item = wordList[index];

                return ListTile(
                  title: Text(item["word"]!),
                  subtitle: Text(item["meaning"]!),
                  trailing: const Icon(Icons.favorite_border),
                  onTap: () {
                    controller.text = item["word"]!;
                    getMeaning(item["word"]!);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
