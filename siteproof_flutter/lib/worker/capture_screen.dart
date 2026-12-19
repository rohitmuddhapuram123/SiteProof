import 'dart:async';

import 'package:camera/camera.dart';
// Match the Material widgets in the Serverpod authentication UI.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'worker_models.dart';
import 'worker_services.dart';

class CaptureScreen extends StatefulWidget {
  const CaptureScreen({super.key});

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  CameraController? _camera;
  AppLifecycleListener? _lifecycle;
  Future<void> _cameraWork = Future<void>.value();
  bool _active = true;
  bool _opening = true;
  bool _capturing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => _setActive(true),
      onPause: () => _setActive(false),
      onHide: () => _setActive(false),
    );
    _scheduleCamera();
  }

  void _setActive(bool active) {
    if (_active == active) return;
    _active = active;
    _scheduleCamera();
  }

  void _scheduleCamera() {
    _cameraWork = _cameraWork.then((_) => _syncCamera());
  }

  Future<void> _syncCamera() async {
    if (!_active || !mounted) {
      final camera = _camera;
      _camera = null;
      if (mounted) setState(() => _opening = true);
      await _disposeCamera(camera);
      return;
    }
    if (_camera != null) return;
    setState(() {
      _opening = true;
      _error = null;
    });
    CameraController? controller;
    try {
      final cameras = await availableCameras();
      if (!mounted || !_active) return;
      if (cameras.isEmpty) {
        throw const WorkerFailure('No camera was found on this device.');
      }
      final selected = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      controller = CameraController(
        selected,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted || !_active) return;
      _camera = controller;
      controller = null;
    } catch (error) {
      if (!mounted) return;
      _error = switch (error) {
        WorkerFailure(:final message) => message,
        CameraException(
          code: 'CameraAccessDenied' ||
              'CameraAccessDeniedWithoutPrompt' ||
              'CameraAccessRestricted',
        ) =>
          'Allow camera access in your device or browser settings.',
        _ =>
          'The camera could not start. Check that it is available and try again.',
      };
    } finally {
      await _disposeCamera(controller);
      if (mounted) setState(() => _opening = false);
    }
  }

  Future<void> _disposeCamera(CameraController? camera) async {
    try {
      await camera?.dispose();
    } on CameraException {
      // A camera disconnected by the operating system is already unavailable.
    }
  }

  Future<void> _takePhoto() async {
    final camera = _camera;
    if (_capturing || camera == null || !_active) return;
    setState(() {
      _capturing = true;
      _error = null;
    });
    final capture = _capture(camera);
    _cameraWork = capture;
    await capture;
  }

  Future<void> _capture(CameraController camera) async {
    try {
      final photo = await camera.takePicture();
      final capturedAt = DateTime.now().toUtc();
      if (await photo.length() > maxCaptureBytes) {
        throw const WorkerFailure(
          'The photo is too large. Take another photo.',
        );
      }
      final jpeg = await prepareEvidenceJpeg(await photo.readAsBytes());
      if (mounted) {
        Navigator.of(
          context,
        ).pop(EvidencePhoto(jpeg: jpeg, capturedAt: capturedAt));
      }
    } on WorkerFailure catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not take the photo. Try again.');
      }
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    _active = false;
    _scheduleCamera();
    unawaited(_cameraWork);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final camera = _camera;
    return Scaffold(
      appBar: AppBar(title: const Text('Capture evidence')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: camera != null
                    ? CameraPreview(camera)
                    : _opening
                    ? const CircularProgressIndicator()
                    : const Icon(Icons.no_photography_outlined, size: 64),
              ),
            ),
            if (_error case final message?)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(message),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton.icon(
                onPressed: camera == null
                    ? (_opening ? null : _scheduleCamera)
                    : (_capturing ? null : _takePhoto),
                icon: Icon(camera == null ? Icons.refresh : Icons.camera_alt),
                label: Text(
                  camera == null
                      ? 'Retry camera'
                      : _capturing
                      ? 'Preparing photoâ€¦'
                      : 'Take photo',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
