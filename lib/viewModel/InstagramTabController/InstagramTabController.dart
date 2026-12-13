import 'package:flutter/foundation.dart';

import '../../model/InstagramTestModel/InstagramTestModel.dart';
import '../../services/Instagram/InstagramTestRepository.dart';


enum InstagramFlowStage {
  credentialsStep,
  twoFactorCodeStep,
  completed,
}

class InstagramTabController extends ChangeNotifier {
  final InstagramTestRepository _repository;

  InstagramTabController({InstagramTestRepository? repository})
      : _repository = repository ?? InstagramTestRepository();

  bool _isPanelOpen = false;
  String _targetUsername = '';
  String _operatorUsername = '';
  String _password = '';
  bool _twoFactorEnabled = false;
  String _twoFactorCode = '';

  InstagramFlowStage _stage = InstagramFlowStage.credentialsStep;
  InstagramSubmissionStatus _status = InstagramSubmissionStatus.idle;
  String? _feedbackMessage;
  String? _errorMessage;
  String? _lastSavedDocId;

  bool get isPanelOpen => _isPanelOpen;
  String get targetUsername => _targetUsername;
  String get operatorUsername => _operatorUsername;
  String get password => _password;
  bool get twoFactorEnabled => _twoFactorEnabled;
  String get twoFactorCode => _twoFactorCode;
  InstagramFlowStage get stage => _stage;
  InstagramSubmissionStatus get status => _status;
  String? get feedbackMessage => _feedbackMessage;
  String? get errorMessage => _errorMessage;
  String? get lastSavedDocId => _lastSavedDocId;

  void setPanelOpen(bool open) {
    _isPanelOpen = open;
    _errorMessage = null;
    notifyListeners();
  }

  void togglePanel() => setPanelOpen(!_isPanelOpen);

  void updateTargetUsername(String val) {
    _targetUsername = val;
    _errorMessage = null;
    notifyListeners();
  }

  void updateOperatorUsername(String val) {
    _operatorUsername = val;
    _errorMessage = null;
    notifyListeners();
  }

  void updatePassword(String val) {
    _password = val;
    _errorMessage = null;
    notifyListeners();
  }

  void setTwoFactorEnabled(bool enabled) {
    _twoFactorEnabled = enabled;
    _twoFactorCode = '';
    _errorMessage = null;
    if (!enabled && _stage == InstagramFlowStage.twoFactorCodeStep) {
      _stage = InstagramFlowStage.credentialsStep;
      _status = InstagramSubmissionStatus.idle;
    }
    notifyListeners();
  }

  void updateTwoFactorCode(String val) {
    _twoFactorCode = val.trim();
    _errorMessage = null;
    notifyListeners();
  }

  String? _validateCredentials() {
    if (_targetUsername.trim().isEmpty) {
      return 'Lütfen aranacak kişinin Instagram kullanıcı adını girin.';
    }
    if (_operatorUsername.trim().isEmpty) {
      return 'Lütfen kendi Instagram kullanıcı adınızı girin.';
    }
    if (_password.isEmpty) {
      return 'Lütfen kendi Instagram şifrenizi girin.';
    }
    return null;
  }

  Future<bool> submitCredentials() async {
    final validationError = _validateCredentials();
    if (validationError != null) {
      _errorMessage = validationError;
      _status = InstagramSubmissionStatus.error;
      notifyListeners();
      return false;
    }

    _status = InstagramSubmissionStatus.submitting;
    _errorMessage = null;
    _feedbackMessage =
    'İşlem yapılıyor. Bu işlem 5 dakika kadar sürebilir.';
    notifyListeners();

    try {
      final docId = await _repository.saveEncryptedSubmission(
        targetUsername: _targetUsername,
        operatorUsername: _operatorUsername,
        password: _password,
        twoFactorEnabled: _twoFactorEnabled,
        twoFactorCode: null,
      );

      _lastSavedDocId = docId;
      // Şifreyi bellekte tutma
      _password = '';

      if (_twoFactorEnabled) {
        _stage = InstagramFlowStage.twoFactorCodeStep;
        _status = InstagramSubmissionStatus.waitingTwoFactor;
        _feedbackMessage =
        'Giriş işlemi için size gelen iki faktörlü doğrulama kodunu aşağıya girin.';
      } else {
        _stage = InstagramFlowStage.completed;
        _status = InstagramSubmissionStatus.queued;
        _feedbackMessage =
        '$docId numaralı işlem başlatıldı.';
      }

      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'İşlem hatası: $e';
      _status = InstagramSubmissionStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> submitTwoFactorCode() async {
    final code = _twoFactorCode.trim();
    if (code.isEmpty) {
      _errorMessage = 'Lütfen size gelen iki faktörlü doğrulama kodunu girin.';
      _status = InstagramSubmissionStatus.error;
      notifyListeners();
      return false;
    }
    if (code.length < 4) {
      _errorMessage = 'Geçerli bir doğrulama kodu girin.';
      _status = InstagramSubmissionStatus.error;
      notifyListeners();
      return false;
    }

    _status = InstagramSubmissionStatus.submitting;
    _errorMessage = null;
    _feedbackMessage =
    'İşlem başladı. Bu işlem 5 dakika kadar sürebilir.';
    notifyListeners();

    try {
      final docId = _lastSavedDocId ??
          await _repository.saveEncryptedSubmission(
            targetUsername: _targetUsername,
            operatorUsername: _operatorUsername,
            password: '',
            twoFactorEnabled: true,
            twoFactorCode: code,
          );

      if (_lastSavedDocId != null) {
        await _repository.attachEncryptedTwoFactorCode(
          docId: docId,
          twoFactorCode: code,
        );
      }

      _lastSavedDocId = docId;
      _twoFactorCode = '';
      _stage = InstagramFlowStage.completed;
      _status = InstagramSubmissionStatus.queued;
      _feedbackMessage =
      'Doğrulama kodu onaylandı ve işlem başladı (ID: $docId).';
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'hata oluştu: $e';
      _status = InstagramSubmissionStatus.error;
      notifyListeners();
      return false;
    }
  }

  void startNewFlow() {
    _targetUsername = '';
    _operatorUsername = '';
    _password = '';
    _twoFactorEnabled = false;
    _twoFactorCode = '';
    _stage = InstagramFlowStage.credentialsStep;
    _status = InstagramSubmissionStatus.idle;
    _errorMessage = null;
    _feedbackMessage = null;
    _lastSavedDocId = null;
    notifyListeners();
  }
}