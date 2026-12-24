import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_windows/webview_windows.dart';

class BlocklyEditor extends StatefulWidget {
  final void Function(Future<String> Function() getWorkspaceJson) onReady;

  const BlocklyEditor({super.key, required this.onReady});

  @override
  State<BlocklyEditor> createState() => _BlocklyEditorState();
}

class _BlocklyEditorState extends State<BlocklyEditor> {
  WebViewController? _mobileController;
  WebviewController? _windowsController;
  String? _initializationError;

  @override
  void initState() {
    super.initState();

    if (defaultTargetPlatform == TargetPlatform.windows) {
      unawaited(_initializeWindowsWebView());
    } else {
      final controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..loadFlutterAsset('assets/blockly/index.html');
      _mobileController = controller;
      widget.onReady(() async {
        final result = await controller.runJavaScriptReturningResult(
          'getWorkspaceJson()',
        );
        return result.toString();
      });
    }
  }

  Future<void> _initializeWindowsWebView() async {
    final controller = WebviewController();
    _windowsController = controller;

    try {
      await controller.initialize();
      await controller.loadStringContent(
        await rootBundle.loadString('assets/blockly/index.html'),
      );
      if (!mounted) return;

      widget.onReady(() async {
        final result = await controller.executeScript('getWorkspaceJson()');
        return result.toString();
      });
      setState(() {});
    } catch (error) {
      if (!mounted) rethrow;
      setState(() {
        _initializationError = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_initializationError != null) {
      return Center(
        child: Text('Could not initialize Blockly: $_initializationError'),
      );
    }

    if (defaultTargetPlatform == TargetPlatform.windows) {
      final controller = _windowsController;
      if (controller == null || !controller.value.isInitialized) {
        return const Center(child: CircularProgressIndicator());
      }
      return Webview(controller);
    }

    final controller = _mobileController;
    if (controller == null) {
      return const SizedBox.shrink();
    }
    return WebViewWidget(controller: controller);
  }

  @override
  void dispose() {
    final controller = _windowsController;
    if (controller != null) {
      unawaited(controller.dispose());
    }
    super.dispose();
  }
}
