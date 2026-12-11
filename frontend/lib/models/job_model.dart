class JobOpportunity {
  final int id;
  final int adminId;
  final String postedByAdmin;
  final int companyId;
  final String companyName;
  final String? companyWebsite;
  final String jobTitle;
  final String description;
  final String eligibility;
  final String location;
  final String applicationLink;
  final String deadline;
  final String status; // 'draft', 'published', 'closed'
  final String createdAt;

  JobOpportunity({
    required this.id,
    required this.adminId,
    required this.postedByAdmin,
    required this.companyId,
    required this.companyName,
    this.companyWebsite,
    required this.jobTitle,
    required this.description,
    required this.eligibility,
    required this.location,
    required this.applicationLink,
    required this.deadline,
    required this.status,
    required this.createdAt,
  });

  bool get isClosed => status == 'closed';
  bool get isDraft => status == 'draft';
  bool get isPublished => status == 'published';

  factory JobOpportunity.fromJson(Map<String, dynamic> json) {
    return JobOpportunity(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      adminId: json['admin_id'] is int
          ? json['admin_id']
          : int.parse(json['admin_id'].toString()),
      postedByAdmin: json['posted_by_admin'] ?? 'Administrator',
      companyId: json['company_id'] is int
          ? json['company_id']
          : int.parse(json['company_id'].toString()),
      companyName: json['company_name'] ?? '',
      companyWebsite: json['company_website'],
      jobTitle: json['job_title'] ?? '',
      description: json['description'] ?? '',
      eligibility: json['eligibility'] ?? '',
      location: json['location'] ?? '',
      applicationLink: json['application_link'] ?? '',
      deadline: json['deadline'] ?? '',
      status: json['status'] ?? 'published',
      createdAt: json['created_at'] ?? '',
    );
  }
}
