import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../util/debouncer.dart';

class TextFieldController {
  final TextEditingController controller;
  final FocusNode focusNode;
  final Debouncer _debouncer;

  final RxBool isValid = false.obs;
  final RxBool isChecking = false.obs;
  final RxString errorMessage = ''.obs;

  final Function(String)? onChangeDebounced;
  final Future<bool> Function(String)? validator;
  final VoidCallback? onEditingComplete;
  final VoidCallback? onFocusLost;

  // ✅ new: validate when typing stops (debounced)
  final bool validateOnDebounce;

  bool _isDisposed = false;

  final bool _ownsController;
  final bool _ownsFocusNode;

  int _validationRunId = 0;
  String _lastValidatedText = '';
  bool _dirty = false;

  TextFieldController({
    TextEditingController? controller,
    FocusNode? focusNode,
    int debounceDuration = 500,
    this.onChangeDebounced,
    this.validator,
    this.onEditingComplete,
    this.onFocusLost,
    this.validateOnDebounce = false,
  })  : _ownsController = controller == null,
        _ownsFocusNode = focusNode == null,
        controller = controller ?? TextEditingController(),
        focusNode = focusNode ?? FocusNode(),
        _debouncer = Debouncer(milliseconds: debounceDuration) {
    _setupListeners();
  }

  void _setupListeners() {
    controller.addListener(_onTextChanged);
    focusNode.addListener(_onFocusChange);
  }

  void _onTextChanged() {
    if (_isDisposed) return;

    final text = controller.text.trim();
    _dirty = true;

    if (text.isEmpty) {
      _dirty = false;
      _validationRunId++; // invalidate inflight validation
      _lastValidatedText = '';
      isChecking.value = false;
      isValid.value = false;
      errorMessage.value = '';
      return;
    }

    // Clear error while typing (optional)
    errorMessage.value = '';

    _debouncer.run(() {
      if (_isDisposed) return;

      final latest = controller.text.trim();
      onChangeDebounced?.call(latest);

      // ✅ real-time validate when typing stops
      if (validateOnDebounce) {
        validateNow(force: true);
      }
    });
  }

  void _onFocusChange() {
    if (_isDisposed) return;

    final hasFocus = focusNode.hasFocus;
    final text = controller.text.trim();

    if (!hasFocus && text.isNotEmpty) {
      onFocusLost?.call();

      // ✅ validate on blur if user changed since last validation
      validateNow(force: _dirty);

      onEditingComplete?.call();
    }
  }

  Future<void> validateNow({bool force = false}) async {
    if (_isDisposed || validator == null) return;

    final text = controller.text.trim();
    if (text.isEmpty) return;

    if (!force && text == _lastValidatedText) return;
    _lastValidatedText = text;

    await _validate(text);
  }

  Future<void> _validate(String text) async {
    if (_isDisposed || validator == null) return;

    final runId = ++_validationRunId;

    isChecking.value = true;
    errorMessage.value = '';

    try {
      final ok = await validator!(text);

      if (_isDisposed || runId != _validationRunId) return;

      isValid.value = ok;
      _dirty = false;
    } catch (e) {
      if (_isDisposed || runId != _validationRunId) return;

      isValid.value = false;
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      // keep _dirty true so blur can retry if you want
    } finally {
      if (_isDisposed || runId != _validationRunId) return;
      isChecking.value = false;
    }
  }

  void dispose() {
    _isDisposed = true;

    focusNode.removeListener(_onFocusChange);
    controller.removeListener(_onTextChanged);

    _debouncer.dispose();

    if (_ownsController) controller.dispose();
    if (_ownsFocusNode) focusNode.dispose();
  }
}
