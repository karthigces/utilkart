import 'package:material_ui/material_ui.dart';

import '../../../core/storage/local_preferences.dart';
import '../../../core/widgets/neon_components.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  Future<void> _confirmClear(BuildContext context) async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear saved data?'),
        content: const Text(
          'This removes saved calculator inputs, dates, wheel names, and random tool results from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep data'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear data'),
          ),
        ],
      ),
    );
    if (shouldClear != true) return;

    await LocalPreferences.clear();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved data cleared from this device.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return NeonPage(
      title: 'Privacy & data',
      subtitle: 'Your utility inputs stay on this device.',
      icon: Icons.shield_rounded,
      children: [
        const NeonPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PolicyHeading(
                title: 'What UtilKart saves',
                icon: Icons.save_outlined,
                accent: Color(0xFF39DCC8),
              ),
              SizedBox(height: 10),
              Text(
                'To make return visits easier, UtilKart stores calculator inputs, selected dates, name wheel entries, and the latest dice and coin results in private app storage on your device.',
                style: TextStyle(
                  color: Color(0xFFAAB6D2),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 19),
              _PolicyHeading(
                title: 'Collection and sharing',
                icon: Icons.cloud_off_rounded,
                accent: Color(0xFF67DFF0),
              ),
              SizedBox(height: 10),
              Text(
                'UtilKart has no account system, ads, or analytics. The app does not send the saved values to UtilKart or share them with third parties.',
                style: TextStyle(
                  color: Color(0xFFAAB6D2),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 19),
              _PolicyHeading(
                title: 'Health estimates',
                icon: Icons.health_and_safety_outlined,
                accent: Color(0xFFFFB66E),
              ),
              SizedBox(height: 10),
              Text(
                'BMI and nutrition values are general estimates. UtilKart is not a medical device and does not diagnose, treat, cure, or prevent any condition. Consult a qualified healthcare professional for medical advice.',
                style: TextStyle(
                  color: Color(0xFFAAB6D2),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 19),
              _PolicyHeading(
                title: 'Contact',
                icon: Icons.mail_outline_rounded,
                accent: Color(0xFFB59BFF),
              ),
              SizedBox(height: 10),
              Text(
                'For privacy questions, contact karthigces@gmail.com.',
                style: TextStyle(
                  color: Color(0xFFAAB6D2),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        NeonPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'REMOVE SAVED DATA',
                style: TextStyle(
                  color: Color(0xFFFFB66E),
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'Clear the information stored by UtilKart on this device.',
                style: TextStyle(color: Color(0xFFAAB6D2), fontSize: 12),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _confirmClear(context),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Clear saved data'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFFFA0A8),
                    side: const BorderSide(color: Color(0xFF8A455C)),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PolicyHeading extends StatelessWidget {
  const _PolicyHeading({
    required this.title,
    required this.icon,
    required this.accent,
  });

  final String title;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: accent, size: 19),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
