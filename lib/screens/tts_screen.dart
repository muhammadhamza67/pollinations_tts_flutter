import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';

class TtsScreen extends StatefulWidget {
  const TtsScreen({super.key});

  @override
  State<TtsScreen> createState() => _TtsScreenState();
}

class _TtsScreenState extends State<TtsScreen> {
  final TextEditingController _promptController =
      TextEditingController(text: 'Hello, this is Pollinations TTS on Flutter Web.');
  final AudioPlayer _player = AudioPlayer();
  bool _isLoading = false;
  bool _isPlaying = false;
  String _status = '';
  String _selectedVoice = 'alloy';

  final List<String> _voices = [
    'alloy',
    'echo',
    'fable',
    'onyx',
    'nova',
    'shimmer',
  ];

  String _buildUrl(String prompt, String voice) {
    final encoded = Uri.encodeComponent(prompt);
    return 'https://text.pollinations.ai/$encoded?model=openai-audio&voice=$voice';
  }

  Future<void> _playTts() async {
    final prompt = _promptController.text.trim();
    if (prompt.isEmpty) {
      setState(() => _status = 'Please enter a prompt.');
      return;
    }

    setState(() {
      _isLoading = true;
      _status = 'Loading audio...';
    });

    final url = _buildUrl(prompt, _selectedVoice);

    try {
      await _player.setUrl(url); // ✅ Stream directly on web
      await _player.play();
      setState(() {
        _isPlaying = true;
        _status = 'Playing...';
      });

      _player.playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed) {
          setState(() {
            _isPlaying = false;
            _status = 'Completed';
          });
        }
      });
    } catch (e) {
      setState(() => _status = 'Error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _stop() async {
    await _player.stop();
    setState(() {
      _isPlaying = false;
      _status = 'Stopped';
    });
  }

  @override
  void dispose() {
    _player.dispose();
    _promptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pollinations TTS (Web)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _promptController,
              minLines: 3,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Prompt',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('Voice:'),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: _selectedVoice,
                  items: _voices
                      .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                      .toList(),
                  onChanged: (val) => setState(() => _selectedVoice = val!),
                ),
                const Spacer(),
                if (_isLoading) const CircularProgressIndicator(),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _playTts,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Play'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isPlaying ? _stop : null,
                    icon: const Icon(Icons.stop),
                    label: const Text('Stop'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isPlaying ? Colors.red : Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(_status, style: const TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
