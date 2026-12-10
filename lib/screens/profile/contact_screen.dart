import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactUsPage extends StatelessWidget {
  const ContactUsPage({super.key});

  static const _phoneNumber = '+92-346-7330822';
  static const _location = 'Near MTJ (Silk Plaza), Supply, Abbottabad';

  Future<void> _openLink(BuildContext context, Uri uri) async {
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No app is available to open this link.')),
        );
      }
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open link: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contact the clinic')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'WE’RE HERE TO HELP.',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Reach the Dental Hub team using the contact options below.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: const Icon(Icons.call_outlined, size: 30),
              title: const Text('PHONE'),
              subtitle: const Text(_phoneNumber),
              trailing: const Icon(Icons.arrow_outward),
              onTap: () => _openLink(
                context,
                Uri(scheme: 'tel', path: _phoneNumber.replaceAll('-', '')),
              ),
            ),
          ),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: const Icon(Icons.location_on_outlined, size: 30),
              title: const Text('LOCATION'),
              subtitle: const Text(_location),
              trailing: const Icon(Icons.arrow_outward),
              onTap: () => _openLink(
                context,
                Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': _location}),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'For medical emergencies, contact your local emergency service.',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
