// lib/screens/freelancer/skill_gap_analysis_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SkillGapAnalysisScreen extends StatelessWidget {
  const SkillGapAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Skill Gap Analysis'),
        backgroundColor: Colors.purple,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _analyzeSkillGap(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Analyzing market demand...'),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData) {
            return const Center(child: Text('No data available'));
          }

          final analysis = snapshot.data!;
          final mySkills = List<String>.from(analysis['mySkills'] ?? []);
          final demandSkills = analysis['demandSkills'] as Map<String, int>;
          final missingSkills = analysis['missingSkills'] as Map<String, dynamic>;
          final matchedJobs = analysis['matchedJobs'] as int;
          final totalJobs = analysis['totalJobs'] as int;
          final marketScore = analysis['marketScore'] as double;

          return SingleChildScrollView(
            child: Column(
              children: [
                // Market Score Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.purple.shade700, Colors.blue.shade600],
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Your Market Score',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${marketScore.toInt()}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _getMarketScoreLabel(marketScore),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildQuickStat(
                            icon: Icons.work,
                            value: '$matchedJobs/$totalJobs',
                            label: 'Jobs Match',
                          ),
                          const SizedBox(width: 32),
                          _buildQuickStat(
                            icon: Icons.verified,
                            value: '${mySkills.length}',
                            label: 'Your Skills',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Your Current Skills
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green),
                          const SizedBox(width: 8),
                          const Text(
                            'Your Skills',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: mySkills.map((skill) {
                          return Chip(
                            avatar: const Icon(Icons.star, color: Colors.green, size: 16),
                            label: Text(skill),
                            backgroundColor: Colors.green.withOpacity(0.2),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),

                // Top Missing Skills (High Demand)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.trending_up, color: Colors.orange),
                          const SizedBox(width: 8),
                          const Text(
                            'Skills in High Demand',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Learn these to unlock more job opportunities',
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                      const SizedBox(height: 16),
                      ...missingSkills.entries.map((entry) {
                        final skill = entry.key;
                        final data = entry.value as Map<String, dynamic>;
                        final demand = data['demand'] as int;
                        final relatedTo = List<String>.from(data['relatedTo'] ?? []);
                        final impact = data['impact'] as String;

                        return _buildMissingSkillCard(
                          skill: skill,
                          demand: demand,
                          totalJobs: totalJobs,
                          relatedTo: relatedTo,
                          impact: impact,
                        );
                      }).toList(),
                    ],
                  ),
                ),

                // Skill Recommendations by Category
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.lightbulb, color: Colors.blue),
                          const SizedBox(width: 8),
                          const Text(
                            'Learning Path Suggestions',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildLearningPathCard(
                        category: 'Frontend Development',
                        skills: _getCategorySkills(missingSkills, ['react', 'vue', 'angular', 'html', 'css', 'javascript']),
                        icon: Icons.web,
                        color: Colors.blue,
                      ),
                      _buildLearningPathCard(
                        category: 'Backend Development',
                        skills: _getCategorySkills(missingSkills, ['nodejs', 'python', 'django', 'express', 'fastapi', 'java']),
                        icon: Icons.storage,
                        color: Colors.green,
                      ),
                      _buildLearningPathCard(
                        category: 'Mobile Development',
                        skills: _getCategorySkills(missingSkills, ['flutter', 'react native', 'android', 'ios', 'kotlin', 'swift']),
                        icon: Icons.phone_android,
                        color: Colors.orange,
                      ),
                      _buildLearningPathCard(
                        category: 'Database & Cloud',
                        skills: _getCategorySkills(missingSkills, ['mongodb', 'postgresql', 'mysql', 'firebase', 'aws', 'docker']),
                        icon: Icons.cloud,
                        color: Colors.purple,
                      ),
                    ],
                  ),
                ),

                // Action Button
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _navigateToProfileEdit(context),
                      icon: const Icon(Icons.edit),
                      label: const Text('Update My Skills'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(16),
                        textStyle: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuickStat({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildMissingSkillCard({
    required String skill,
    required int demand,
    required int totalJobs,
    required List<String> relatedTo,
    required String impact,
  }) {
    final percentage = totalJobs > 0 ? ((demand / totalJobs) * 100).toInt() : 0;

    Color impactColor;
    IconData impactIcon;
    switch (impact) {
      case 'high':
        impactColor = Colors.red;
        impactIcon = Icons.trending_up;
        break;
      case 'medium':
        impactColor = Colors.orange;
        impactIcon = Icons.show_chart;
        break;
      default:
        impactColor = Colors.blue;
        impactIcon = Icons.arrow_upward;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    skill.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: impactColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(impactIcon, size: 14, color: impactColor),
                      const SizedBox(width: 4),
                      Text(
                        '${impact.toUpperCase()} IMPACT',
                        style: TextStyle(
                          color: impactColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.work_outline, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  '$demand jobs need this skill ($percentage% of all jobs)',
                  style: TextStyle(color: Colors.grey[700], fontSize: 13),
                ),
              ],
            ),
            if (relatedTo.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.link, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Complements: ${relatedTo.join(", ")}',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: percentage / 100,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(impactColor),
              minHeight: 6,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLearningPathCard({
    required String category,
    required List<String> skills,
    required IconData icon,
    required Color color,
  }) {
    if (skills.isEmpty) return const SizedBox.shrink();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: Icon(icon, color: color),
        title: Text(
          category,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${skills.length} skills to learn'),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: skills.map((skill) {
                return Chip(
                  label: Text(skill, style: const TextStyle(fontSize: 12)),
                  backgroundColor: color.withOpacity(0.1),
                  avatar: Icon(Icons.school, color: color, size: 16),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  List<String> _getCategorySkills(Map<String, dynamic> missingSkills, List<String> categoryKeywords) {
    List<String> result = [];
    for (var entry in missingSkills.entries) {
      final skillLower = entry.key.toLowerCase();
      if (categoryKeywords.any((keyword) => skillLower.contains(keyword))) {
        result.add(entry.key);
      }
    }
    return result;
  }

  String _getMarketScoreLabel(double score) {
    if (score >= 80) return '🔥 Highly Competitive';
    if (score >= 60) return '✨ Good Market Position';
    if (score >= 40) return '📈 Room for Growth';
    return '🎯 Start Building Your Profile';
  }

  Future<Map<String, dynamic>> _analyzeSkillGap(String userId) async {
    try {
      // 1. Get freelancer's current skills
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();

      if (!userDoc.exists) {
        return {'error': 'User not found'};
      }

      final userData = userDoc.data()!;
      final mySkills = List<String>.from(userData['skills'] ?? []);
      final mySkillsLower = mySkills.map((s) => s.toLowerCase()).toSet();

      // 2. Get all available jobs
      final jobsSnapshot = await FirebaseFirestore.instance
          .collection('jobs')
          .where('status', isEqualTo: 'open')
          .get();

      // 3. Analyze skill demand
      Map<String, int> skillDemand = {};
      int totalJobs = jobsSnapshot.docs.length;
      int matchedJobs = 0;

      for (var jobDoc in jobsSnapshot.docs) {
        final jobData = jobDoc.data();
        final requiredSkills = List<String>.from(jobData['requiredSkills'] ?? []);

        bool hasAnyMatch = false;
        for (var skill in requiredSkills) {
          final skillLower = skill.toLowerCase();
          skillDemand[skill] = (skillDemand[skill] ?? 0) + 1;

          if (mySkillsLower.contains(skillLower)) {
            hasAnyMatch = true;
          }
        }

        if (hasAnyMatch) matchedJobs++;
      }

      // 4. Find missing high-demand skills
      Map<String, dynamic> missingSkills = {};
      skillDemand.forEach((skill, demand) {
        if (!mySkillsLower.contains(skill.toLowerCase())) {
          String impact = 'low';
          if (demand >= totalJobs * 0.3) impact = 'high';
          else if (demand >= totalJobs * 0.15) impact = 'medium';

          // Find related skills from my profile
          List<String> relatedTo = [];
          for (var mySkill in mySkills) {
            if (_areSkillsRelated(skill, mySkill)) {
              relatedTo.add(mySkill);
            }
          }

          missingSkills[skill] = {
            'demand': demand,
            'impact': impact,
            'relatedTo': relatedTo,
          };
        }
      });

      // 5. Sort by demand and take top 10
      final sortedMissing = Map.fromEntries(
          missingSkills.entries.toList()
            ..sort((a, b) => (b.value['demand'] as int).compareTo(a.value['demand'] as int))
      );
      final topMissing = Map.fromEntries(sortedMissing.entries.take(10));

      // 6. Calculate market score
      double marketScore = 0;
      if (totalJobs > 0) {
        marketScore = (matchedJobs / totalJobs) * 100;
      }

      return {
        'mySkills': mySkills,
        'demandSkills': skillDemand,
        'missingSkills': topMissing,
        'matchedJobs': matchedJobs,
        'totalJobs': totalJobs,
        'marketScore': marketScore,
      };
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  bool _areSkillsRelated(String skill1, String skill2) {
    final relations = {
      'flutter': ['dart', 'firebase', 'mobile'],
      'react': ['javascript', 'frontend', 'web'],
      'nodejs': ['javascript', 'backend', 'express'],
      'python': ['django', 'flask', 'backend'],
      'mongodb': ['database', 'nosql', 'backend'],
      'aws': ['cloud', 'devops'],
    };

    final s1Lower = skill1.toLowerCase();
    final s2Lower = skill2.toLowerCase();

    return relations[s1Lower]?.contains(s2Lower) == true ||
        relations[s2Lower]?.contains(s1Lower) == true;
  }

  void _navigateToProfileEdit(BuildContext context) {
    Navigator.pop(context);
    // Navigate to profile edit screen
    // Navigator.pushNamed(context, '/profile-edit');
  }
}