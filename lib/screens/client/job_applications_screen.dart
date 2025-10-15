// lib/screens/client/job_applications_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/user_model.dart';

class JobApplicationsScreen extends StatefulWidget {
  final JobModel job;
  final String jobId;
  final String jobTitle;

  const JobApplicationsScreen({
    super.key,
    required this.job,
    required this.jobId,
    required this.jobTitle,
  });

  @override
  State<JobApplicationsScreen> createState() => _JobApplicationsScreenState();
}

class _JobApplicationsScreenState extends State<JobApplicationsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String get validJobId {
    if (widget.jobId.isNotEmpty) return widget.jobId;
    if (widget.job.id != null && widget.job.id!.isNotEmpty) {
      return widget.job.id!;
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    if (validJobId.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error'), backgroundColor: Colors.red),
        body: const Center(child: Text('Job ID is missing')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.jobTitle),
        backgroundColor: Colors.blue,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(icon: Icon(Icons.auto_awesome), text: 'AI Best Match'),
            Tab(icon: Icon(Icons.inbox), text: 'All Applications'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          AIBestMatchTab(jobId: validJobId, job: widget.job),
          AllApplicationsTab(jobId: validJobId),
        ],
      ),
    );
  }
}

// TAB 1: AI BEST MATCH - Intelligent Ranking Beyond Keywords
class AIBestMatchTab extends StatelessWidget {
  final String jobId;
  final JobModel job;

  const AIBestMatchTab({
    super.key,
    required this.jobId,
    required this.job,
  });

  // ADVANCED AI SCORING ALGORITHM
  Future<double> calculateFreelancerRating(String freelancerId) async {
    try {
      // Get all applications by this freelancer
      final allApps = await FirebaseFirestore.instance
          .collectionGroup('applications')
          .where('freelancerId', isEqualTo: freelancerId)
          .get();

      if (allApps.docs.isEmpty) return 0;

      int totalApps = allApps.docs.length;
      int acceptedApps = allApps.docs.where((doc) {
        final data = doc.data();
        return data['status'] == 'accepted';
      }).length;

      // Success rate (0-100)
      double successRate = totalApps > 0 ? (acceptedApps / totalApps * 100) : 0;

      return successRate;
    } catch (e) {
      return 0;
    }
  }

  // INTELLIGENT SKILL MATCHING (Not just keyword)
  Map<String, dynamic> intelligentSkillMatch(List<String> jobSkills, List<String> freelancerSkills) {
    if (jobSkills.isEmpty || freelancerSkills.isEmpty) {
      return {'score': 0.0, 'matched': [], 'related': [], 'missing': jobSkills};
    }

    final jobSkillsLower = jobSkills.map((s) => s.toLowerCase()).toList();
    final freelancerSkillsLower = freelancerSkills.map((s) => s.toLowerCase()).toList();

    List<String> exactMatches = [];
    List<String> relatedMatches = [];
    List<String> missing = [];

    // Skill relationship map (related technologies)
    final Map<String, List<String>> skillRelations = {
      'flutter': ['dart', 'firebase', 'android', 'ios', 'mobile'],
      'dart': ['flutter', 'mobile'],
      'react': ['javascript', 'nodejs', 'frontend', 'web'],
      'javascript': ['react', 'nodejs', 'vue', 'angular', 'web', 'frontend'],
      'nodejs': ['javascript', 'express', 'mongodb', 'backend'],
      'python': ['django', 'flask', 'fastapi', 'machine learning', 'ai'],
      'django': ['python', 'backend', 'web'],
      'firebase': ['flutter', 'nosql', 'backend', 'cloud'],
      'mongodb': ['nosql', 'nodejs', 'database', 'backend'],
      'mysql': ['sql', 'database', 'backend'],
      'postgresql': ['sql', 'database', 'backend'],
      'aws': ['cloud', 'devops', 'backend'],
      'docker': ['devops', 'kubernetes', 'cloud'],
      'git': ['github', 'version control', 'devops'],
    };

    for (String jobSkill in jobSkillsLower) {
      bool foundExact = false;
      bool foundRelated = false;

      // Check exact match
      for (String freSkill in freelancerSkillsLower) {
        if (jobSkill == freSkill || jobSkill.contains(freSkill) || freSkill.contains(jobSkill)) {
          exactMatches.add(jobSkill);
          foundExact = true;
          break;
        }
      }

      // Check related skills if no exact match
      if (!foundExact) {
        final relatedSkills = skillRelations[jobSkill] ?? [];
        for (String freSkill in freelancerSkillsLower) {
          if (relatedSkills.contains(freSkill) ||
              skillRelations[freSkill]?.contains(jobSkill) == true) {
            relatedMatches.add(jobSkill);
            foundRelated = true;
            break;
          }
        }
      }

      if (!foundExact && !foundRelated) {
        missing.add(jobSkill);
      }
    }

    // Scoring: Exact match = 100%, Related = 60%, Missing = 0%
    double score = 0;
    if (jobSkillsLower.isNotEmpty) {
      double exactScore = (exactMatches.length / jobSkillsLower.length) * 100;
      double relatedScore = (relatedMatches.length / jobSkillsLower.length) * 60;
      score = exactScore + relatedScore;
      score = score.clamp(0, 100); // Cap at 100
    }

    return {
      'score': score,
      'matched': exactMatches,
      'related': relatedMatches,
      'missing': missing,
    };
  }

