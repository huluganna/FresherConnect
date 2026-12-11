import 'package:material_ui/material_ui.dart';
import '../../models/user_model.dart';
import '../../models/experience_model.dart';
import '../../models/job_model.dart';
import '../../services/auth_service.dart';
import '../../services/experience_service.dart';
import '../../services/job_service.dart';
import '../../widgets/difficulty_badge.dart';
import '../../widgets/state_views.dart';
import '../experiences/experience_detail_screen.dart';
import '../jobs/job_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final Function(int) onNavigateTab;

  const HomeScreen({super.key, required this.onNavigateTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  User? _currentUser;
  List<InterviewExperience> _recentExperiences = [];
  List<JobOpportunity> _recentJobs = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadHomeData();
  }

  Future<void> _loadHomeData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = await AuthService.getCachedUser() ?? await AuthService.fetchProfile();
      final experiences = await ExperienceService.fetchExperiences();
      final jobs = await JobService.fetchJobs();

      if (mounted) {
        setState(() {
          _currentUser = user;
          _recentExperiences = experiences.take(3).toList();
          _recentJobs = jobs.take(3).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceAll('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return const LoadingView(message: 'Loading your dashboard...');
    }

    if (_errorMessage != null) {
      return ErrorStateView(
        message: _errorMessage!,
        onRetry: _loadHomeData,
      );
    }

    final studentName = _currentUser?.name.split(' ').first ?? 'Student';

    return RefreshIndicator(
      onRefresh: _loadHomeData,
      child: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Welcome Card
          Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [theme.colorScheme.primary, const Color(0xFF1565C0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.primary.withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Welcome back, $studentName! 👋',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _currentUser?.role.toUpperCase() ?? 'STUDENT',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _currentUser?.college.isNotEmpty == true
                      ? _currentUser!.college
                      : 'Prepare, Learn, and Crack Campus Placements',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Quick Navigation Banner Buttons
          Row(
            children: [
              Expanded(
                child: _buildQuickActionCard(
                  title: 'Interview\nExperiences',
                  subtitle: '${_recentExperiences.length}+ Shared',
                  icon: Icons.chat_bubble_outline_rounded,
                  color: Colors.teal,
                  onTap: () => widget.onNavigateTab(1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionCard(
                  title: 'Verified\nJob Openings',
                  subtitle: '${_recentJobs.length}+ Active',
                  icon: Icons.work_outline_rounded,
                  color: Colors.indigo,
                  onTap: () => widget.onNavigateTab(2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Section 1: Recent Interview Experiences
          _buildSectionHeader(
            title: 'Recent Interview Experiences',
            onViewAll: () => widget.onNavigateTab(1),
          ),
          const SizedBox(height: 10),
          if (_recentExperiences.isEmpty)
            _buildEmptySection('No interview experiences shared yet.')
          else
            ..._recentExperiences.map((exp) => _buildExperienceCard(exp)),

          const SizedBox(height: 24),

          // Section 2: Recent Job Opportunities
          _buildSectionHeader(
            title: 'Latest Verified Jobs',
            onViewAll: () => widget.onNavigateTab(2),
          ),
          const SizedBox(height: 10),
          if (_recentJobs.isEmpty)
            _buildEmptySection('No job opportunities posted yet.')
          else
            ..._recentJobs.map((job) => _buildJobCard(job)),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: color.withValues(alpha: 0.9),
                height: 1.2,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader({required String title, required VoidCallback onViewAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Color(0xFF263238),
          ),
        ),
        TextButton(
          onPressed: onViewAll,
          child: const Text('View All'),
        ),
      ],
    );
  }

  Widget _buildExperienceCard(InterviewExperience exp) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        title: Row(
          children: [
            Expanded(
              child: Text(
                exp.companyName,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
            DifficultyBadge(difficulty: exp.difficulty),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              exp.jobRole,
              style: const TextStyle(fontWeight: FontWeight.w500, color: Color(0xFF455A64)),
            ),
            const SizedBox(height: 2),
            Text(
              '${exp.roundsCount} Rounds • Shared by ${exp.studentName}',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ExperienceDetailScreen(experience: exp),
            ),
          );
        },
      ),
    );
  }

  Widget _buildJobCard(JobOpportunity job) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              job.companyName.isNotEmpty ? job.companyName[0].toUpperCase() : 'J',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade800,
                fontSize: 18,
              ),
            ),
          ),
        ),
        title: Text(
          job.jobTitle,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(
              '${job.companyName} • ${job.location}',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 2),
            Text(
              'Deadline: ${job.deadline}',
              style: TextStyle(fontSize: 11, color: Colors.red.shade700, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => JobDetailScreen(job: job),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptySection(String message) {
    return Container(
      padding: const EdgeInsets.all(20),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Text(
        message,
        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
      ),
    );
  }
}
