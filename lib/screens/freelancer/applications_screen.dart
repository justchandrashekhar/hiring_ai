// lib/screens/freelancer/applications_screen.dart
// This shows the freelancer's submitted applications (not all jobs)

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ApplicationsScreen extends StatelessWidget {
  final String freelancerId;
  final String freelancerName;
  final List<String> freelancerSkills;

  const ApplicationsScreen({
    super.key,
    required this.freelancerId,
    required this.freelancerName,
    required this.freelancerSkills,
  });

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.schedule;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Applications'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Query all jobs to find applications
        stream: FirebaseFirestore.instance.collection('jobs').snapshots(),
        builder: (context, jobSnapshot) {
          if (jobSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!jobSnapshot.hasData || jobSnapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No jobs available'));
          }

          // Get all job IDs
          final jobDocs = jobSnapshot.data!.docs;

          return StreamBuilder<List<QuerySnapshot>>(
            // Fetch applications from each job
            stream: Stream.fromFuture(
              Future.wait(
                jobDocs.map((jobDoc) => FirebaseFirestore.instance
                    .collection('jobs')
                    .doc(jobDoc.id)
                    .collection('applications')
                    .where('freelancerId', isEqualTo: freelancerId)
                    .get()),
              ),
            ),
            builder: (context, appSnapshot) {
              if (appSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!appSnapshot.hasData) {
                return const Center(child: Text('No applications found'));
              }

              // Collect all applications
              final List<Map<String, dynamic>> allApplications = [];

              for (var i = 0; i < appSnapshot.data!.length; i++) {
                final applications = appSnapshot.data![i].docs;
                final jobDoc = jobDocs[i];
                final jobData = jobDoc.data() as Map<String, dynamic>;

                for (var appDoc in applications) {
                  final appData = appDoc.data() as Map<String, dynamic>;
                  allApplications.add({
                    'applicationId': appDoc.id,
                    'jobId': jobDoc.id,
                    'jobTitle': jobData['title'] ?? 'Untitled',
                    'jobBudget': jobData['budget'] ?? 0,
                    'clientName': jobData['clientName'] ?? 'Unknown',
                    ...appData,
                  });
                }
              }

              if (allApplications.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inbox_outlined, size: 80, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      const Text(
                        'No Applications Yet',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Start applying to jobs to see them here',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                );
              }

              // Sort by application date (newest first)
              allApplications.sort((a, b) {
                final aTime = a['appliedAt'] as Timestamp?;
                final bTime = b['appliedAt'] as Timestamp?;
                if (aTime == null || bTime == null) return 0;
                return bTime.compareTo(aTime);
              });

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: allApplications.length,
                itemBuilder: (context, index) {
                  final app = allApplications[index];
                  final status = app['status'] ?? 'pending';
                  final matchScore = app['matchScore'] ?? 0;
                  final jobTitle = app['jobTitle'] ?? 'Untitled';
                  final clientName = app['clientName'] ?? 'Unknown';
                  final proposedRate = app['proposedRate'] ?? 0.0;
                  final appliedAt = app['appliedAt'] as Timestamp?;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: _getStatusColor(status),
                        width: 2,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header with status
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  jobTitle,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(status).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: _getStatusColor(status),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _getStatusIcon(status),
                                      size: 16,
                                      color: _getStatusColor(status),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      status.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: _getStatusColor(status),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Client name
                          Row(
                            children: [
                              Icon(Icons.person, size: 16, color: Colors.grey.shade600),
                              const SizedBox(width: 4),
                              Text(
                                'Client: $clientName',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Match score and proposed rate
                          Row(
                            children: [
                              // Match Score
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: matchScore >= 80
                                        ? Colors.green.shade50
                                        : matchScore >= 50
                                        ? Colors.orange.shade50
                                        : Colors.red.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        '$matchScore%',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: matchScore >= 80
                                              ? Colors.green.shade700
                                              : matchScore >= 50
                                              ? Colors.orange.shade700
                                              : Colors.red.shade700,
                                        ),
                                      ),
                                      const Text(
                                        'Match',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),

                              // Proposed Rate
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        '\$${proposedRate.toStringAsFixed(0)}',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.blue.shade700,
                                        ),
                                      ),
                                      const Text(
                                        'Proposed',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Applied date
                          if (appliedAt != null)
                            Row(
                              children: [
                                Icon(Icons.schedule, size: 14, color: Colors.grey.shade600),
                                const SizedBox(width: 4),
                                Text(
                                  'Applied ${_formatDate(appliedAt.toDate())}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return '${difference.inMinutes} minutes ago';
      }
      return '${difference.inHours} hours ago';
    } else if (difference.inDays == 1) {
      return 'yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}