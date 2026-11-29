import '../../../../api_models/api_response.dart';
import '../model/call_history_model.dart';
import '../model/callback_request_model.dart';

abstract class CallHistoryRepository {
  Future<ApiResponse<CallHistoryModel>> get();
  Future<ApiResponse<CallbackListModel>> getCallbacks();
  Future<ApiResponse<String>> initiateCallback(String callbackId);
}
