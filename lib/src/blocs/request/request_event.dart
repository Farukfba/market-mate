import 'package:equatable/equatable.dart';
import '../../data/models/request_model.dart';
import '../../data/models/location_model.dart';

/// Request events
abstract class RequestEvent extends Equatable {
  const RequestEvent();

  @override
  List<Object?> get props => [];
}

class RequestCreate extends RequestEvent {
  final String customerId;
  final LocationModel pickupLocation;
  final LocationModel dropoffLocation;
  final String itemDescription;
  final String? itemPhotoUrl;
  final String? notes;

  const RequestCreate({
    required this.customerId,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.itemDescription,
    this.itemPhotoUrl,
    this.notes,
  });

  @override
  List<Object?> get props => [
        customerId,
        pickupLocation,
        dropoffLocation,
        itemDescription,
        itemPhotoUrl,
        notes,
      ];
}

class RequestLoad extends RequestEvent {
  final String requestId;

  const RequestLoad(this.requestId);

  @override
  List<Object?> get props => [requestId];
}

class RequestLoadCustomerRequests extends RequestEvent {
  final String customerId;

  const RequestLoadCustomerRequests(this.customerId);

  @override
  List<Object?> get props => [customerId];
}

class RequestUpdateStatus extends RequestEvent {
  final String requestId;
  final String status;

  const RequestUpdateStatus(this.requestId, this.status);

  @override
  List<Object?> get props => [requestId, status];
}

class RequestCancel extends RequestEvent {
  final String requestId;

  const RequestCancel(this.requestId);

  @override
  List<Object?> get props => [requestId];
}

class RequestDelete extends RequestEvent {
  final String requestId;

  const RequestDelete(this.requestId);

  @override
  List<Object?> get props => [requestId];
}

/// Request states
abstract class RequestState extends Equatable {
  const RequestState();

  @override
  List<Object?> get props => [];
}

class RequestInitial extends RequestState {
  const RequestInitial();
}

class RequestLoading extends RequestState {
  const RequestLoading();
}

class RequestCreated extends RequestState {
  final String requestId;

  const RequestCreated(this.requestId);

  @override
  List<Object?> get props => [requestId];
}

class RequestLoaded extends RequestState {
  final RequestModel request;

  const RequestLoaded(this.request);

  @override
  List<Object?> get props => [request];
}

class RequestListLoaded extends RequestState {
  final List<RequestModel> requests;

  const RequestListLoaded(this.requests);

  @override
  List<Object?> get props => [requests];
}

class RequestUpdated extends RequestState {
  const RequestUpdated();
}

class RequestCancelled extends RequestState {
  const RequestCancelled();
}

class RequestDeleted extends RequestState {
  const RequestDeleted();
}

class RequestError extends RequestState {
  final String message;

  const RequestError(this.message);

  @override
  List<Object?> get props => [message];
}
