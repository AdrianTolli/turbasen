import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_provider.dart';
import '../../providers/destination_provider.dart';

class ConsentScreen extends ConsumerStatefulWidget {
  const ConsentScreen({super.key});

  @override
  ConsumerState<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends ConsumerState<ConsentScreen> {
  bool _isLoading = false;

  Future<void> _accept() async {
    setState(() => _isLoading = true);
    try {
      final authState = ref.read(authStateProvider).value;
      if (authState == null) return;
      await ref.read(firestoreServiceProvider).recordConsent(authState.uid);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Feil: $e')),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _decline() async {
    await ref.read(authServiceProvider).signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Samtykke'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.privacy_tip,
                          size: 48, color: Colors.green),
                      const SizedBox(height: 16),
                      Text(
                        'Personvern og databehandling',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'For at Turbasen skal fungere, m\u00e5 vi behandle noen personopplysninger. '
                        'Vennligst les gjennom f\u00f8lgende f\u00f8r du fortsetter:',
                        style: TextStyle(fontSize: 15),
                      ),
                      const SizedBox(height: 20),
                      _buildSection(
                        icon: Icons.location_on,
                        title: 'Posisjonsdata',
                        text: 'Vi bruker posisjonen din for \u00e5 beregne avstand til destinasjoner '
                            'og for \u00e5 sjekke om du er n\u00e6r nok til \u00e5 sjekke inn. '
                            'Posisjonen din lagres ikke, men n\u00e5r du sjekker inn lagrer vi '
                            'hvilken destinasjon du bes\u00f8kte og n\u00e5r.',
                      ),
                      _buildSection(
                        icon: Icons.check_circle,
                        title: 'Innsjekkinger',
                        text: 'N\u00e5r du sjekker inn p\u00e5 en destinasjon, lagrer vi destinasjonen, '
                            'tidspunktet og eventuelt bilde. Denne informasjonen er synlig for '
                            'dine venner og p\u00e5 topplisten.',
                      ),
                      _buildSection(
                        icon: Icons.photo_camera,
                        title: 'Bilder',
                        text: 'Bilder du tar ved innsjekking lagres i skyen. Du kan n\u00e5r som helst '
                            'laste ned dine bilder f\u00f8r de erstattes.',
                      ),
                      _buildSection(
                        icon: Icons.people,
                        title: 'Sosiale funksjoner',
                        text: 'Navnet ditt og e-postadressen din er s\u00f8kbar slik at andre '
                            'brukere kan finne og legge deg til som venn.',
                      ),
                      _buildSection(
                        icon: Icons.delete_forever,
                        title: 'Dine rettigheter',
                        text: 'Du kan n\u00e5r som helst slette kontoen din og all tilh\u00f8rende data '
                            'fra profilsiden. Ved sletting fjernes alle innsjekkinger, bilder, '
                            'venneskap og notater permanent.',
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Ved \u00e5 trykke "Godta og fortsett" samtykker du til behandling '
                        'av dine personopplysninger som beskrevet ovenfor.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _accept,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Godta og fortsett',
                          style: TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: _isLoading ? null : _decline,
                  child: const Text(
                    'Avsl\u00e5 og logg ut',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection({
    required IconData icon,
    required String title,
    required String text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: Colors.green),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 4),
                Text(text, style: const TextStyle(fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
