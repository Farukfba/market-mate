import 'package:equatable/equatable.dart';
import '../../data/models/agent_model.dart';
import '../../data/models/location_model.dart';
import 'dart:io';

/// Agent events
abstract class AgentEvent extends Equatable {
  const AgentEvent();

  @override
  List<Object?> get props => [];
}

class AgentCreateProfile extends AgentEvent {
  final String agentId;
  final String userId;
  final File selfieFile;
  final File ninFile;
  final File bankDocFile;
  final String bankAccountNumber;
  final String bankName;

  const AgentCreateProfile({
    required this.agentId,
    required this.userId,
    required this.selfieFile,
    required this.ninFile,
    required this.bankDocFile,
    required this.bankAccountNumber,
    required this.bankName,
  });

  @override
  List<Object?> get props => [
        agentId,
        userId,
        selfieFile,
        ninFile,
        bankDocFile,
        bankAccountNumber,
        bankName,
      ];
}

class AgentLoad extends AgentEvent {
  final String agentId;

  const AgentLoad(this.agentId);

  @override
  List<Object?> get props => [agentId];
}

class AgentLoadVerified extends AgentEvent {
  const AgentLoadVerified();
}

class AgentLoadAvailable extends AgentEvent {
  const AgentLoadAvailable();
}

class AgentLoadPending extends AgentEvent {
  const AgentLoadPending();
}

class AgentUpdateLocation extends AgentEvent {
  final String agentId;
  final LocationModel location;

  const AgentUpdateLocation(this.agentId, this.location);

  @override
  List<Object?> get props => [agentId, location];
}

class AgentUpdateAvailability extends AgentEvent {
  final String agentId;
  final bool available;

  const AgentUpdateAvailability(this.agentId, this.available);

  @override
  List<Object?> get props => [agentId, available];
}

class AgentApprove extends AgentEvent {
  final String agentId;

  const AgentApprove(this.agentId);

  @override
  List<Object?> get props => [agentId];
}

class AgentReject extends AgentEvent {
  final String agentId;
  final String reason;

  const AgentReject(this.agentId, this.reason);

  @override
  List<Object?> get props => [agentId, reason];
}

class AgentFindNearest extends AgentEvent {
  final LocationModel customerLocation;
  final int limit;
  final double maxDistanceKm;

  const AgentFindNearest({
    required this.customerLocation,
    this.limit = 10,
    this.maxDistanceKm = 50.0,
  });

  @override
  List<Object?> get props => [customerLocation, limit, maxDistanceKm];
}

/// Agent states
abstract class AgentState extends Equatable {
  const AgentState();

  @override
  List<Object?> get props => [];
}

class AgentInitial extends AgentState {
  const AgentInitial();
}

class AgentLoading extends AgentState {
  const AgentLoading();
}

class AgentProfileCreated extends AgentState {
  const AgentProfileCreated();
}

class AgentLoaded extends AgentState {
  final AgentModel agent;

  const AgentLoaded(this.agent);

  @override
  List<Object?> get props => [agent];
}

class AgentListLoaded extends AgentState {
  final List<AgentModel> agents;

  const AgentListLoaded(this.agents);

  @override
  List<Object?> get props => [agents];
}

class AgentLocationUpdated extends AgentState {
  const AgentLocationUpdated();
}

class AgentAvailabilityUpdated extends AgentState {
  const AgentAvailabilityUpdated();
}

class AgentApproved extends AgentState {
  const AgentApproved();
}

class AgentRejected extends AgentState {
  const AgentRejected();
}

class AgentError extends AgentState {
  final String message;

  const AgentError(this.message);

  @override
  List<Object?> get props => [message];
}
