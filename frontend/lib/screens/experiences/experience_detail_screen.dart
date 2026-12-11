import 'package:material_ui/material_ui.dart';
import '../../models/experience_model.dart';
import '../../widgets/difficulty_badge.dart';

class ExperienceDetailScreen extends StatelessWidget {
  final InterviewExperience experience;

  const ExperienceDetailScreen({super.key, required this.experience});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(experience.companyName),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Company & Role Header Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade100),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          experience.jobRole,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0D47A1),
                          ),
                        ),
                      ),
                      DifficultyBadge(difficulty: experience.difficulty),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.business_rounded, size: 16, color: Colors.blueGrey),
                      const SizedBox(width: 4),
                      Text(
                        experience.companyName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      if (experience.companyWebsite != null &&
                          experience.companyWebsite!.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Text(
                          '(${experience.companyWebsite})',
                          style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade600),
                        ),
                      ]
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined, size: 15, color: Colors.blueGrey),
                      const SizedBox(width: 4),
                      Text(
                        'Interview Date: ${experience.interviewDate}',
                        style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
                      ),
                      const SizedBox(width: 14),
                      const Icon(Icons.repeat_rounded, size: 16, color: Colors.blueGrey),
                      const SizedBox(width: 4),
                      Text(
                        '${experience.roundsCount} Rounds',
                        style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Contributor metadata
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.person_pin_rounded, size: 22, color: Colors.indigo),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Shared by ${experience.studentName} (${experience.studentCollege.isNotEmpty ? experience.studentCollege : "Student"})',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade800),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Section 1: Questions Asked
            _buildSection(
              title: 'Questions Asked',
              icon: Icons.help_outline_rounded,
              content: experience.questions,
              color: Colors.deepPurple,
            ),
            const SizedBox(height: 20),

            // Section 2: Overall Interview Experience
            _buildSection(
              title: 'Overall Experience',
              icon: Icons.rate_review_outlined,
              content: experience.experience,
              color: Colors.teal,
            ),
            const SizedBox(height: 20),

            // Section 3: Preparation Tips
            _buildSection(
              title: 'Preparation Tips for Juniors',
              icon: Icons.lightbulb_outline_rounded,
              content: experience.preparationTips,
              color: Colors.orange.shade800,
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required String content,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: Color(0xFF263238),
            ),
          ),
        ],
      ),
    );
  }
}
