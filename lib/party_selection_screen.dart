import 'package:flutter/material.dart';
import 'package:svenska_maktspelet/map_screen.dart';
import 'package:svenska_maktspelet/audio_manager.dart';
import 'package:flutter_svg/flutter_svg.dart';

class PartyLeader {
  final String name;
  final String party;
  final String imagePath;
  final String? symbolPath;

  PartyLeader({
    required this.name,
    required this.party,
    required this.imagePath,
    this.symbolPath,
  });
}

class PartySelectionScreen extends StatefulWidget {
  const PartySelectionScreen({super.key});

  @override
  _PartySelectionScreenState createState() => _PartySelectionScreenState();
}

class _PartySelectionScreenState extends State<PartySelectionScreen> {
  final AudioManager _audioManager = AudioManager();
  int? _selectedIndex;

  // TODO: Add more party leaders
  final List<PartyLeader> _partyLeaders = [
    PartyLeader(
      name: 'Maggan',
      party: 'Socialdemokraterna',
      imagePath: 'images/MagdalenaAndersson.png',
      symbolPath: 'assets/symbols/s.svg',
    ),
    PartyLeader(
      name: 'Uffe',
      party: 'Moderaterna',
      imagePath: 'images/UlfKristersson.png',
      symbolPath: 'assets/symbols/m.svg',
    ),
    PartyLeader(
      name: 'Jimmie',
      party: 'Sverigedemokraterna',
      imagePath: 'images/JimmieAkesson.png',
      symbolPath: 'assets/symbols/sd.svg',
    ),
    PartyLeader(
      name: 'Anna-Karin',
      party: 'Centerpartiet',
      imagePath: 'images/AnnaKarinHatt.png',
      symbolPath: 'assets/symbols/c.svg',
    ),
    PartyLeader(
      name: 'Ebba',
      party: 'Kristdemokraterna',
      imagePath: 'images/EbbaBusch.png',
      symbolPath: 'assets/symbols/kd.svg',
    ),
    PartyLeader(
      name: 'Amanada/Daniel ',
      party: 'Miljöpartiet',
      imagePath: 'images/MP_duo.png',
      symbolPath: 'assets/symbols/mp.svg',
    ),
    PartyLeader(
      name: 'Simona',
      party: 'Liberalerna',
      imagePath: 'images/SimonaMohamsson.png',
      symbolPath: 'assets/symbols/l.svg',
    ),
    PartyLeader(
      name: 'Nooshi',
      party: 'Vänsterpartiet',
      imagePath: 'images/NooshiDadgostar.png',
      symbolPath: 'assets/symbols/v.svg',
    ),
    PartyLeader(
      name: 'Zlatan',
      party: 'Zlatanpartiet',
      imagePath: 'images/ZlatanIbrahimovic.png',
      symbolPath: 'assets/symbols/z.svg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Välj ditt parti'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(
              _audioManager.isMuted ? Icons.volume_off : Icons.volume_up,
            ),
            onPressed: () {
              setState(() {
                _audioManager.toggleMute();
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16.0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16.0,
                mainAxisSpacing: 16.0,
                childAspectRatio: 0.75,
              ),
              itemCount: _partyLeaders.length,
              itemBuilder: (context, index) {
                final leader = _partyLeaders[index];
                final isSelected = _selectedIndex == index;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedIndex = index;
                    });
                  },
                  child: Card(
                    elevation: isSelected ? 8.0 : 2.0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      side: BorderSide(
                        color:
                            isSelected
                                ? Theme.of(context).colorScheme.secondary
                                : Colors.transparent,
                        width: 4.0,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(12.0),
                                ),
                                child: Image.asset(
                                  leader.imagePath,
                                  fit: BoxFit.cover,
                                  alignment: Alignment.topCenter,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                children: [
                                  Text(
                                    leader.name,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16.0,
                                    ),
                                  ),
                                  const SizedBox(height: 4.0),
                                  Text(
                                    leader.party,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 14.0,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (leader.symbolPath != null)
                          Positioned(
                            top: 8,
                            left: 8,
                            child: SvgPicture.asset(
                              leader.symbolPath!,
                              height: 40,
                              width: 40,
                              color:
                                  leader.party == 'Zlatanpartiet'
                                      ? Colors.black
                                      : null,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed:
                  _selectedIndex == null
                      ? null
                      : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => MapScreen(
                                  playerLeader: _partyLeaders[_selectedIndex!],
                                ),
                          ),
                        );
                      },
              child: const Text('Fortsätt'),
            ),
          ),
        ],
      ),
    );
  }
}
