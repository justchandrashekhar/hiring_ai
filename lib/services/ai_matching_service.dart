class AIMatchingService {
  // Calculate match score between freelancer skills and job requirements
  static int calculateMatchScore(
      List<String> freelancerSkills,
      List<String> requiredSkills,
      ) {
    if (requiredSkills.isEmpty) return 0;
    if (freelancerSkills.isEmpty) return 0;

    // Normalize skills to lowercase for comparison
    final normalizedFreelancerSkills =
    freelancerSkills.map((s) => s.toLowerCase().trim()).toSet();
    final normalizedRequiredSkills =
    requiredSkills.map((s) => s.toLowerCase().trim()).toList();

    int exactMatches = 0;
    int partialMatches = 0;

    for (String requiredSkill in normalizedRequiredSkills) {
      if (normalizedFreelancerSkills.contains(requiredSkill)) {
        exactMatches++;
      } else {
        // Check for partial matches (similar skills)
        for (String freelancerSkill in normalizedFreelancerSkills) {
          if (_isSimilarSkill(freelancerSkill, requiredSkill)) {
            partialMatches++;
            break;
          }
        }
      }
    }

    // Calculate score: exact matches worth 100%, partial matches worth 50%
    double score = ((exactMatches * 1.0) + (partialMatches * 0.5)) /
        normalizedRequiredSkills.length *
        100;

    return score.round().clamp(0, 100);
  }

  // Check if two skills are similar
  static bool _isSimilarSkill(String skill1, String skill2) {
    // Related skills mapping
    final relatedSkills = {
      'javascript': ['js', 'typescript', 'node', 'nodejs', 'react', 'vue', 'angular'],
      'python': ['django', 'flask', 'fastapi'],
      'java': ['spring', 'springboot', 'kotlin'],
      'react': ['reactjs', 'react.js', 'react native'],
      'angular': ['angularjs', 'angular.js'],
      'vue': ['vuejs', 'vue.js'],
      'node': ['nodejs', 'node.js', 'express', 'expressjs'],
      'css': ['scss', 'sass', 'less', 'tailwind', 'bootstrap'],
      'database': ['sql', 'mysql', 'postgresql', 'mongodb', 'nosql'],
      'mobile': ['android', 'ios', 'flutter', 'react native'],
      'cloud': ['aws', 'azure', 'gcp', 'google cloud'],
    };

    // Check if skills contain each other
    if (skill1.contains(skill2) || skill2.contains(skill1)) {
      return true;
    }

    // Check related skills
    for (var entry in relatedSkills.entries) {
      if ((skill1.contains(entry.key) || entry.value.any((s) => skill1.contains(s))) &&
          (skill2.contains(entry.key) || entry.value.any((s) => skill2.contains(s)))) {
        return true;
      }
    }

    return false;
  }

  // Analyze skill gaps
  static List<String> analyzeSkillGaps(
      List<String> freelancerSkills,
      List<String> requiredSkills,
      ) {
    final normalizedFreelancerSkills =
    freelancerSkills.map((s) => s.toLowerCase().trim()).toSet();
    final normalizedRequiredSkills =
    requiredSkills.map((s) => s.toLowerCase().trim()).toSet();

    final missingSkills = <String>[];

    for (String requiredSkill in normalizedRequiredSkills) {
      bool hasSkill = normalizedFreelancerSkills.contains(requiredSkill);
      bool hasSimilarSkill = false;

      if (!hasSkill) {
        for (String freelancerSkill in normalizedFreelancerSkills) {
          if (_isSimilarSkill(freelancerSkill, requiredSkill)) {
            hasSimilarSkill = true;
            break;
          }
        }
      }

      if (!hasSkill && !hasSimilarSkill) {
        missingSkills.add(requiredSkill);
      }
    }

    return missingSkills;
  }

  // Get recommended jobs based on skills
  static List<String> getJobRecommendations(
      List<String> freelancerSkills,
      ) {
    final normalizedSkills =
    freelancerSkills.map((s) => s.toLowerCase().trim()).toSet();

    final recommendations = <String>[];

    // Web Development
    if (normalizedSkills.any((s) =>
    s.contains('html') ||
        s.contains('css') ||
        s.contains('javascript') ||
        s.contains('react') ||
        s.contains('vue') ||
        s.contains('angular'))) {
      recommendations.add('Web Development');
      recommendations.add('Frontend Development');
    }

    // Backend Development
    if (normalizedSkills.any((s) =>
    s.contains('node') ||
        s.contains('python') ||
        s.contains('java') ||
        s.contains('php') ||
        s.contains('ruby'))) {
      recommendations.add('Backend Development');
      recommendations.add('API Development');
    }

    // Mobile Development
    if (normalizedSkills.any((s) =>
    s.contains('flutter') ||
        s.contains('react native') ||
        s.contains('android') ||
        s.contains('ios') ||
        s.contains('swift') ||
        s.contains('kotlin'))) {
      recommendations.add('Mobile App Development');
    }

    // Data Science
    if (normalizedSkills.any((s) =>
    s.contains('python') ||
        s.contains('machine learning') ||
        s.contains('data') ||
        s.contains('ai'))) {
      recommendations.add('Data Science');
      recommendations.add('Machine Learning');
    }

    // Design
    if (normalizedSkills.any((s) =>
    s.contains('ui') ||
        s.contains('ux') ||
        s.contains('figma') ||
        s.contains('photoshop') ||
        s.contains('design'))) {
      recommendations.add('UI/UX Design');
      recommendations.add('Graphic Design');
    }

    return recommendations.toSet().toList();
  }
}