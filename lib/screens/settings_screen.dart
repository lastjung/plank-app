import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  final int initialThreshold;
  final double initialSensitivity;
  final String initialLanguage;

  SettingsScreen({
    required this.initialThreshold, 
    required this.initialSensitivity,
    required this.initialLanguage,
  });

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late int _threshold;
  late double _sensitivity;
  late String _languageCode;

  @override
  void initState() {
    super.initState();
    _threshold = widget.initialThreshold;
    _sensitivity = widget.initialSensitivity;
    _languageCode = widget.initialLanguage;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('설정', style: TextStyle(color: Colors.amber)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.amber),
          onPressed: () => Navigator.pop(context, {
            'threshold': _threshold,
            'sensitivity': _sensitivity,
            'languageCode': _languageCode,
          }),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('보이스 언어', style: TextStyle(color: Colors.amber, fontSize: 18)),
            DropdownButton<String>(
              value: _languageCode,
              dropdownColor: Colors.grey[900],
              style: TextStyle(color: Colors.white),
              isExpanded: true,
              items: [
                DropdownMenuItem(value: 'ko-KR', child: Text('한국어 (Korean)')),
                DropdownMenuItem(value: 'en-US', child: Text('English (US)')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _languageCode = value;
                  });
                }
              },
            ),
            SizedBox(height: 30),
            Text('타이머 임계치 (초)', style: TextStyle(color: Colors.amber, fontSize: 18)),
            SizedBox(height: 10),
            TextField(
              style: TextStyle(color: Colors.white),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: '0 (제한 없음)',
                hintStyle: TextStyle(color: Colors.grey),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.amber)),
              ),
              onChanged: (value) {
                setState(() {
                  _threshold = int.tryParse(value) ?? 0;
                });
              },
              controller: TextEditingController(text: _threshold == 0 ? '' : _threshold.toString()),
            ),
            SizedBox(height: 30),
            Text('음성 민감도', style: TextStyle(color: Colors.amber, fontSize: 18)),
            Slider(
              value: _sensitivity,
              min: 0.1,
              max: 2.0,
              divisions: 10,
              activeColor: Colors.amber,
              inactiveColor: Colors.grey,
              label: _sensitivity.toStringAsFixed(1),
              onChanged: (value) {
                setState(() {
                  _sensitivity = value;
                });
              },
            ),
            Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
                onPressed: () => Navigator.pop(context, {
                  'threshold': _threshold,
                  'sensitivity': _sensitivity,
                  'languageCode': _languageCode,
                }),
                child: Text('저장', style: TextStyle(color: Colors.black, fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
