import 'package:flutter/material.dart';

class SafetyResourcesScreen extends StatelessWidget {
  const SafetyResourcesScreen({super.key});

  static const teal = Color(0xFF176B67);
  static const deepTeal = Color(0xFF104C49);
  static const ink = Color(0xFF183B39);
  static const background = Color(0xFFF4F8F7);

  void showGuide(BuildContext context, String title, String content) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SafeArea(
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.78,
          ),
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCE6E3),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                title,
                style: const TextStyle(
                  color: ink,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 15),
              Flexible(
                child: SingleChildScrollView(
                  child: Text(
                    content,
                    style: const TextStyle(
                      color: Color(0xFF526763),
                      height: 1.7,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: teal,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget resourceCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required String content,
    required Color tint,
    required Color iconColor,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => showGuide(context, title, content),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE7EEEC)),
          ),
          child: Row(
            children: [
              Container(
                height: 49,
                width: 49,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.blueGrey,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Color(0xFF91A29F),
                size: 15,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: ink,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(
            color: Colors.blueGrey,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget safetyNotice() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6E8),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFF2E4C9)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: Color(0xFFB7791F),
            size: 20,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Your safety comes first. Only use these resources if it is '
              'safe to do so. If you may be in immediate danger, consider '
              'moving to a safer place and contacting trusted local '
              'emergency support when it is safe.',
              style: TextStyle(
                color: Color(0xFF785A2C),
                fontSize: 12,
                height: 1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: ink,
        elevation: 0,
        title: const Text(
          'Safety resources',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final horizontalPadding = constraints.maxWidth > 800 ? 32.0 : 18.0;

          return ListView(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              12,
              horizontalPadding,
              30,
            ),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 950),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(23),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [teal, deepTeal],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(23),
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              right: -15,
                              top: -18,
                              child: Icon(
                                Icons.shield_moon_outlined,
                                size: 135,
                                color: Colors.white.withValues(alpha: 0.08),
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.favorite_outline_rounded,
                                  color: Color(0xFFBDE5D9),
                                  size: 28,
                                ),
                                const SizedBox(height: 18),
                                const Text(
                                  'Your safety matters.',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 25,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 9),
                                Text(
                                  'Explore practical information at your own '
                                  'pace. You decide what feels right and '
                                  'what steps to take.',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.85),
                                    height: 1.6,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 17),
                                const Row(
                                  children: [
                                    Icon(
                                      Icons.lock_outline,
                                      color: Color(0xFFBDE5D9),
                                      size: 16,
                                    ),
                                    SizedBox(width: 7),
                                    Text(
                                      'You are in control',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      safetyNotice(),
                      const SizedBox(height: 27),
                      sectionTitle(
                        'Explore safety guidance',
                        'Open a topic to read practical suggestions.',
                      ),
                      const SizedBox(height: 14),
                      resourceCard(
                        context: context,
                        icon: Icons.map_outlined,
                        title: 'Personal safety planning',
                        subtitle:
                            'Think through safer places and trusted contacts.',
                        tint: const Color(0xFFE6F3F1),
                        iconColor: teal,
                        content: '''
A personal safety plan is a set of options you can consider based on your own circumstances. You do not need to do everything at once.

• Think about places where you may feel safer.
• Consider one or more people you trust and how you could contact them.
• If possible, agree on a simple code word with someone you trust.
• Consider how you might leave a situation if you need to.
• Keep important items accessible only if doing so is safe.
• Review your plan when your circumstances change.

Choose only the steps that are practical and safe for you. A trusted local support worker may help you think through options.
''',
                      ),
                      const SizedBox(height: 12),
                      resourceCard(
                        context: context,
                        icon: Icons.devices_outlined,
                        title: 'Digital privacy',
                        subtitle:
                            'Understand device, account, and browsing privacy.',
                        tint: const Color(0xFFEAF0FB),
                        iconColor: const Color(0xFF4776B8),
                        content: '''
Someone with access to your device or accounts may be able to see some of your activity.

• If possible, use a device and account that another person cannot access.
• Be aware that notifications, shared accounts, and synced browser history may reveal activity.
• Review who can access your location through device and account settings, if it is safe.
• Use a password or screen lock that others cannot easily guess, if changing it will not increase risk.
• Be careful with shared devices and saved passwords.

Private browsing does not make activity completely invisible. It may not hide activity from device monitoring, network providers, or other forms of access.

If changing settings could alert someone or increase danger, consider getting help from a trusted specialist first.
''',
                      ),
                      const SizedBox(height: 12),
                      resourceCard(
                        context: context,
                        icon: Icons.people_alt_outlined,
                        title: 'Trusted support network',
                        subtitle:
                            'Consider who you may feel comfortable reaching out to.',
                        tint: const Color(0xFFFFF2E3),
                        iconColor: const Color(0xFFB7791F),
                        content: '''
You deserve to be listened to and treated with respect.

You might consider:
• A trusted friend, relative, or neighbour.
• A qualified health or psychosocial support worker.
• A local organization that provides protection or legal support.
• A community worker you feel comfortable speaking with.

You can decide what to share and when. You may ask about confidentiality before discussing personal details.

If one person or service cannot help, another trusted service may be able to offer different options.
''',
                      ),
                      const SizedBox(height: 12),
                      resourceCard(
                        context: context,
                        icon: Icons.health_and_safety_outlined,
                        title: 'Health and wellbeing',
                        subtitle:
                            'Consider physical and emotional support options.',
                        tint: const Color(0xFFE9F4EA),
                        iconColor: const Color(0xFF39845A),
                        content: '''
Your physical and emotional wellbeing both matter.

• Consider seeking care from a qualified health professional when you need it.
• You can ask what a service will record and who may access that information.
• If you feel overwhelmed, consider speaking with someone you trust or a qualified psychosocial support worker.
• You can ask for an explanation of available options before deciding what care to receive.

You have the right to ask questions and make informed choices about your care.
''',
                      ),
                      const SizedBox(height: 12),
                      resourceCard(
                        context: context,
                        icon: Icons.balance_outlined,
                        title: 'Understanding support options',
                        subtitle:
                            'Learn about legal, protection, and referral support.',
                        tint: const Color(0xFFF0EAF8),
                        iconColor: const Color(0xFF8061A8),
                        content: '''
Depending on your location, different organizations may offer legal information, protection support, shelter referrals, or other services.

Before sharing personal information, you can ask:
• What support can you provide?
• Is there a cost?
• What information do you need from me?
• How will my information be kept?
• Are there limits to confidentiality?

You can ask for information without committing to a particular service.
''',
                      ),
                      const SizedBox(height: 26),
                      Container(
                        padding: const EdgeInsets.all(17),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(17),
                          border: Border.all(color: const Color(0xFFE7EEEC)),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.volunteer_activism_outlined,
                              color: teal,
                              size: 25,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'You are not alone',
                                    style: TextStyle(
                                      color: ink,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    'Support should respect your choices, '
                                    'dignity, and pace. You are not required '
                                    'to follow any suggestion that does not '
                                    'feel safe for you.',
                                    style: TextStyle(
                                      color: Colors.blueGrey,
                                      fontSize: 12,
                                      height: 1.6,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Center(
                        child: Text(
                          'SAFE-LINK • Confidentiality and dignity matter',
                          style: TextStyle(
                            color: Color(0xFF91A29F),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
