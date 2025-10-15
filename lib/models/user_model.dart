import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String userType; // 'client' or 'freelancer'
  final bool profileComplete;
  final String? bio;
  final String? profileImage;
  final List<String>? skills;
  final double? hourlyRate;
  final String? location;
  final DateTime? createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.userType,
    this.profileComplete = false,
    this.bio,
    this.profileImage,
    this.skills,
    this.hourlyRate,
    this.location,
    this.createdAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      userType: data['userType'] ?? 'freelancer',
      profileComplete: data['profileComplete'] ?? false,
      bio: data['bio'],
      profileImage: data['profileImage'],
      skills: data['skills'] != null ? List<String>.from(data['skills']) : null,
      hourlyRate: data['hourlyRate']?.toDouble(),
      location: data['location'],
      createdAt: data['createdAt']?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'userType': userType,
      'profileComplete': profileComplete,
      'bio': bio,
      'profileImage': profileImage,
      'skills': skills,
      'hourlyRate': hourlyRate,
      'location': location,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
    };
  }
}

class JobModel {
  final String? id;
  final String clientId;
  final String title;
  final String description;
  final List<String> requiredSkills;
  final double budget;
  final String budgetType; // 'fixed' or 'hourly'
  final String status; // 'open', 'in_progress', 'completed', 'closed'
  final DateTime? createdAt;
  final DateTime? deadline;
  final String? clientName;

  JobModel({
    this.id,
    required this.clientId,
    required this.title,
    required this.description,
    required this.requiredSkills,
    required this.budget,
    this.budgetType = 'fixed',
    this.status = 'open',
    this.createdAt,
    this.deadline,
    this.clientName,
  });

  factory JobModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return JobModel(
      id: doc.id,
      clientId: data['clientId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      requiredSkills: List<String>.from(data['requiredSkills'] ?? []),
      budget: data['budget']?.toDouble() ?? 0.0,
      budgetType: data['budgetType'] ?? 'fixed',
      status: data['status'] ?? 'open',
      createdAt: data['createdAt']?.toDate(),
      deadline: data['deadline']?.toDate(),
      clientName: data['clientName'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'clientId': clientId,
      'title': title,
      'description': description,
      'requiredSkills': requiredSkills,
      'budget': budget,
      'budgetType': budgetType,
      'status': status,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      'deadline': deadline,
      'clientName': clientName,
    };
  }
}

class ApplicationModel {
  final String? id;
  final String jobId;
  final String freelancerId;
  final String coverLetter;
  final double proposedRate;
  final String status; // 'pending', 'accepted', 'rejected'
  final DateTime? appliedAt;
  final int? matchScore; // AI matching score (0-100)

  ApplicationModel({
    this.id,
    required this.jobId,
    required this.freelancerId,
    required this.coverLetter,
    required this.proposedRate,
    this.status = 'pending',
    this.appliedAt,
    this.matchScore,
  });

  factory ApplicationModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return ApplicationModel(
      id: doc.id,
      jobId: data['jobId'] ?? '',
      freelancerId: data['freelancerId'] ?? '',
      coverLetter: data['coverLetter'] ?? '',
      proposedRate: data['proposedRate']?.toDouble() ?? 0.0,
      status: data['status'] ?? 'pending',
      appliedAt: data['appliedAt']?.toDate(),
      matchScore: data['matchScore'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'jobId': jobId,
      'freelancerId': freelancerId,
      'coverLetter': coverLetter,
      'proposedRate': proposedRate,
      'status': status,
      'appliedAt': appliedAt ?? FieldValue.serverTimestamp(),
      'matchScore': matchScore,
    };
  }
}