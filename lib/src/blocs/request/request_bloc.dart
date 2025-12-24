import 'package:flutter_bloc/flutter_bloc.dart';
import 'request_event.dart';
import '../../data/repositories/request_repository.dart';
import '../../data/service_locator.dart';

export 'request_event.dart';

/// Request BLoC
class RequestBloc extends Bloc<RequestEvent, RequestState> {
  final RequestRepository _requestRepository;

  RequestBloc({
    required RequestRepository requestRepository,
  })  : _requestRepository = requestRepository,
        super(const RequestInitial()) {
    on<RequestCreate>(_onCreate);
    on<RequestLoad>(_onLoad);
    on<RequestLoadCustomerRequests>(_onLoadCustomerRequests);
    on<RequestUpdateStatus>(_onUpdateStatus);
    on<RequestCancel>(_onCancel);
    on<RequestDelete>(_onDelete);
  }

  /// Creates a new request
  Future<void> _onCreate(
      RequestCreate event, Emitter<RequestState> emit) async {
    print(
        '🔵 [RequestBloc] Creating request for customer: ${event.customerId}');
    emit(const RequestLoading());
    try {
      final requestId = await _requestRepository.createRequest(
        customerId: event.customerId,
        pickupLocation: event.pickupLocation,
        dropoffLocation: event.dropoffLocation,
        itemDescription: event.itemDescription,
        itemPhotoUrl: event.itemPhotoUrl,
        notes: event.notes,
      );

      print('🟢 [RequestBloc] Request created with ID: $requestId');

      // Auto-assign to nearest available agent
      try {
        print('🤖 [RequestBloc] Starting auto-assignment...');
        final request = await _requestRepository.getRequest(requestId);

        if (request != null) {
          final assignedAgentId = await ServiceLocator()
              .autoAssignmentService
              .autoAssignRequest(request);

          if (assignedAgentId != null) {
            print(
                '✅ [RequestBloc] Request auto-assigned to agent: $assignedAgentId');
          } else {
            print('⚠️ [RequestBloc] No available agents for auto-assignment');
          }
        }
      } catch (e) {
        print('⚠️ [RequestBloc] Auto-assignment failed: $e');
        // Don't fail the request creation if auto-assignment fails
      }

      emit(RequestCreated(requestId));
    } catch (e) {
      print('🔴 [RequestBloc] Error creating request: $e');
      emit(RequestError(e.toString()));
    }
  }

  /// Loads a request
  Future<void> _onLoad(RequestLoad event, Emitter<RequestState> emit) async {
    emit(const RequestLoading());
    try {
      final request = await _requestRepository.getRequest(event.requestId);
      if (request != null) {
        emit(RequestLoaded(request));
      } else {
        emit(const RequestError('Request not found'));
      }
    } catch (e) {
      emit(RequestError(e.toString()));
    }
  }

  /// Loads customer's requests
  Future<void> _onLoadCustomerRequests(
      RequestLoadCustomerRequests event, Emitter<RequestState> emit) async {
    print(
        '🔵 [RequestBloc] Loading requests for customer: ${event.customerId}');
    emit(const RequestLoading());
    try {
      await emit.forEach(
        _requestRepository.streamCustomerRequests(event.customerId),
        onData: (requests) {
          print('🟢 [RequestBloc] Received ${requests.length} requests');
          for (var req in requests) {
            print(
                '  - Request ${req.requestId}: ${req.status} - ${req.itemDescription}');
          }
          return RequestListLoaded(requests);
        },
        onError: (error, stackTrace) {
          print('🔴 [RequestBloc] Error loading requests: $error');
          return RequestError(error.toString());
        },
      );
    } catch (e) {
      print('🔴 [RequestBloc] Exception loading requests: $e');
      emit(RequestError(e.toString()));
    }
  }

  /// Updates request status
  Future<void> _onUpdateStatus(
      RequestUpdateStatus event, Emitter<RequestState> emit) async {
    emit(const RequestLoading());
    try {
      await _requestRepository.updateStatus(event.requestId, event.status);
      emit(const RequestUpdated());
    } catch (e) {
      emit(RequestError(e.toString()));
    }
  }

  /// Cancels request
  Future<void> _onCancel(
      RequestCancel event, Emitter<RequestState> emit) async {
    emit(const RequestLoading());
    try {
      await _requestRepository.cancelRequest(event.requestId);
      emit(const RequestCancelled());
    } catch (e) {
      emit(RequestError(e.toString()));
    }
  }

  /// Deletes request
  Future<void> _onDelete(
      RequestDelete event, Emitter<RequestState> emit) async {
    emit(const RequestLoading());
    try {
      await _requestRepository.deleteRequest(event.requestId);
      emit(const RequestDeleted());
    } catch (e) {
      emit(RequestError(e.toString()));
    }
  }
}
