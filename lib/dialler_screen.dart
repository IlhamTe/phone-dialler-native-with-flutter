import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:simple_phone_dialler/dialler_service.dart';

class DiallerScreen extends StatefulWidget {
  const DiallerScreen({super.key, required this.number});

  final String number;

  @override
  State<DiallerScreen> createState() => _DiallerScreenState();
}

class _DiallerScreenState extends State<DiallerScreen> {
  String _number = '';

  @override
  void initState() {
    _number = widget.number;

    super.initState();
  }

  void _onKeyTap(String value) {
    HapticFeedback.lightImpact();
    if (_number.length >= 15) return;
    setState(() => _number += value);
  }

  void _onBackspace() {
    HapticFeedback.lightImpact();
    if (_number.isEmpty) return;
    setState(() => _number = _number.substring(0, _number.length - 1));
  }

  void _onCall() async {
    if (_number.isEmpty) return;
    HapticFeedback.mediumImpact();
    try {
      await DiallerService.makeCall(_number);
    } on PlatformException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message ?? 'Call failed')));
    }
  }

  String get _formattedNumber {
    final d = _number.replaceAll(RegExp(r'\D'), '');
    if (d.length <= 4) return _number;
    if (d.length <= 7) return '${d.substring(0, 4)}-${d.substring(4)}';
    if (d.length <= 10) {
      return '${d.substring(0, 4)}-${d.substring(4, 7)}-${d.substring(7)}';
    }
    return _number;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 48),
            _buildDisplay(),
            const SizedBox(height: 32),
            _buildKeypad(),
            const SizedBox(height: 28),
            _buildBottomRow(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildDisplay() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              _number.isEmpty ? 'Enter number' : _formattedNumber,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: _number.isEmpty ? 20 : 36,
                fontWeight: FontWeight.w300,
                color: _number.isEmpty ? Colors.grey.shade400 : Colors.black87,
                letterSpacing: 2,
              ),
            ),
          ),
          if (_number.isNotEmpty)
            GestureDetector(
              onTap: _onBackspace,
              onLongPress: () => setState(() => _number = ''),
              child: Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Icon(
                  Icons.backspace_outlined,
                  color: Colors.grey.shade500,
                  size: 22,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildKeypad() {
    const keys = [
      ['1', ''],
      ['2', 'ABC'],
      ['3', 'DEF'],
      ['4', 'GHI'],
      ['5', 'JKL'],
      ['6', 'MNO'],
      ['7', 'PQRS'],
      ['8', 'TUV'],
      ['9', 'WXYZ'],
      ['*', ''],
      ['0', '+'],
      ['#', ''],
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        children: keys.map((k) => _buildKey(k[0], k[1])).toList(),
      ),
    );
  }

  Widget _buildKey(String digit, String alpha) {
    return GestureDetector(
      onTap: () => _onKeyTap(digit),
      onLongPress: digit == '0' ? () => _onKeyTap('+') : null,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          shape: BoxShape.circle,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              digit,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w400,
                color: Colors.black87,
              ),
            ),
            if (alpha.isNotEmpty)
              Text(
                alpha,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade500,
                  letterSpacing: 1.5,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(width: 72),
          const Spacer(),
          _buildCallButton(),
          const Spacer(),
          SizedBox(
            width: 72,
            child: _number.isNotEmpty
                ? GestureDetector(
                    onTap: _onBackspace,
                    onLongPress: () => setState(() => _number = ''),
                    child: Icon(
                      Icons.backspace_outlined,
                      color: Colors.grey.shade500,
                      size: 26,
                    ),
                  )
                : const SizedBox(),
          ),
        ],
      ),
    );
  }

  Widget _buildCallButton() {
    return GestureDetector(
      onTap: _onCall,
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: _number.isEmpty ? Colors.green.shade200 : Colors.green,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.call, color: Colors.white, size: 30),
      ),
    );
  }
}
