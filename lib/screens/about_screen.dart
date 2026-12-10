// OWNER: Safwan
import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _team = [
    ('Muhammad Zulharizi bin Zafran', ''),
    ('Muhammad Hilman bin Mohd Rizal', ''),
    ('Muhammad Syamil bin Jeffry', ''),
    ('Muhammad Safwan bin Samsudin', ''),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      Icons.event_seat,
                      size: 40,
                      color: scheme.onPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'SeatSpot IIUM',
                    style: text.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Version 1.0.0',
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Find a free study seat before you walk over. SeatSpot shows live free '
                    'seats across IIUM library and KICT study zones, so you spend time '
                    'studying, not searching.',
                    textAlign: TextAlign.center,
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              'The team',
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          Card(
            child: Column(
              children: [
                for (final (name, role) in _team)
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: scheme.primaryContainer,
                      foregroundColor: scheme.onPrimaryContainer,
                      child: Text(
                        name.split(' ')[1][0],
                      ), // first name after "Muhammad"
                    ),
                    title: Text(
                      name,
                      style: text.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(role),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: Icon(Icons.school_outlined, color: scheme.primary),
              title: const Text('CSCI 4311 Mobile Application Development'),
              subtitle: const Text(
                'Kulliyyah of ICT, IIUM · Topic 16 Library Seat Finder',
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'Built with Flutter',
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
