import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../auth/domain/user_model.dart';
import '../domain/demo_story_model.dart';

class DemoDataSeeder {
  static const _uuid = Uuid();

  static Future<void> seedDemoStories() async {
    final box = await Hive.openBox<DemoStoryModel>('demoStoriesBox');
    if (box.isNotEmpty) return; // Already seeded

    final stories = [
      DemoStoryModel(
        id: _uuid.v4(),
        title: "The New Project Begins",
        projectName: "Green Valley Apartments – Block A",
        actors: [
          "Rakesh Kumar",
          "Sandeep Sharma",
          "Azeem",
          "Raghav",
          "Manjunath",
          "Ravi Prasad"
        ],
        roles: ["Admin", "Engineer", "Worker", "Worker", "Worker", "Client"],
        projectBudget: "₹4.2 Crores",
        dailyCosts: "₹19,091",
        storyBody: """
**Project**: Green Valley Apartments – Block A
**Total Budget**: ₹4.2 Crores
**Allocated Foundation Phase Budget**: ₹38 Lakhs
**Daily Worker Cost**: ₹2,000
**Engineer Daily Cost**: ₹2,066
**Material Usage Cost Today**: ₹12,025

**Story Summary**:
Admin creates project → assigns engineer → workers added → attendance via QR → daily work begins → materials used → progress uploaded → client reviews → PDF daily report generated.

Admin Rakesh Kumar initialized the Green Valley Apartments project. He assigned Engineer Sandeep Sharma to lead the Foundation Phase. Sandeep onboarded three workers: Azeem, Raghav, and Manjunath. 

At 8:00 AM, workers used the QR Check-in system. Work commenced on the foundation footing. By evening, 50 bags of cement and steel reinforcements were utilized. Sandeep uploaded the progress photos.

Client Ravi Prasad received a notification and reviewed the progress via the Client Dashboard. A PDF daily report was automatically generated and emailed to all stakeholders.
""",
        costTable: {
          "Labor": "₹2,000",
          "Materials": "₹12,025",
          "Machine": "₹3,000",
          "Engineer Cost": "₹2,066",
          "Total": "₹19,091",
        },
        clientRemarks: "Good start. Keep up the pace.",
        engineerNotes: "Foundation layout completed.",
        aiPredictions: "On track. Material usage within limits.",
        tags: ["demo", "story", "foundation"],
        createdAt: DateTime.now(),
      ),
      DemoStoryModel(
        id: _uuid.v4(),
        title: "The Worker Who Needs a Leave",
        projectName: "SkyLine Residency – Tower B",
        actors: ["Neha Verma", "Karthik", "Rakesh", "Sheela"],
        roles: ["Engineer", "Worker", "Admin", "Client"],
        projectBudget: "₹2.8 Crores",
        dailyCosts: "Impact: +₹800 loss",
        storyBody: """
**Project**: SkyLine Residency – Tower B
**Total Budget**: ₹2.8 Crores
**Plastering Phase Budget**: ₹24 Lakhs

**Costs**:
Worker Daily Wage: ₹700
Delay Cost: ₹1,500/day
Cost Impact of Leave: +₹800 loss

**Story Summary**:
Task assigned → worker falls sick → requests leave → engineer approves → project delayed → timeline updated → cost calculated → client notified.

Worker Karthik was assigned to the plastering unit. However, he fell sick and requested emergency leave via the Worker App. Engineer Neha Verma received the request and approved it, adjusting the timeline.

The project deadline shifted from 15 Feb to 16 Feb. The system calculated a delay cost of ₹1,500, offset by the saved daily wage of ₹700, resulting in a net loss of ₹800. Client Sheela was notified of the minor delay.
""",
        costTable: {
          "Worker Wage Saved": "-₹700",
          "Delay Cost": "+₹1,500",
          "Net Impact": "+₹800",
        },
        clientRemarks: "Hope he recovers soon. Manage timeline.",
        engineerNotes: "Rescheduled plastering for tomorrow.",
        aiPredictions: "Minor delay detected (1 day). Recoverable.",
        tags: ["demo", "story", "attendance"],
        createdAt: DateTime.now(),
      ),
      DemoStoryModel(
        id: _uuid.v4(),
        title: "The Day of Heavy Material Use",
        projectName: "Royal Crown Villas – Phase 1",
        actors: ["Arjun Reddy", "Faisal", "Priya", "Mr. Kapoor"],
        roles: ["Engineer", "Worker", "Admin", "Client"],
        projectBudget: "₹5.3 Crores",
        dailyCosts: "Weekly Extra Cost = ₹5,070",
        storyBody: """
**Project**: Royal Crown Villas – Phase 1
**Total Budget**: ₹5.3 Crores
**Concrete Phase Budget**: ₹55 Lakhs

**Costs**:
Cement Bags Used: 59 (Expected: 50)
Cement Overuse: 9 bags × ₹380 = ₹3,420 extra
Vibrator Machine Rent: ₹600
Worker Wage: ₹900/day
Weekly Extra Cost = ₹5,070

**Story Summary**:
Worker requests material → engineer approves → worker uploads progress → AI detects overuse → engineer logs reason → admin verifies → client notified with transparency.

During a heavy concrete pour day, Worker Faisal requested 50 bags of cement. As work progressed, an additional 9 bags were needed due to ground unevenness. Engineer Arjun Reddy approved the request.

The AI system flagged a material usage spike. Arjun logged the reason ("Uneven terrain requiring extra fill"). Admin Priya verified this against site photos. Client Mr. Kapoor viewed the transparency report and approved the extra cost.
""",
        costTable: {
          "Cement (Standard)": "50 bags",
          "Cement (Extra)": "9 bags @ ₹380",
          "Extra Cost": "₹3,420",
          "Total Overrun": "₹3,420",
        },
        clientRemarks: "Justified expense. Approved.",
        engineerNotes: "Ground leveling required extra concrete.",
        aiPredictions: "Material overuse alert. 18% deviation.",
        tags: ["demo", "story", "materials"],
        createdAt: DateTime.now(),
      ),
    ];

    for (var story in stories) {
      await box.put(story.id, story);
    }
  }

