// Page Onboarding Agent SWA — KYC et validation
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/providers/swa_providers.dart';

enum AgentStatus { pending_kyc, kyc_submitted, validated, active, rejected }

class AgentOnboardingPage extends ConsumerStatefulWidget {
  const AgentOnboardingPage({super.key});

  @override
  ConsumerState<AgentOnboardingPage> createState() => _AgentOnboardingPageState();
}

class _AgentOnboardingPageState extends ConsumerState<AgentOnboardingPage> {
  bool _loading = true;
  Map<String, dynamic>? _status;
  
  // Form controllers
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _idNumberCtrl = TextEditingController();
  final _agencyCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  String _idType = 'cni';

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _idNumberCtrl.dispose();
    _agencyCtrl.dispose();
    _cityCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadStatus() async {
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get('/swa/agent-onboarding/status');
      setState(() {
        _status = response.data as Map<String, dynamic>;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _submitKYC() async {
    setState(() => _loading = true);
    try {
      final dio = ref.read(dioProvider);
      await dio.post('/swa/agent-onboarding/submit-kyc', data: {
        'full_name': _nameCtrl.text,
        'id_type': _idType,
        'id_number': _idNumberCtrl.text,
        'phone': _phoneCtrl.text,
        'email': _emailCtrl.text,
        'agency_name': _agencyCtrl.text.isEmpty ? null : _agencyCtrl.text,
        'city': _cityCtrl.text,
        'bio': _bioCtrl.text.isEmpty ? null : _bioCtrl.text,
        'years_experience': 0,
      });
      await _loadStatus();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('✅ KYC soumis avec succès !'),
            backgroundColor: SwaTheme.success,
          ),
        );
      }
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: SwaTheme.error),
        );
      }
    }
  }

  Future<void> _activate() async {
    setState(() => _loading = true);
    try {
      final dio = ref.read(dioProvider);
      await dio.post('/swa/agent-onboarding/activate');
      await _loadStatus();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('🎉 Compte agent activé !'),
            backgroundColor: SwaTheme.success,
          ),
        );
      }
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: SwaTheme.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Devenir Agent')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final status = _status?['status'] ?? 'pending_kyc';

    return Scaffold(
      backgroundColor: SwaTheme.background,
      appBar: AppBar(
        title: const Text('Devenir Agent SWA', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: SwaTheme.surface,
        elevation: 0,
      ),
      body: switch (status) {
        'pending_kyc' => _buildKYCForm(),
        'kyc_submitted' => _buildPendingReview(),
        'validated' => _buildActivateScreen(),
        'active' => _buildAlreadyAgent(),
        'rejected' => _buildRejected(),
        _ => _buildKYCForm(),
      },
    );
  }

  Widget _buildKYCForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: SwaTheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: SwaTheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Devenez agent immobilier SWA et gagnez des commissions sur chaque vente/location.',
                    style: TextStyle(color: SwaTheme.primary, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Informations personnelles', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          _buildTextField(_nameCtrl, 'Nom complet', Icons.person_outline),
          const SizedBox(height: 12),
          _buildTextField(_phoneCtrl, 'Téléphone professionnel', Icons.phone_outlined),
          const SizedBox(height: 12),
          _buildTextField(_emailCtrl, 'Email professionnel', Icons.email_outlined),
          const SizedBox(height: 24),
          Text('Pièce d\'identité', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _idType,
            decoration: _inputDecoration('Type de pièce'),
            items: const [
              DropdownMenuItem(value: 'cni', child: Text('Carte Nationale d\'Identité')),
              DropdownMenuItem(value: 'passport', child: Text('Passeport')),
              DropdownMenuItem(value: 'residence_permit', child: Text('Carte de résidence')),
            ],
            onChanged: (v) => setState(() => _idType = v!),
          ),
          const SizedBox(height: 12),
          _buildTextField(_idNumberCtrl, 'Numéro de pièce', Icons.badge_outlined),
          const SizedBox(height: 24),
          Text('Agence (optionnel)', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          _buildTextField(_agencyCtrl, 'Nom de l\'agence', Icons.business_outlined),
          const SizedBox(height: 12),
          _buildTextField(_cityCtrl, 'Ville d\'activité', Icons.location_city_outlined),
          const SizedBox(height: 12),
          TextField(
            controller: _bioCtrl,
            decoration: _inputDecoration('Présentation courte').copyWith(
              hintText: 'Décrivez votre expérience en 2-3 phrases...',
            ),
            maxLines: 3,
            maxLength: 500,
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('📎 Documents requis', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.orange)),
                const SizedBox(height: 8),
                _docItem('Recto pièce d\'identité'),
                _docItem('Verso pièce d\'identité'),
                _docItem('Selfie portrait'),
              ],
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submitKYC,
              style: ElevatedButton.styleFrom(
                backgroundColor: SwaTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Soumettre ma candidature', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingReview() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.hourglass_top, size: 80, color: Colors.orange.withOpacity(0.5)),
            const SizedBox(height: 24),
            Text(
              'KYC en cours de validation',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Nos équipes vérifient vos documents.\nVous recevrez une notification sous 24-48h.',
              style: TextStyle(color: SwaTheme.textSecondary, fontSize: 15),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: _loadStatus,
              child: const Text('Vérifier le statut'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivateScreen() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.verified_user, size: 80, color: SwaTheme.success.withOpacity(0.5)),
            const SizedBox(height: 24),
            Text(
              '✅ KYC Validé !',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Félicitations ! Votre profil a été validé.\nActivez maintenant votre compte pour commencer.',
              style: TextStyle(color: SwaTheme.textSecondary, fontSize: 15),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _activate,
              style: ElevatedButton.styleFrom(
                backgroundColor: SwaTheme.success,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
              ),
              child: const Text('Activer mon compte agent', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlreadyAgent() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.workspace_premium, size: 80, color: SwaTheme.primary.withOpacity(0.5)),
            const SizedBox(height: 24),
            Text(
              'Vous êtes agent SWA !',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Text(
              'Votre compte est actif.\nAccédez à votre espace pour gérer vos biens.',
              style: TextStyle(color: SwaTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Aller à mon espace'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRejected() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cancel_outlined, size: 80, color: SwaTheme.error.withOpacity(0.5)),
            const SizedBox(height: 24),
            Text(
              'KYC Rejeté',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: SwaTheme.error),
            ),
            const SizedBox(height: 16),
            Text(
              'Votre dossier a été rejeté.\nVérifiez vos emails pour la raison et soumettez à nouveau.',
              style: TextStyle(color: SwaTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => setState(() => _status = {'status': 'pending_kyc'}),
              style: ElevatedButton.styleFrom(backgroundColor: SwaTheme.primary),
              child: const Text('Resoumettre le KYC'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String label, IconData icon) {
    return TextField(
      controller: ctrl,
      decoration: _inputDecoration(label).copyWith(prefixIcon: Icon(icon, size: 20)),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: SwaTheme.surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: SwaTheme.primary, width: 2)),
    );
  }

  Widget _docItem(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(Icons.check_circle_outline, size: 16, color: Colors.orange),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}
