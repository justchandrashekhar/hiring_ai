// lib/screens/freelancer/job_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';

class JobDetailScreen extends StatefulWidget {
  final JobModel job;

  const JobDetailScreen({super.key, required this.job});

  @override
  State<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends State<JobDetailScreen> {
  final _coverLetterController = TextEditingController();
  final _proposedRateController = TextEditingController();
  bool _isLoading = false;
  bool _hasApplied = false;
  int _matchScore = 0;
  List<String> _freelancerSkills = [];

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _checkIfApplied();
  }

  @override
  void dispose() {
    _coverLetterController.dispose();
    _proposedRateController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final userData = await authService.getUserData();

    if (userData != null && userData['skills'] != null) {
      setState(() {
        _freelancerSkills = List<String>.from(userData['skills']);
        _matchScore = _calculateMatchScore(_freelancerSkills, widget.job.requiredSkills);
      });
    }
  }

  int _calculateMatchScore(List<String> freelancerSkills, List<String> requiredSkills) {
    if (requiredSkills.isEmpty || freelancerSkills.isEmpty) return 0;

    final normalizedFreelancer = freelancerSkills.map((s) => s.toLowerCase().trim()).toSet();
    final normalizedRequired = requiredSkills.map((s) => s.toLowerCase().trim()).toList();

    int matches = 0;
    for (final required in normalizedRequired) {
      if (normalizedFreelancer.any((skill) =>
      skill == required || skill.contains(required) || required.contains(skill))) {
        matches++;
      }
    }

    return ((matches / normalizedRequired.length) * 100).round();
  }

  Future<void> _checkIfApplied() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final userId = authService.currentUser?.uid;

    if (userId == null) return;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('jobs')
          .doc(widget.job.id)
          .collection('applications')
          .where('freelancerId', isEqualTo: userId)
          .get();

      setState(() => _hasApplied = snapshot.docs.isNotEmpty);
    } catch (e) {
      print('Error checking application: $e');
    }
  }

  Future<void> _submitApplication() async {
    if (_coverLetterController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write a cover letter'), backgroundColor: Colors.red),
      );
      return;
    }

    if (_proposedRateController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your proposed rate'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final userData = await authService.getUserData();
      final userId = authService.currentUser!.uid;

      final applicationData = {
        'freelancerId': userId,
        'freelancerName': userData?['name'] ?? 'Unknown',
        'freelancerEmail': userData?['email'] ?? '',
        'freelancerSkills': _freelancerSkills,
        'jobId': widget.job.id,
        'jobTitle': widget.job.title,
        'coverLetter': _coverLetterController.text.trim(),
        'proposedRate': double.parse(_proposedRateController.text),
        'matchScore': _matchScore,
        'status': 'pending',
        'appliedAt': FieldValue.serverTimestamp(),
      };

      // Add to job's applications subcollection
      await FirebaseFirestore.instance
          .collection('jobs')
          .doc(widget.job.id)
          .collection('applications')
          .add(applicationData);

      if (mounted) {
        setState(() => _hasApplied = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Application submitted successfully!'), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Job Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Match Score Card
            if (_matchScore > 0)
              Card(
                color: _matchScore >= 80 ? Colors.green.shade50 : _matchScore >= 50 ? Colors.orange.shade50 : Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: _matchScore >= 80 ? Colors.green : _matchScore >= 50 ? Colors.orange : Colors.red,
                        child: Text('$_matchScore%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _matchScore >= 80 ? 'Excellent Match!' : _matchScore >= 50 ? 'Good Match' : 'Fair Match',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Text('Your skills match $_matchScore% of requirements', style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),

            // Job Title
            Text(widget.job.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),

            // Client Info
            Row(
              children: [
                Icon(Icons.person, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text('Posted by ${widget.job.clientName ?? "Unknown"}', style: TextStyle(color: Colors.grey.shade600)),
              ],
            ),
            const SizedBox(height: 16),

            // Budget
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(8)),
              child: Row(
                children: [
                  Icon(Icons.attach_money, color: Colors.green.shade700),
                  Text('\$${widget.job.budget.toStringAsFixed(0)}',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green.shade700)),
                  const SizedBox(width: 8),
                  Text(widget.job.budgetType == 'hourly' ? '/ hour' : 'Fixed', style: TextStyle(color: Colors.grey.shade700)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Description
            const Text('Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(widget.job.description, style: TextStyle(color: Colors.grey.shade700, height: 1.5)),
            const SizedBox(height: 24),

            // Required Skills
            const Text('Required Skills', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.job.requiredSkills.map((skill) {
                final hasSkill = _freelancerSkills.map((s) => s.toLowerCase()).contains(skill.toLowerCase());
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: hasSkill ? Colors.green.shade50 : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: hasSkill ? Colors.green : Colors.grey.shade300),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (hasSkill) Icon(Icons.check_circle, size: 16, color: Colors.green),
                      if (hasSkill) const SizedBox(width: 4),
                      Text(skill, style: TextStyle(color: hasSkill ? Colors.green.shade700 : Colors.grey.shade700)),
                    ],
                  ),
                );
              }).toList(),
            ),

            if (!_hasApplied) ...[
              const SizedBox(height: 32),
              const Text('Apply for this Job', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),

              // Cover Letter
              TextField(
                controller: _coverLetterController,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Cover Letter',
                  hintText: 'Tell the client why you\'re the best fit...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // Proposed Rate
              TextField(
                controller: _proposedRateController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: widget.job.budgetType == 'hourly' ? 'Proposed Hourly Rate (\$)' : 'Proposed Budget (\$)',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitApplication,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.blue,
                  ),
                  child: _isLoading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Submit Application', style: TextStyle(fontSize: 16, color: Colors.white)),
                ),
              ),
            ] else ...[
              const SizedBox(height: 32),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.blue.shade700),
                    const SizedBox(width: 12),
                    const Text('You have already applied to this job', style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}