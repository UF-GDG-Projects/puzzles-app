import 'package:flutter/material.dart';

import '../widgets/blockly_editor.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  Future<String> Function()? _getWorkspaceJson;
  String _output = 'Drag some blocks and press Run!';

  Future<void> _onRunPressed() async {
    final getWorkspaceJson = _getWorkspaceJson;
    if (getWorkspaceJson == null) return;
    final result = await getWorkspaceJson();

    setState(() {
      _output = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CS Puzzles')),
      body: Column(
        children: [
          // Top area: the Blockly editor
          Expanded(
            flex: 3,
            child: BlocklyEditor(
              onReady: (getWorkspaceJson) =>
                  _getWorkspaceJson = getWorkspaceJson,
            ),
          ),
          // Middle: Run button
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              onPressed: _onRunPressed,
              child: const Text('Run'),
            ),
          ),
          // Bottom area: shows the JSON output for now
          Expanded(
            flex: 1,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(8.0),
              child: Text(_output),
            ),
          ),
        ],
      ),
    );
  }
}
