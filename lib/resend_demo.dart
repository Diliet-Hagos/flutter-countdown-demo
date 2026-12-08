import 'package:flutter/material.dart';

import 'countdown_controller.dart';

/// A UI-only example: no OTP verification, SMS API, or credentials are involved.
class ResendDemo extends StatefulWidget {
  const ResendDemo({
    super.key,
    this.cooldown = const Duration(seconds: 30),
    this.now,
  });

  final Duration cooldown;
  final DateTime Function()? now;

  @override
  State<ResendDemo> createState() => _ResendDemoState();
}

class _ResendDemoState extends State<ResendDemo> with WidgetsBindingObserver {
  late CountdownController _controller;
  int _requests = 0;

  @override
  void initState() {
    super.initState();
    _controller =
        CountdownController(duration: widget.cooldown, now: widget.now);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _controller.refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  void _sendDemoRequest() {
    if (!_controller.canResend) return;
    setState(() => _requests++);
    _controller.start();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.mark_email_read_outlined,
                        size: 48, color: colors.primary),
                    const SizedBox(height: 20),
                    Text('One request. A little patience.',
                        style: Theme.of(context).textTheme.headlineSmall,
                        textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    const Text(
                      'A resend countdown that stays accurate when you leave '
                      'and return to the app.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      height: 100,
                      width: 100,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            strokeWidth: 5,
                            value: _controller.canResend
                                ? 0
                                : _controller.remainingSeconds /
                                    (widget.cooldown.inMilliseconds / 1000)
                                        .ceil(),
                          ),
                          Text(
                            _controller.canResend
                                ? 'Ready'
                                : '${_controller.remainingSeconds}s',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed:
                            _controller.canResend ? _sendDemoRequest : null,
                        icon: const Icon(Icons.send_outlined),
                        label: Text(_controller.canResend
                            ? 'Send demo code'
                            : 'Please wait'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _requests == 0
                          ? 'No requests yet. Try the button.'
                          : 'Demo requests: $_requests. No SMS is sent.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