  static Future<void> seedDemoAccounts() async {
    final box = await Hive.openBox<UserModel>('usersBox');

    // Check if demo admin exists
    if (box.values.any((u) => u.email == 'rakesh.admin@demo.com')) return;

    final users = [
      // Admin
      UserModel(
          id: 101,
          name: 'Rakesh Kumar',
          email: 'rakesh.admin@demo.com',
          role: 'admin',
          password: 'password',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now()),

      // Engineers
      UserModel(
          id: 201,
          name: 'Sandeep Sharma',
          email: 'sandeep.engineer@demo.com',
          role: 'engineer',
          password: 'password',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now()),
      UserModel(
          id: 202,
          name: 'Neha Verma',
          email: 'neha.engineer@demo.com',
          role: 'engineer',
          password: 'password',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now()),
      UserModel(
          id: 203,
          name: 'Arjun Reddy',
          email: 'arjun.engineer@demo.com',
          role: 'engineer',
          password: 'password',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now()),

      // Workers
      UserModel(
          id: 301,
          name: 'Azeem',
          email: 'azeem.worker@demo.com',
          role: 'worker',
          password: 'password',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now()),
      UserModel(
          id: 302,
          name: 'Manjunath',
          email: 'manjunath.worker@demo.com',
          role: 'worker',
          password: 'password',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now()),
      UserModel(
          id: 303,
          name: 'Faisal',
          email: 'faisal.worker@demo.com',
          role: 'worker',
          password: 'password',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now()),
      UserModel(
          id: 304,
          name: 'Karthik',
          email: 'karthik.worker@demo.com',
          role: 'worker',
          password: 'password',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now()),

      // Clients
      UserModel(
          id: 401,
          name: 'Ravi Prasad',
          email: 'ravi.client@demo.com',
          role: 'client',
          password: 'password',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now()),
      UserModel(
          id: 402,
          name: 'Sheela',
          email: 'sheela.client@demo.com',
          role: 'client',
          password: 'password',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now()),
      UserModel(
          id: 403,
          name: 'Mr. Kapoor',
          email: 'kapoor.client@demo.com',
          role: 'client',
          password: 'password',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now()),
    ];

    for (var user in users) {
      await box.put(user.id, user);
    }
  }
}