  // PROFILE QUALITY SCORE
  double calculateProfileQuality(Map<String, dynamic> freelancerData) {
    double score = 0;

    // Bio quality (0-25)
    final bio = freelancerData['bio'] as String?;
    if (bio != null) {
      if (bio.length >= 100) score += 25;
      else if (bio.length >= 50) score += 15;
      else if (bio.isNotEmpty) score += 10;
    }

    // Skills count (0-25)
    final skills = List<String>.from(freelancerData['skills'] ?? []);
    if (skills.length >= 10) score += 25;
    else if (skills.length >= 5) score += 15;
    else if (skills.isNotEmpty) score += 10;

    // Profile image (0-15)
    if (freelancerData['profileImage'] != null) score += 15;

    // Location (0-10)
    if (freelancerData['location'] != null) score += 10;

    // Hourly rate set (0-10)
    if (freelancerData['hourlyRate'] != null && freelancerData['hourlyRate'] > 0) {
      score += 10;
    }

    // Profile completeness (0-15)
    if (freelancerData['profileComplete'] == true) score += 15;

    return score; // Max 100
  }

  // RATE COMPETITIVENESS SCORE
  double calculateRateScore(double proposedRate, double? freelancerRate, double jobBudget) {
    if (proposedRate <= 0) return 0;

    // Compare with job budget
    double budgetRatio = proposedRate / jobBudget;

    if (budgetRatio <= 0.7) return 100; // Great deal - 30% under budget
    if (budgetRatio <= 0.85) return 85; // Good deal - 15% under budget
    if (budgetRatio <= 1.0) return 70; // Within budget
    if (budgetRatio <= 1.15) return 50; // Slightly over budget
    if (budgetRatio <= 1.3) return 30; // Moderately over budget
    return 10; // Too expensive
  }

  // FINAL AI SCORE CALCULATION
  Future<Map<String, dynamic>> calculateAIScore(
      Map<String, dynamic> application,
      Map<String, dynamic> freelancerData,
      ) async {
    final freelancerSkills = List<String>.from(application['freelancerSkills'] ?? []);
    final proposedRate = (application['proposedRate'] ?? 0).toDouble();
    final freelancerId = application['freelancerId'] as String;

    // 1. Skill Match Score (40% weight)
    final skillAnalysis = intelligentSkillMatch(job.requiredSkills, freelancerSkills);
    final skillScore = skillAnalysis['score'] as double;

    // 2. Experience/Success Rate (25% weight)
    final successRate = await calculateFreelancerRating(freelancerId);
    final experienceScore = successRate;

    // 3. Profile Quality (20% weight)
    final profileScore = calculateProfileQuality(freelancerData);

    // 4. Rate Competitiveness (15% weight)
    final rateScore = calculateRateScore(
      proposedRate,
      freelancerData['hourlyRate']?.toDouble(),
      job.budget,
    );

    // Weighted Final Score
    final finalScore = (
        (skillScore * 0.40) +
            (experienceScore * 0.25) +
            (profileScore * 0.20) +
            (rateScore * 0.15)
    ).clamp(0, 100);

    return {
      'finalScore': finalScore,
      'skillScore': skillScore,
      'experienceScore': experienceScore,
      'profileScore': profileScore,
      'rateScore': rateScore,
      'skillAnalysis': skillAnalysis,
      'successRate': successRate,
    };
  }

