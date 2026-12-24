import 'dart:convert';

import 'package:flutter/material.dart';

import '../widgets/blockly_editor.dart';

enum _MascotMove { up, down, left, right }

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  static const _boardSize = 8;

  Future<String> Function()? _getWorkspaceJson;
  int _mascotRow = 0;
  int _mascotColumn = 0;
  bool _isRunning = false;

  Future<void> _runProgram() async {
    if (_isRunning) return;

    final getWorkspaceJson = _getWorkspaceJson;
    if (getWorkspaceJson == null) return;

    final moves = _readMoves(await getWorkspaceJson());
    if (!mounted || moves.isEmpty) return;

    setState(() => _isRunning = true);

    for (final move in moves) {
      if (!mounted) return;

      var nextRow = _mascotRow;
      var nextColumn = _mascotColumn;
      switch (move) {
        case _MascotMove.up:
          nextRow--;
          break;
        case _MascotMove.down:
          nextRow++;
          break;
        case _MascotMove.left:
          nextColumn--;
          break;
        case _MascotMove.right:
          nextColumn++;
          break;
      }

      if (nextRow >= 0 &&
          nextRow < _boardSize &&
          nextColumn >= 0 &&
          nextColumn < _boardSize) {
        setState(() {
          _mascotRow = nextRow;
          _mascotColumn = nextColumn;
        });
      }

      await Future<void>.delayed(const Duration(milliseconds: 180));
    }

    if (!mounted) return;
    setState(() {
      _isRunning = false;
    });
  }

  void _resetMascot() {
    if (_isRunning) return;
    setState(() {
      _mascotRow = 0;
      _mascotColumn = 0;
    });
  }

  static List<_MascotMove> _readMoves(String workspaceJson) {
    dynamic workspace = jsonDecode(workspaceJson);
    if (workspace is String) {
      workspace = jsonDecode(workspace);
    }
    if (workspace is! Map<String, dynamic>) {
      throw const FormatException('Unexpected workspace format.');
    }

    final blockState = workspace['blocks'];
    if (blockState is! Map<String, dynamic>) {
      throw const FormatException('Workspace has no block data.');
    }
    final rawTopBlocks = blockState['blocks'];
    if (rawTopBlocks is! List) {
      throw const FormatException('Workspace block list is invalid.');
    }

    final topBlocks = rawTopBlocks.whereType<Map<String, dynamic>>().toList()
      ..sort((first, second) {
        final verticalOrder = ((first['y'] as num?) ?? 0).compareTo(
          (second['y'] as num?) ?? 0,
        );
        if (verticalOrder != 0) return verticalOrder;
        return ((first['x'] as num?) ?? 0).compareTo(
          (second['x'] as num?) ?? 0,
        );
      });

    final moves = <_MascotMove>[];
    for (final topBlock in topBlocks) {
      Map<String, dynamic>? block = topBlock;
      while (block != null) {
        switch (block['type']) {
          case 'mascot_move_up':
            moves.add(_MascotMove.up);
            break;
          case 'mascot_move_down':
            moves.add(_MascotMove.down);
            break;
          case 'mascot_move_left':
            moves.add(_MascotMove.left);
            break;
          case 'mascot_move_right':
            moves.add(_MascotMove.right);
            break;
        }

        final nextState = block['next'];
        final nextBlock = nextState is Map ? nextState['block'] : null;
        block = nextBlock is Map ? Map<String, dynamic>.from(nextBlock) : null;
      }
    }
    return moves;
  }

  Widget _buildBoard() {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFCBD5E1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF94A3B8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: GridView.builder(
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _boardSize * _boardSize,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: _boardSize,
          ),
          itemBuilder: (context, index) {
            final row = index ~/ _boardSize;
            final column = index % _boardSize;
            final hasMascot = row == _mascotRow && column == _mascotColumn;
            final isLightCell = (row + column).isEven;

            return Container(
              decoration: BoxDecoration(
                color: isLightCell
                    ? const Color(0xFFF8FAFC)
                    : const Color(0xFFE0F2FE),
                border: Border.all(color: const Color(0xFFCBD5E1), width: 0.5),
                borderRadius: BorderRadius.circular(3),
              ),
              child: hasMascot
                  ? const Center(
                      child: Icon(
                        Icons.accessibility_new,
                        color: Color(0xFFEA580C),
                        size: 24,
                      ),
                    )
                  : null,
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CS Puzzles')),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: AspectRatio(aspectRatio: 1, child: _buildBoard()),
                    ),
                  ),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: _isRunning ? null : _runProgram,
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Run'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: _isRunning ? null : _resetMascot,
                        icon: const Icon(Icons.restart_alt),
                        label: const Text('Reset'),
                      ),
                      const Spacer(),
                      Text(
                        '(${_mascotColumn + 1}, ${_mascotRow + 1})',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: BlocklyEditor(
              onReady: (getWorkspaceJson) {
                _getWorkspaceJson = getWorkspaceJson;
              },
            ),
          ),
        ],
      ),
    );
  }
}
