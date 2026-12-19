// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'contractor_repository.dart';
import 'contractor_state.dart';
import 'contractor_ui.dart';

class LiveContractorPhoto extends ConsumerStatefulWidget {
  const LiveContractorPhoto({super.key, required this.evidenceId});

  final String evidenceId;

  @override
  ConsumerState<LiveContractorPhoto> createState() =>
      _LiveContractorPhotoState();
}

class _LiveContractorPhotoState extends ConsumerState<LiveContractorPhoto> {
  NetworkImage? _image;
  bool _loading = true;
  bool _renewedAfterFailure = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPhoto();
  }

  @override
  void dispose() {
    _image?.evict();
    super.dispose();
  }

  Future<void> _loadPhoto() async {
    final previous = _image;
    setState(() {
      _image = null;
      _loading = true;
      _error = null;
    });
    await previous?.evict();
    if (!mounted) return;
    try {
      final repository = ref.read(liveEvidenceRepositoryProvider);
      var access = await repository.getEvidencePhoto(widget.evidenceId);
      if (!mounted) return;
      if (!access.expiresAt.isAfter(DateTime.now())) {
        access = await repository.getEvidencePhoto(widget.evidenceId);
      }
      if (!mounted) return;
      if (!access.expiresAt.isAfter(DateTime.now())) {
        throw const ContractorFailure('The photo link has expired. Try again.');
      }
      setState(() {
        _image = NetworkImage(
          access.url.toString(),
          webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
        );
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error is ContractorFailure
            ? error.message
            : 'Could not open the private photo.';
      });
    }
  }

  void _onImageFailure(NetworkImage image) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !identical(_image, image)) return;
      if (!_renewedAfterFailure) {
        _renewedAfterFailure = true;
        _loadPhoto();
      } else {
        setState(() {
          _image = null;
          _error = 'Could not load the private photo.';
        });
        image.evict();
      }
    });
  }

  void _retry() {
    _renewedAfterFailure = false;
    _loadPhoto();
  }

  @override
  Widget build(BuildContext context) {
    final image = _image;
    if (_loading || _error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(
                  semanticsLabel: 'Loading private photo',
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MutedText(_error!),
                  OutlinedButton(
                    onPressed: _retry,
                    child: const Text('Retry photo'),
                  ),
                ],
              ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (image != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image(
                image: image,
                fit: BoxFit.contain,
                semanticLabel: 'Private worker evidence photo',
                errorBuilder: (_, _, _) {
                  _onImageFailure(image);
                  return const Center(child: MutedText('Photo unavailable'));
                },
              ),
            ),
          ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _retry,
            child: const Text('Refresh photo'),
          ),
        ),
      ],
    );
  }
}
