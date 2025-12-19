import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Native + Camera Demo',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: NativeCameraScreen(),
    );
  }
}

class NativeCameraScreen extends StatefulWidget {
  @override
  _NativeCameraScreenState createState() => _NativeCameraScreenState();
}

class _NativeCameraScreenState extends State<NativeCameraScreen> {
  static const platform = MethodChannel('com.example.native_camera_app/native');
  String _nativeMessage = '';
  File? _image;

  Future<void> _getNativeMessage() async {
    try {
      final String result = await platform.invokeMethod('getNativeString');
      setState(() {
        _nativeMessage = result;
      });
    } on PlatformException catch (e) {
      setState(() {
        _nativeMessage = "Failed to get native message: '${e.message}'.";
      });
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Native + Camera Demo')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: _getNativeMessage,
              child: Text('Get Native Message'),
            ),
            SizedBox(height: 10),
            Text(
              _nativeMessage,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Divider(height: 30),
            ElevatedButton(
              onPressed: _pickImage,
              child: Text('Take Photo'),
            ),
            SizedBox(height: 10),
            _image != null
                ? Image.file(_image!, height: 300)
                : Text('No image taken'),
          ],
        ),
      ),
    );
  }
}
