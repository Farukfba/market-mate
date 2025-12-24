import 'package:flutter_bloc/flutter_bloc.dart';
import 'agent_event.dart';
import '../../data/repositories/agent_repository.dart';

export 'agent_event.dart';

/// Agent BLoC
class AgentBloc extends Bloc<AgentEvent, AgentState> {
  final AgentRepository _agentRepository;

  AgentBloc({
    required AgentRepository agentRepository,
  })  : _agentRepository = agentRepository,
        super(const AgentInitial()) {
    on<AgentCreateProfile>(_onCreateProfile);
    on<AgentLoad>(_onLoad);
    on<AgentLoadVerified>(_onLoadVerified);
    on<AgentLoadAvailable>(_onLoadAvailable);
    on<AgentLoadPending>(_onLoadPending);
    on<AgentUpdateLocation>(_onUpdateLocation);
    on<AgentUpdateAvailability>(_onUpdateAvailability);
    on<AgentApprove>(_onApprove);
    on<AgentReject>(_onReject);
    on<AgentFindNearest>(_onFindNearest);
  }

  /// Creates agent profile
  Future<void> _onCreateProfile(
      AgentCreateProfile event, Emitter<AgentState> emit) async {
    emit(const AgentLoading());
    try {
      await _agentRepository.createAgentProfile(
        agentId: event.agentId,
        userId: event.userId,
        selfieFile: event.selfieFile,
        ninFile: event.ninFile,
        bankDocFile: event.bankDocFile,
        bankAccountNumber: event.bankAccountNumber,
        bankName: event.bankName,
      );

      emit(const AgentProfileCreated());
    } catch (e) {
      emit(AgentError(e.toString()));
    }
  }

  /// Loads an agent
  Future<void> _onLoad(AgentLoad event, Emitter<AgentState> emit) async {
    emit(const AgentLoading());
    try {
      await emit.forEach(
        _agentRepository.streamAgent(event.agentId),
        onData: (agent) {
          if (agent != null) {
            return AgentLoaded(agent);
          } else {
            return const AgentError('Agent not found');
          }
        },
        onError: (error, stackTrace) => AgentError(error.toString()),
      );
    } catch (e) {
      emit(AgentError(e.toString()));
    }
  }

  /// Loads verified agents
  Future<void> _onLoadVerified(
      AgentLoadVerified event, Emitter<AgentState> emit) async {
    emit(const AgentLoading());
    try {
      final agents = await _agentRepository.getVerifiedAgents();
      emit(AgentListLoaded(agents));
    } catch (e) {
      emit(AgentError(e.toString()));
    }
  }

  /// Loads available agents
  Future<void> _onLoadAvailable(
      AgentLoadAvailable event, Emitter<AgentState> emit) async {
    emit(const AgentLoading());
    try {
      final agents = await _agentRepository.getAvailableAgents();
      emit(AgentListLoaded(agents));
    } catch (e) {
      emit(AgentError(e.toString()));
    }
  }

  /// Loads pending agents
  Future<void> _onLoadPending(
      AgentLoadPending event, Emitter<AgentState> emit) async {
    emit(const AgentLoading());
    try {
      await emit.forEach(
        _agentRepository.streamPendingAgents(),
        onData: (agents) => AgentListLoaded(agents),
        onError: (error, stackTrace) => AgentError(error.toString()),
      );
    } catch (e) {
      emit(AgentError(e.toString()));
    }
  }

  /// Updates agent location
  Future<void> _onUpdateLocation(
      AgentUpdateLocation event, Emitter<AgentState> emit) async {
    try {
      await _agentRepository.updateLocation(event.agentId, event.location);
      emit(const AgentLocationUpdated());
    } catch (e) {
      emit(AgentError(e.toString()));
    }
  }

  /// Updates agent availability
  Future<void> _onUpdateAvailability(
      AgentUpdateAvailability event, Emitter<AgentState> emit) async {
    emit(const AgentLoading());
    try {
      await _agentRepository.updateAvailability(event.agentId, event.available);
      emit(const AgentAvailabilityUpdated());
    } catch (e) {
      emit(AgentError(e.toString()));
    }
  }

  /// Approves agent
  Future<void> _onApprove(AgentApprove event, Emitter<AgentState> emit) async {
    emit(const AgentLoading());
    try {
      await _agentRepository.approveAgent(event.agentId);
      emit(const AgentApproved());
    } catch (e) {
      emit(AgentError(e.toString()));
    }
  }

  /// Rejects agent
  Future<void> _onReject(AgentReject event, Emitter<AgentState> emit) async {
    emit(const AgentLoading());
    try {
      await _agentRepository.rejectAgent(event.agentId, event.reason);
      emit(const AgentRejected());
    } catch (e) {
      emit(AgentError(e.toString()));
    }
  }

  /// Finds nearest agents
  Future<void> _onFindNearest(
      AgentFindNearest event, Emitter<AgentState> emit) async {
    emit(const AgentLoading());
    try {
      final agents = await _agentRepository.findNearestAgents(
        event.customerLocation,
        limit: event.limit,
        maxDistanceKm: event.maxDistanceKm,
      );
      emit(AgentListLoaded(agents));
    } catch (e) {
      emit(AgentError(e.toString()));
    }
  }
}