  Future<List<Map<String, dynamic>>> _rankApplications(List<QueryDocumentSnapshot> applications) async {
    List<Map<String, dynamic>> rankedApps = [];

    for (var appDoc in applications) {
      final appData = appDoc.data() as Map<String, dynamic>;
      final freelancerId = appData['freelancerId'] as String;

      // Fetch freelancer full profile
      final freelancerDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(freelancerId)
          .get();

      if (!freelancerDoc.exists) continue;

      final freelancerData = freelancerDoc.data()!;

      // Calculate AI score
      final scores = await calculateAIScore(appData, freelancerData);

      rankedApps.add({
        'applicationId': appDoc.id,
        'application': appData,
        'freelancerData': freelancerData,
        ...scores,
      });
    }

    // Sort by final AI score (highest first)
    rankedApps.sort((a, b) =>
        (b['finalScore'] as double).compareTo(a['finalScore'] as double)
    );

    return rankedApps;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('jobs')
          .doc(jobId)
          .collection('applications')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final applications = snapshot.data?.docs ?? [];

        if (applications.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No applications yet',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  'Freelancers will appear here when they apply',
                  style: TextStyle(color: Colors.grey[500]),
                ),
              ],
            ),
          );
        }

        return FutureBuilder<List<Map<String, dynamic>>>(
          future: _rankApplications(applications),
          builder: (context, rankSnapshot) {
            if (rankSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('AI is analyzing applications...'),
                  ],
                ),
              );
            }

            if (rankSnapshot.hasError || !rankSnapshot.hasData) {
              return Center(child: Text('Error: ${rankSnapshot.error}'));
            }

            final rankedApps = rankSnapshot.data!;

            return Column(
              children: [
                // AI Analysis Header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue.shade700, Colors.purple.shade600],
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.psychology, color: Colors.white, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'AI Smart Ranking',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Analyzed ${rankedApps.length} applications',
                              style: const TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Ranked Applications List
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: rankedApps.length,
                    itemBuilder: (context, index) {
                      final rankedApp = rankedApps[index];
                      return AIRankedApplicationCard(
                        rankedData: rankedApp,
                        jobId: jobId,
                        rank: index + 1,
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

// TAB 2: All Applications (Simple List)
class AllApplicationsTab extends StatelessWidget {
  final String jobId;

  const AllApplicationsTab({super.key, required this.jobId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('jobs')
          .doc(jobId)
          .collection('applications')
          .orderBy('appliedAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final applications = snapshot.data?.docs ?? [];

        if (applications.isEmpty) {
          return const Center(child: Text('No applications'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: applications.length,
          itemBuilder: (context, index) {
            final app = applications[index].data() as Map<String, dynamic>;
            return SimpleApplicationCard(
              application: app,
              applicationId: applications[index].id,
              jobId: jobId,
            );
          },
        );
      },
    );
  }
}

// AI RANKED APPLICATION CARD (Detailed with scores)
class AIRankedApplicationCard extends StatelessWidget {
  final Map<String, dynamic> rankedData;
  final String jobId;
  final int rank;

  const AIRankedApplicationCard({
    super.key,
    required this.rankedData,
    required this.jobId,
    required this.rank,
  });

  @override
  Widget build(BuildContext context) {
    final app = rankedData['application'] as Map<String, dynamic>;
    final freelancer = rankedData['freelancerData'] as Map<String, dynamic>;
    final finalScore = (rankedData['finalScore'] as double).toInt();
    final skillScore = (rankedData['skillScore'] as double).toInt();
    final experienceScore = (rankedData['experienceScore'] as double).toInt();
    final profileScore = (rankedData['profileScore'] as double).toInt();
    final rateScore = (rankedData['rateScore'] as double).toInt();
    final skillAnalysis = rankedData['skillAnalysis'] as Map<String, dynamic>;

    final matched = List<String>.from(skillAnalysis['matched'] ?? []);
    final related = List<String>.from(skillAnalysis['related'] ?? []);
    final missing = List<String>.from(skillAnalysis['missing'] ?? []);

    Color getRankColor() {
      if (rank == 1) return Colors.amber;
      if (rank == 2) return Colors.grey.shade400;
      if (rank == 3) return Colors.brown.shade300;
      return Colors.blue;
    }

    String getRankIcon() {
      if (rank == 1) return '🥇';
      if (rank == 2) return '🥈';
      if (rank == 3) return '🥉';
      return '#$rank';
    }

    Color getScoreColor(int score) {
      if (score >= 80) return Colors.green;
      if (score >= 60) return Colors.orange;
      return Colors.red;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: rank <= 3 ? 4 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: rank <= 3 ? BorderSide(color: getRankColor(), width: 2) : BorderSide.none,
      ),
      child: Column(
        children: [
          // Header with Rank
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: getRankColor().withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: getRankColor(),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      getRankIcon(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        freelancer['name'] ?? 'Unknown',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: getScoreColor(finalScore),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'AI Score: $finalScore%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: app['status'] == 'accepted'
                        ? Colors.green.withOpacity(0.2)
                        : app['status'] == 'rejected'
                        ? Colors.red.withOpacity(0.2)
                        : Colors.orange.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    (app['status'] ?? 'pending').toUpperCase(),
                    style: TextStyle(
                      color: app['status'] == 'accepted'
                          ? Colors.green
                          : app['status'] == 'rejected'
                          ? Colors.red
                          : Colors.orange,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Score Breakdown
                const Text(
                  'AI Analysis Breakdown:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                _buildScoreBar('Skills Match', skillScore),
                _buildScoreBar('Experience', experienceScore),
                _buildScoreBar('Profile Quality', profileScore),
                _buildScoreBar('Rate Value', rateScore),

                const Divider(height: 32),

                // Skill Analysis
                const Text(
                  'Skill Match Analysis:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 8),

                if (matched.isNotEmpty) ...[
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: matched.map((skill) {
                      return Chip(
                        avatar: const Icon(Icons.check_circle, color: Colors.green, size: 16),
                        label: Text(skill, style: const TextStyle(fontSize: 11)),
                        backgroundColor: Colors.green.withOpacity(0.1),
                        padding: EdgeInsets.zero,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                ],

                if (related.isNotEmpty) ...[
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: related.map((skill) {
                      return Chip(
                        avatar: const Icon(Icons.change_circle, color: Colors.orange, size: 16),
                        label: Text(skill, style: const TextStyle(fontSize: 11)),
                        backgroundColor: Colors.orange.withOpacity(0.1),
                        padding: EdgeInsets.zero,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                ],

                if (missing.isNotEmpty) ...[
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: missing.map((skill) {
                      return Chip(
                        avatar: const Icon(Icons.cancel, color: Colors.red, size: 16),
                        label: Text(skill, style: const TextStyle(fontSize: 11)),
                        backgroundColor: Colors.red.withOpacity(0.1),
                        padding: EdgeInsets.zero,
                      );
                    }).toList(),
                  ),
                ],

                const Divider(height: 32),

                // Proposed Rate
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Proposed Rate:', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(
                      '₹${app['proposedRate']}/hr',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Cover Letter
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: const Text('Cover Letter', style: TextStyle(fontWeight: FontWeight.bold)),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(app['coverLetter'] ?? 'No cover letter provided'),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Action Buttons
                if (app['status'] == 'pending')
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _updateStatus(context, 'accepted'),
                          icon: const Icon(Icons.check, size: 18),
                          label: const Text('Accept'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _updateStatus(context, 'rejected'),
                          icon: const Icon(Icons.close, size: 18),
                          label: const Text('Reject'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreBar(String label, int score) {
    Color color = score >= 80 ? Colors.green : score >= 60 ? Colors.orange : Colors.red;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 12)),
              Text('$score%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: score / 100,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _updateStatus(BuildContext context, String status) async {
    try {
      await FirebaseFirestore.instance
          .collection('jobs')
          .doc(jobId)
          .collection('applications')
          .doc(rankedData['applicationId'])
          .update({'status': status});

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Application $status!'),
            backgroundColor: status == 'accepted' ? Colors.green : Colors.red,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
}

// SIMPLE APPLICATION CARD (for "All Applications" tab)
class SimpleApplicationCard extends StatelessWidget {
  final Map<String, dynamic> application;
  final String applicationId;
  final String jobId;

  const SimpleApplicationCard({
    super.key,
    required this.application,
    required this.applicationId,
    required this.jobId,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(application['freelancerName']?[0] ?? '?'),
        ),
        title: Text(application['freelancerName'] ?? 'Unknown'),
        subtitle: Text('₹${application['proposedRate']}/hr'),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: application['status'] == 'accepted'
                ? Colors.green.withOpacity(0.2)
                : application['status'] == 'rejected'
                ? Colors.red.withOpacity(0.2)
                : Colors.orange.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            (application['status'] ?? 'pending').toUpperCase(),
            style: TextStyle(
              color: application['status'] == 'accepted'
                  ? Colors.green
                  : application['status'] == 'rejected'
                  ? Colors.red
                  : Colors.orange,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}