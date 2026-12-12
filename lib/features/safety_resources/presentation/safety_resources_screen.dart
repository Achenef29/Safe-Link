import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/status_colors.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../../shared/widgets/page_hero.dart';
import '../../../shared/widgets/section_header.dart';

class SafetyResourcesScreen extends StatelessWidget {
  const SafetyResourcesScreen({super.key});

  void showGuide(
    BuildContext context, {
    required String title,
    required String content,
    required IconData icon,
    required Color color,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);

        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.82,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(icon, color: color),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(title, style: theme.textTheme.titleLarge),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Flexible(
                    child: SingleChildScrollView(
                      child: _GuideBody(content),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      child: const Text('Close'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget resourceCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required String content,
    required Color color,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => showGuide(
            context,
            title: title,
            content: content,
            icon: icon,
            color: color,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(icon, color: color, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right_rounded,
                    color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Safety resources')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            const PageHero(
              title: 'Your safety matters.',
              subtitle: 'Explore practical information at your own pace. '
                  'You decide what feels right and what steps to take.',
              icon: Icons.favorite_outline_rounded,
            ),
            const SizedBox(height: 16),
            const InfoBanner(
              icon: Icons.info_outline_rounded,
              tone: BannerTone.warning,
              title: 'Your safety comes first',
              message: 'Only use these resources if it is safe to do so. If '
                  'you may be in immediate danger, consider moving to a '
                  'safer place and contacting trusted local emergency '
                  'support when it is safe.',
            ),
            const SizedBox(height: 24),
            const SectionHeader('Explore safety guidance'),
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(
                'Open a topic to read practical suggestions.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            resourceCard(
              context: context,
              icon: Icons.map_outlined,
              title: 'Personal safety planning',
              subtitle: 'Think through safer places and trusted contacts.',
              color: AppColors.teal,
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
            resourceCard(
              context: context,
              icon: Icons.devices_outlined,
              title: 'Digital privacy',
              subtitle: 'Understand device, account, and browsing privacy.',
              color: StatusColors.info,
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
            resourceCard(
              context: context,
              icon: Icons.people_alt_outlined,
              title: 'Trusted support network',
              subtitle: 'Consider who you may feel comfortable reaching out to.',
              color: StatusColors.warning,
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
            resourceCard(
              context: context,
              icon: Icons.health_and_safety_outlined,
              title: 'Health and wellbeing',
              subtitle: 'Consider physical and emotional support options.',
              color: StatusColors.success,
              content: '''
Your physical and emotional wellbeing both matter.

• Consider seeking care from a qualified health professional when you need it.
• You can ask what a service will record and who may access that information.
• If you feel overwhelmed, consider speaking with someone you trust or a qualified psychosocial support worker.
• You can ask for an explanation of available options before deciding what care to receive.

You have the right to ask questions and make informed choices about your care.
''',
            ),
            resourceCard(
              context: context,
              icon: Icons.balance_outlined,
              title: 'Understanding support options',
              subtitle: 'Learn about legal, protection, and referral support.',
              color: const Color(0xFF6B4E9B),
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
            const SizedBox(height: 12),
            const InfoBanner(
              icon: Icons.volunteer_activism_outlined,
              title: 'You are not alone',
              message: 'Support should respect your choices, dignity, and '
                  'pace. You are not required to follow any suggestion that '
                  'does not feel safe for you.',
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                'SAFE-LINK • Confidentiality and dignity matter',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Renders guide text: paragraphs, and lines starting with "•" as bullets.
class _GuideBody extends StatelessWidget {
  const _GuideBody(this.content);

  final String content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final style = theme.textTheme.bodyLarge?.copyWith(height: 1.6);
    final children = <Widget>[];

    for (final rawLine in content.trim().split('\n')) {
      final line = rawLine.trim();

      if (line.isEmpty) {
        children.add(const SizedBox(height: 8));
      } else if (line.startsWith('•')) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '•',
                  style: style?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(line.substring(1).trim(), style: style)),
              ],
            ),
          ),
        );
      } else {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(line, style: style),
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
}
