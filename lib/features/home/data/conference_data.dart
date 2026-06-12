/// Static data scraped from the AIMLSystems 2026 website.
class ConferenceData {
  static const String title = "The Sixth International Conference on AI-ML Systems";
  static const String dates = "6 - 9 OCTOBER 2026";
  static const String location = "Lake Como, Italy";
  static const String venue = "Politecnico di Milano Campus in Lecco";

  static const List<Map<String, String>> keynotes = [
    {
      "name": "Dr. Rajeev Rastogi",
      "role": "VP and Head of Research @ Amazon India",
      "bio": "Leads the development of advanced ML models and scalable AI systems powering Amazon's ecosystem.",
    },
    {
      "name": "Prof. Michele Magno",
      "role": "Professor & Head of Edge AI and Sensing Lab @ ETH Zurich",
      "bio": "Pioneering research in Edge AI, energy-efficient sensing, and smart systems.",
    }
  ];

  static const List<Map<String, String>> tracks = [
    {
      "title": "Scalable & Efficient AI-ML",
      "desc": "Agentic AI systems, AIOps efficiency, and distributed learning.",
    },
    {
      "title": "System Architectures",
      "desc": "Advanced hardware platforms ensuring cost, performance, and power efficiency.",
    },
    {
      "title": "Socio-Economic & Decision Systems",
      "desc": "Foundational models and workflows for decision making.",
    },
    {
      "title": "Domain-Specific Solutions",
      "desc": "AI methods for healthcare, education, finance and computer vision.",
    },
    {
      "title": "Safe & Responsible AI",
      "desc": "Rigorous verification, testing, and detection of out-of-distribution data.",
    }
  ];

  static const List<Map<String, String>> importantDates = [
    {"event": "Paper Submission Deadline", "date": "TBA (11:59 pm AoE)"},
    {"event": "Author Notification", "date": "TBA"},
    {"event": "Conference Begins", "date": "October 6, 2026"},
  ];

  static const Map<String, List<String>> organizingCommittee = {
    "General Co-Chairs": ["Giacomo Boracchi", "Rekha Singhal", "Debdoot Mukherjee"],
    "TPC Co-Chairs": ["Filippo Maria Bianchi", "Fazel Keshtkar", "Kalika Bali"],
  };
}
