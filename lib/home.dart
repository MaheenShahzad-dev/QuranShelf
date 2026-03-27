import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:quran_app/Audio/global_audio_controller.dart';
import 'package:quran_app/asma_ul_husna.dart';
import 'package:quran_app/asma_un_nabi.dart';
import 'package:quran_app/Bookmark.dart';
import 'package:quran_app/juzz_list.dart';
import 'package:quran_app/surah_list.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late TabController _tabController;
  int _selectedIndex = 0;

  Widget _buildMiniPlayerWidget() {
    return ValueListenableBuilder<bool>(
      valueListenable: GlobalAudioController.isPlayingNotifier,
      builder: (context, isVisible, _) {
        final player = GlobalAudioController.activePlayer;

        if (!isVisible || player == null) {
          return const SizedBox.shrink();
        }

        return StreamBuilder<PlayerState>(
          stream: player.playerStateStream,
          builder: (context, snapshot) {
            final playerState = snapshot.data;
            final isPlaying = playerState?.playing ?? false;
            final processingState = playerState?.processingState;

            return Container(
              height: 76,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFB374F2), Color(0xFF672CBC)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x40672CBC),
                    blurRadius: 20,
                    offset: Offset(0, -6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  StreamBuilder<Duration>(
                    stream: player.positionStream,
                    builder: (context, snapshot) {
                      final position = snapshot.data ?? Duration.zero;
                      final total = player.duration ?? Duration.zero;
                      double progress = total.inMilliseconds > 0
                          ? position.inMilliseconds / total.inMilliseconds
                          : 0.0;

                      return LinearProgressIndicator(
                        value: progress.clamp(0.0, 1.0),
                        backgroundColor: Colors.white24,
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(Colors.white),
                        minHeight: 2,
                      );
                    },
                  ),

                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.close,
                                color: Colors.white54, size: 18),
                            onPressed: () async {
                              GlobalAudioController.isPlayingNotifier.value =
                                  false;
                              await player.stop();
                            },
                          ),

                          Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              child: StreamBuilder<SequenceState?>(
                                stream: player.sequenceStateStream,
                                builder: (context, snapshot) {
                                  final state = snapshot.data;
                                  if (state == null)
                                   { return const SizedBox.shrink();}

                                  final String currentName =
                                      state.currentSource?.tag as String? ?? "";

                                  return Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        currentName,
                                        textAlign: TextAlign.right,
                                        textDirection: TextDirection.rtl,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.amiriQuran(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 17,
                                          height: 1.2,
                                        ),
                                      ),
                                      Text(
                                        'Now Playing',
                                        style: GoogleFonts.figtree(
                                          color: Colors.white54,
                                          fontSize: 10,
                                          letterSpacing: 0.8,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ),

                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              iconSize: 26,
                              icon: Icon(
                                (isPlaying &&
                                        processingState !=
                                            ProcessingState.completed)
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: Colors.white,
                              ),
                              onPressed: () async {
                                if (processingState ==
                                    ProcessingState.completed) {
                                  await player.seek(Duration.zero);
                                  await player.play();
                                } else if (isPlaying) {
                                  await player.pause();
                                } else {
                                  await player.play();
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  final List<String> _tabLabels = ["SURAH", "JUZ", "ALLAH", "NABI", "SAVED"];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tabController = TabController(length: 5, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() => _selectedIndex = _tabController.index);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.hidden) {
      GlobalAudioController.activePlayer?.stop();
      GlobalAudioController.isPlayingNotifier.value = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    bool isSmallScreen = screenWidth < 330;

    const Color gradStart = Color(0xFFB374F2);
    const Color gradEnd = Color(0xFF672CBC);

    return Scaffold(
      backgroundColor: Colors.white,

      bottomNavigationBar: _buildMiniPlayerWidget(),

      body: Column(
        children: [
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [gradStart, gradEnd],
              ),
            ),
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 20,
              left: 20,
              right: 20,
              bottom: 24,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'القرآن',
                        style: GoogleFonts.amiriQuran(
                          fontSize: isSmallScreen ? 24 : 28,
                          color: Colors.white70,
                          height: 1.2,
                        ),
                      ),
                      Text(
                        'QURAN SHELF',
                        style: GoogleFonts.figtree(
                          fontSize: isSmallScreen ? 18 : 22,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: isSmallScreen ? 2 : 4,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        'The Holy Quran',
                        style: GoogleFonts.figtree(
                          fontSize: isSmallScreen ? 10 : 11,
                          color: Colors.white38,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/home.png',
                    width: isSmallScreen ? 80 : 100,
                    height: isSmallScreen ? 80 : 100,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(_tabLabels.length, (i) {
                final bool isSelected = _selectedIndex == i;
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _selectedIndex = i);
                      _tabController.animateTo(i);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 100),
                      curve: Curves.easeInOut,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      decoration: BoxDecoration(
                        color:
                            isSelected ? gradEnd : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? gradEnd
                              : gradEnd.withValues(alpha: 0.25),
                          width: 1,
                        ),
                      ),
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 100),
                        textAlign: TextAlign.center,
                        style: GoogleFonts.figtree(
                          fontSize: isSmallScreen ? 8 : 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: isSelected
                              ? Colors.white
                              : gradEnd.withValues(alpha: 0.6),
                        ),
                        child: Text(_tabLabels[i]),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [
                SurahListScreen(),
                JuzzListScreen(),
                Asmaulhusna(),
                AsmaunNabi(),
                BookmarkScreen(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}