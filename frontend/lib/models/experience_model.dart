class InterviewExperience {
  final int id;
  final int userId;
  final String studentName;
  final String studentCollege;
  final String studentBranch;
  final int companyId;
  final String companyName;
  final String? companyWebsite;
  final String jobRole;
  final String interviewDate;
  final int roundsCount;
  final String questions;
  final String difficulty; // 'Easy', 'Medium', 'Hard'
  final String experience;
  final String preparationTips;
  final String createdAt;

  InterviewExperience({
    required this.id,
    required this.userId,
    required this.studentName,
    required this.studentCollege,
    required this.studentBranch,
    required this.companyId,
    required this.companyName,
    this.companyWebsite,
    required this.jobRole,
    required this.interviewDate,
    required this.roundsCount,
    required this.questions,
    required this.difficulty,
    required this.experience,
    required this.preparationTips,
    required this.createdAt,
  });

  factory InterviewExperience.fromJson(Map<String, dynamic> json) {
    return InterviewExperience(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      userId: json['user_id'] is int
          ? json['user_id']
          : int.parse(json['user_id'].toString()),
      studentName: json['student_name'] ?? 'Anonymous Student',
      studentCollege: json['student_college'] ?? '',
      studentBranch: json['student_branch'] ?? '',
      companyId: json['company_id'] is int
          ? json['company_id']
          : int.parse(json['company_id'].toString()),
      companyName: json['company_name'] ?? '',
      companyWebsite: json['company_website'],
      jobRole: json['job_role'] ?? '',
      interviewDate: json['interview_date'] ?? '',
      roundsCount: json['rounds_count'] is int
          ? json['rounds_count']
          : int.tryParse(json['rounds_count']?.toString() ?? '1') ?? 1,
      questions: json['questions'] ?? '',
      difficulty: json['difficulty'] ?? 'Medium',
      experience: json['experience'] ?? '',
      preparationTips: json['preparation_tips'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }
}
