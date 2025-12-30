import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/text_styles.dart';
import '../../data/service_locator.dart';
import '../admin/admin_dashboard_screen.dart';
import '../debug/assign_requests_screen.dart';
import '../debug/test_notification_screen.dart';
import '../payment/payment_history_screen.dart';
import '../analytics/agent_analytics_screen.dart';
import 'agent_tasks_screen.dart';

class AgentHomeScreen extends StatefulWidget {
  const AgentHomeScreen({Key? key}) : super(key: key);

  @override
  State<AgentHomeScreen> createState() => _AgentHomeScreenState();
}

class _AgentHomeScreenState extends State<AgentHomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const AgentHomeTab(),
    const AgentEarningsTab(),
    const AgentProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet_outlined),
            activeIcon: Icon(Icons.account_balance_wallet),
            label: 'Earnings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// Agent Home Tab
class AgentHomeTab extends StatefulWidget {
  const AgentHomeTab({Key? key}) : super(key: key);

  @override
  State<AgentHomeTab> createState() => _AgentHomeTabState();
}

class _AgentHomeTabState extends State<AgentHomeTab> {
  bool _isAvailable = false;
  bool _isLoadingAvailability = false;

  @override
  void initState() {
    super.initState();
    _loadAvailability();
  }

  Future<void> _loadAvailability() async {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      try {
        final agent = await ServiceLocator()
            .realtimeService
            .getAgent(authState.user.userId);
        if (agent != null && mounted) {
          setState(() {
            _isAvailable = agent.isAvailable;
          });

          // If agent is already online, update location
          if (agent.isAvailable) {
            try {
              print('🔍 Agent is online, updating location...');
              final position =
                  await ServiceLocator().locationService.getCurrentLocation();
              await ServiceLocator().realtimeService.updateAgentLocation(
                    authState.user.userId,
                    position.latitude,
                    position.longitude,
                  );
              print(
                  '📍 Agent location updated: ${position.latitude}, ${position.longitude}');
            } catch (e) {
              print('⚠️ Failed to update location on init: $e');
            }
          }
        }
      } catch (e) {
        print('Error loading availability: $e');
      }
    }
  }

  Future<void> _toggleAvailability(bool value) async {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) return;

    setState(() => _isLoadingAvailability = true);

    try {
      // If going online, update location first
      if (value) {
        try {
          final position =
              await ServiceLocator().locationService.getCurrentLocation();
          await ServiceLocator().realtimeService.updateAgentLocation(
                authState.user.userId,
                position.latitude,
                position.longitude,
              );
          print(
              '📍 Agent location updated: ${position.latitude}, ${position.longitude}');
        } catch (e) {
          print('⚠️ Failed to update location: $e');
          // Continue anyway - availability can be updated without location
        }
      }

      await ServiceLocator()
          .realtimeService
          .updateAgentAvailability(authState.user.userId, value);

      if (mounted) {
        setState(() {
          _isAvailable = value;
          _isLoadingAvailability = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              value
                  ? 'You are now online and accepting deliveries'
                  : 'You are now offline',
            ),
            backgroundColor: value ? AppColors.success : AppColors.warning,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingAvailability = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update availability: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agent Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bug_report),
            onPressed: () async {
              // Debug: Check Firebase directly
              final authState = context.read<AuthBloc>().state;
              if (authState is AuthAuthenticated) {
                print(
                    '🔍 [DEBUG] ========== FIREBASE DEBUG CHECK (AGENT) ==========');
                print('🔍 [DEBUG] Current agent ID: ${authState.user.userId}');
                print('🔍 [DEBUG] Agent email: ${authState.user.email}');
                print('🔍 [DEBUG] Agent role: ${authState.user.role}');

                // Get Firebase reference and check ALL tasks
                final dbRef =
                    ServiceLocator().realtimeService.database.ref('tasks');
                final snapshot = await dbRef.get();

                if (snapshot.exists) {
                  final allData =
                      Map<String, dynamic>.from(snapshot.value as Map);
                  print(
                      '🔍 [DEBUG] Found ${allData.length} total tasks in database');

                  allData.forEach((key, value) {
                    final data = Map<String, dynamic>.from(value as Map);
                    final agentId = data['agentId'] ?? 'NO_AGENT_ID';
                    final matches = agentId == authState.user.userId;
                    print('  ${matches ? "✅" : "❌"} Task $key:');
                    print('    agentId: $agentId');
                    print('    status: ${data['status']}');
                    print('    requestId: ${data['requestId']}');
                    print('    matches current agent: $matches');
                  });
                } else {
                  print('🔍 [DEBUG] No tasks in database!');
                  print(
                      '🔍 [DEBUG] Tasks are created when requests are assigned to agents.');
                  print(
                      '🔍 [DEBUG] Check if any requests exist and assign them.');
                }
                print('🔍 [DEBUG] ========================================');

                // Try to get tasks directly
                ServiceLocator()
                    .taskRepository
                    .streamAgentTasks(authState.user.userId)
                    .listen((tasks) {
                  print(
                      '🔍 [DEBUG STREAM] Direct stream returned ${tasks.length} tasks');
                  for (var task in tasks) {
                    print(
                        '  🔍 Task: ${task.taskId} | Status: ${task.status} | Earnings: ₦${task.earnings}');
                  }
                });
              }
            },
            tooltip: 'Debug Firebase',
          ),
          IconButton(
            icon: const Icon(Icons.assignment_ind),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AssignRequestsToAgentScreen(),
                ),
              );
            },
            tooltip: 'Assign Requests (Debug)',
          ),
          IconButton(
            icon: const Icon(Icons.notifications_active),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TestNotificationScreen(),
                ),
              );
            },
            tooltip: 'Test Notifications',
          ),
          IconButton(
            icon: const Icon(Icons.task_alt),
            onPressed: () {
              final authState = context.read<AuthBloc>().state;
              if (authState is AuthAuthenticated) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AgentTasksScreen(
                      agentId: authState.user.userId,
                    ),
                  ),
                );
              }
            },
            tooltip: 'My Tasks',
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: Navigate to notifications
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _isAvailable
                        ? [
                            AppColors.success,
                            AppColors.success.withOpacity(0.8),
                          ]
                        : [
                            Colors.grey,
                            Colors.grey.withOpacity(0.8),
                          ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isAvailable
                                  ? 'You\'re Online'
                                  : 'You\'re Offline',
                              style: AppTextStyles.h2.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _isAvailable
                                  ? 'Ready to accept deliveries'
                                  : 'Go online to receive requests',
                              style: AppTextStyles.body1.copyWith(
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                        Switch(
                          value: _isAvailable,
                          onChanged: _isLoadingAvailability
                              ? null
                              : _toggleAvailability,
                          activeColor: Colors.white,
                          activeTrackColor: Colors.white.withOpacity(0.5),
                          inactiveThumbColor: Colors.grey,
                          inactiveTrackColor: Colors.grey.withOpacity(0.3),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Stats Cards
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        title: 'Today\'s Deliveries',
                        value: '0',
                        icon: Icons.delivery_dining,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        title: 'Today\'s Earnings',
                        value: '₦0',
                        icon: Icons.account_balance_wallet,
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Available Tasks Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Available Deliveries',
                      style: AppTextStyles.h3,
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 64,
                            color: AppColors.textSecondary.withOpacity(0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No deliveries available',
                            style: AppTextStyles.body1.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Check back later for new requests',
                            style: AppTextStyles.body2.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// Stat Card Widget
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 24,
            color: color,
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: AppTextStyles.h2.copyWith(
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// Earnings Tab
class AgentEarningsTab extends StatelessWidget {
  const AgentEarningsTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Earnings'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Total Earnings Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.success,
                    AppColors.success.withOpacity(0.8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Earnings',
                    style: AppTextStyles.body1.copyWith(
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '₦0.00',
                    style: AppTextStyles.displayLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Completed',
                              style: AppTextStyles.caption.copyWith(
                                color: Colors.white.withOpacity(0.8),
                              ),
                            ),
                            Text(
                              '0 deliveries',
                              style: AppTextStyles.body1.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Rating',
                              style: AppTextStyles.caption.copyWith(
                                color: Colors.white.withOpacity(0.8),
                              ),
                            ),
                            Row(
                              children: [
                                const Icon(
                                  Icons.star,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '0.0',
                                  style: AppTextStyles.body1.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Earnings History
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Earnings',
                  style: AppTextStyles.h3,
                ),
                TextButton(
                  onPressed: () {
                    // TODO: View all
                  },
                  child: const Text('View All'),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 64,
                      color: AppColors.textSecondary.withOpacity(0.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No earnings yet',
                      style: AppTextStyles.body1.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Profile Tab
class AgentProfileTab extends StatelessWidget {
  const AgentProfileTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is AuthAuthenticated) {
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                // Profile Header
                Center(
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: AppColors.primary.withOpacity(0.2),
                            child: Icon(
                              Icons.person,
                              size: 50,
                              color: AppColors.primary,
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: AppColors.success,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        state.user.name,
                        style: AppTextStyles.h2,
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.success.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Verified Agent',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),
                const Divider(),
                const SizedBox(height: 16),

                // User ID Display & Copy (for admin setup)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.fingerprint, color: AppColors.primary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'User ID',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              state.user.userId,
                              style: AppTextStyles.body2.copyWith(
                                fontFamily: 'monospace',
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy, size: 18),
                        tooltip: 'Copy User ID',
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: state.user.userId));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('User ID copied to clipboard!'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Admin Dashboard Access (shows only for admins)
                FutureBuilder<bool>(
                  future: ServiceLocator().adminRepository.isAdmin(state.user.userId),
                  builder: (context, snapshot) {
                    if (snapshot.data == true) {
                      return Column(
                        children: [
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.primary,
                                  AppColors.primary.withOpacity(0.7),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const AdminDashboardScreen(),
                                    ),
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Icon(
                                          Icons.admin_panel_settings,
                                          color: Colors.white,
                                          size: 24,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Admin Dashboard',
                                              style: AppTextStyles.titleMedium.copyWith(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              'Manage users, agents & requests',
                                              style: AppTextStyles.caption.copyWith(
                                                color: Colors.white.withOpacity(0.9),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Icon(
                                        Icons.arrow_forward_ios,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Divider(),
                          const SizedBox(height: 16),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),

                // Menu Items
                _ProfileMenuItem(
                  icon: Icons.person_outline,
                  title: 'Edit Profile',
                  onTap: () {
                    // TODO: Navigate to edit profile
                  },
                ),
                _ProfileMenuItem(
                  icon: Icons.verified_user_outlined,
                  title: 'Verification Documents',
                  onTap: () {
                    // TODO: Navigate to documents
                  },
                ),
                _ProfileMenuItem(
                  icon: Icons.account_balance_outlined,
                  title: 'Bank Details',
                  onTap: () {
                    // TODO: Navigate to bank details
                  },
                ),
                _ProfileMenuItem(
                  icon: Icons.location_on_outlined,
                  title: 'Service Areas',
                  onTap: () {
                    // TODO: Navigate to service areas
                  },
                ),
                _ProfileMenuItem(
                  icon: Icons.star_outline,
                  title: 'Ratings & Reviews',
                  onTap: () {
                    // TODO: Navigate to ratings
                  },
                ),
                _ProfileMenuItem(
                  icon: Icons.payment_outlined,
                  title: 'Earnings History',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PaymentHistoryScreen(
                          userId: context.read<AuthBloc>().state is AuthAuthenticated
                              ? (context.read<AuthBloc>().state as AuthAuthenticated).user.userId
                              : '',
                          isAgent: true,
                        ),
                      ),
                    );
                  },
                ),
                _ProfileMenuItem(
                  icon: Icons.analytics_outlined,
                  title: 'Performance Analytics',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AgentAnalyticsScreen(
                          agentId: context.read<AuthBloc>().state is AuthAuthenticated
                              ? (context.read<AuthBloc>().state as AuthAuthenticated).user.userId
                              : '',
                        ),
                      ),
                    );
                  },
                ),
                _ProfileMenuItem(
                  icon: Icons.help_outline,
                  title: 'Help & Support',
                  onTap: () {
                    // TODO: Navigate to help
                  },
                ),

                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),

                // Logout Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Logout'),
                          content:
                              const Text('Are you sure you want to logout?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                                context
                                    .read<AuthBloc>()
                                    .add(const AuthSignOut());
                              },
                              child: const Text('Logout'),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text('Logout'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: BorderSide(color: AppColors.error),
                    ),
                  ),
                ),
              ],
            );
          }

          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}

// Profile Menu Item Widget
class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
    );
  }
}
