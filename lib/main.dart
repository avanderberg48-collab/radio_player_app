// main.dart
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

void main() {
  runApp(const RadioPlayerApp());
}

class RadioPlayerApp extends StatelessWidget {
  const RadioPlayerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Radio Player & Recorder',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        useMaterial3: true,
      ),
      home: const RadioHomePage(),
    );
  }
}

class RadioStation {
  final String name;
  final String url;

  RadioStation({required this.name, required this.url});

  Map<String, dynamic> toJson() => {'name': name, 'url': url};
  
  factory RadioStation.fromJson(Map<String, dynamic> json) {
    return RadioStation(name: json['name'], url: json['url']);
  }
}

class RadioHomePage extends StatefulWidget {
  const RadioHomePage({Key? key}) : super(key: key);

  @override
  State<RadioHomePage> createState() => _RadioHomePageState();
}

class _RadioHomePageState extends State<RadioHomePage> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final AudioRecorder _audioRecorder = AudioRecorder();
  
  List<RadioStation> _stations = [];
  RadioStation? _currentStation;
  bool _isPlaying = false;
  bool _isRecording = false;
  bool _isLoading = false;
  String? _recordingPath;
  
  @override
  void initState() {
    super.initState();
    _loadStations();
    _requestPermissions();
    _setupAudioPlayer();
  }

  Future<void> _requestPermissions() async {
    await Permission.audio.request();
    await Permission.storage.request();
    await Permission.microphone.request();
    
    // For Android 13+ (API 33+)
    if (Platform.isAndroid) {
      await Permission.notification.request();
      await Permission.audio.request();
    }
  }

  void _setupAudioPlayer() {
    _audioPlayer.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state.playing;
          _isLoading = state.processingState == ProcessingState.loading ||
                       state.processingState == ProcessingState.buffering;
        });
      }
    });
  }

  Future<void> _loadStations() async {
    final prefs = await SharedPreferences.getInstance();
    final stationsJson = prefs.getString('stations');
    
    if (stationsJson != null) {
      final List<dynamic> decoded = json.decode(stationsJson);
      setState(() {
        _stations = decoded.map((e) => RadioStation.fromJson(e)).toList();
      });
    } else {
      // Default stations
      _stations = [
        RadioStation(name: 'BBC Radio 1', url: 'http://stream.live.vc.bbcmedia.co.uk/bbc_radio_one'),
        RadioStation(name: 'NPR', url: 'https://npr-ice.streamguys1.com/live.mp3'),
      ];
      await _saveStations();
    }
  }

  Future<void> _saveStations() async {
    final prefs = await SharedPreferences.getInstance();
    final stationsJson = json.encode(_stations.map((e) => e.toJson()).toList());
    await prefs.setString('stations', stationsJson);
  }

  Future<void> _playStation(RadioStation station) async {
    try {
      setState(() {
        _isLoading = true;
        _currentStation = station;
      });
      
      await _audioPlayer.setUrl(station.url);
      await _audioPlayer.play();
    } catch (e) {
      _showError('Failed to play station: $e');
    }
  }

  Future<void> _stopPlayback() async {
    await _audioPlayer.stop();
    setState(() {
      _isPlaying = false;
      _isLoading = false;
    });
  }

  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final directory = await getApplicationDocumentsDirectory();
        final fileName = 'recording_${DateTime.now().millisecondsSinceEpoch}.m4a';
        _recordingPath = '${directory.path}/$fileName';
        
        await _audioRecorder.start(
          const RecordConfig(
            encoder: AudioEncoder.aacLc,
            bitRate: 128000,
            sampleRate: 44100,
          ),
          path: _recordingPath!,
        );
        
        setState(() {
          _isRecording = true;
        });
      } else {
        _showError('Recording permission not granted');
      }
    } catch (e) {
      _showError('Failed to start recording: $e');
    }
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
      });
      
      if (path != null) {
        _showSuccess('Recording saved to: $path');
      }
    } catch (e) {
      _showError('Failed to stop recording: $e');
    }
  }

  void _showAddStationDialog() {
    final nameController = TextEditingController();
    final urlController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Radio Station'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Station Name',
                hintText: 'e.g., My Favorite Radio',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: urlController,
              decoration: const InputDecoration(
                labelText: 'Stream URL',
                hintText: 'http://example.com/stream',
              ),
              keyboardType: TextInputType.url,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (nameController.text.isNotEmpty && urlController.text.isNotEmpty) {
                setState(() {
                  _stations.add(RadioStation(
                    name: nameController.text,
                    url: urlController.text,
                  ));
                });
                _saveStations();
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Radio Player & Recorder'),
        elevation: 2,
      ),
      body: Column(
        children: [
          // Now Playing Section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.deepPurple.shade400, Colors.deepPurple.shade700],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  _isPlaying ? Icons.radio : Icons.radio_button_unchecked,
                  size: 80,
                  color: Colors.white,
                ),
                const SizedBox(height: 16),
                Text(
                  _currentStation?.name ?? 'No station selected',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  _isPlaying ? 'Now Playing' : _isLoading ? 'Loading...' : 'Stopped',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Play/Stop Button
                    ElevatedButton.icon(
                      onPressed: _currentStation == null
                          ? null
                          : _isPlaying
                              ? _stopPlayback
                              : () => _playStation(_currentStation!),
                      icon: Icon(_isPlaying ? Icons.stop : Icons.play_arrow),
                      label: Text(_isPlaying ? 'Stop' : 'Play'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Record Button
                    ElevatedButton.icon(
                      onPressed: _isRecording ? _stopRecording : _startRecording,
                      icon: Icon(_isRecording ? Icons.stop_circle : Icons.fiber_manual_record),
                      label: Text(_isRecording ? 'Stop Rec' : 'Record'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isRecording ? Colors.red : null,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Stations List
          Expanded(
            child: _stations.isEmpty
                ? const Center(
                    child: Text('No stations added. Tap + to add one.'),
                  )
                : ListView.builder(
                    itemCount: _stations.length,
                    itemBuilder: (context, index) {
                      final station = _stations[index];
                      final isCurrentStation = _currentStation == station;
                      
                      return ListTile(
                        leading: Icon(
                          Icons.radio,
                          color: isCurrentStation ? Colors.deepPurple : Colors.grey,
                        ),
                        title: Text(
                          station.name,
                          style: TextStyle(
                            fontWeight: isCurrentStation ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        subtitle: Text(
                          station.url,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            setState(() {
                              if (_currentStation == station) {
                                _stopPlayback();
                                _currentStation = null;
                              }
                              _stations.removeAt(index);
                            });
                            _saveStations();
                          },
                        ),
                        onTap: () => _playStation(station),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddStationDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }
}

