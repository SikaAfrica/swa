import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/swa_theme.dart';
import '../../../../core/providers/swa_providers.dart';
import '../../data/models/contract_model.dart';
import '../../data/repositories/contract_repository.dart';
import '../../data/datasources/contracts_remote_datasource.dart';

class CreateContractDialog extends ConsumerStatefulWidget {
  const CreateContractDialog({super.key});

  @override
  ConsumerState<CreateContractDialog> createState() => _CreateContractDialogState();
}

class _CreateContractDialogState extends ConsumerState<CreateContractDialog> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  
  ContractType _selectedType = ContractType.sale;
  String? _selectedPropertyId;
  String? _selectedClientId;
  double _amount = 0;
  String _currency = 'XOF';
  int? _durationMonths;
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  String _terms = '';
  double? _depositAmount;
  double? _monthlyRent;
  String _notes = '';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nouveau contrat'),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTypeSelector(),
                const SizedBox(height: 16),
                _buildAmountField(),
                const SizedBox(height: 16),
                _buildDateFields(),
                const SizedBox(height: 16),
                _buildTermsField(),
                const SizedBox(height: 16),
                if (_selectedType == ContractType.rent) ...[
                  _buildRentFields(),
                  const SizedBox(height: 16),
                ],
                _buildNotesField(),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _submitContract,
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Créer'),
        ),
      ],
    );
  }

  Widget _buildTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Type de contrat',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        SegmentedButton<ContractType>(
          segments: const [
            ButtonSegment(
              value: ContractType.sale,
              label: Text('Vente'),
              icon: Icon(Icons.home),
            ),
            ButtonSegment(
              value: ContractType.rent,
              label: Text('Location'),
              icon: Icon(Icons.key),
            ),
          ],
          selected: {_selectedType},
          onSelectionChanged: (Set<ContractType> selected) {
            setState(() => _selectedType = selected.first);
          },
        ),
      ],
    );
  }

  Widget _buildAmountField() {
    return TextFormField(
      decoration: const InputDecoration(
        labelText: 'Montant',
        prefixText: 'XOF ',
        border: OutlineInputBorder(),
      ),
      keyboardType: TextInputType.number,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Ce champ est requis';
        }
        final amount = double.tryParse(value);
        if (amount == null || amount <= 0) {
          return 'Montant invalide';
        }
        return null;
      },
      onSaved: (value) => _amount = double.parse(value!),
    );
  }

  Widget _buildDateFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Date de début'),
          subtitle: Text(_formatDate(_startDate)),
          trailing: const Icon(Icons.calendar_today),
          onTap: () => _selectDate(context, (date) {
            setState(() => _startDate = date);
          }),
        ),
        if (_selectedType == ContractType.rent)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Date de fin'),
            subtitle: Text(_endDate != null ? _formatDate(_endDate!) : 'Non définie'),
            trailing: const Icon(Icons.calendar_today),
            onTap: () => _selectDate(context, (date) {
              setState(() => _endDate = date);
            }),
          ),
      ],
    );
  }

  Widget _buildTermsField() {
    return TextFormField(
      decoration: const InputDecoration(
        labelText: 'Conditions du contrat',
        hintText: 'Décrivez les conditions du contrat...',
        border: OutlineInputBorder(),
      ),
      maxLines: 4,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Ce champ est requis';
        }
        return null;
      },
      onSaved: (value) => _terms = value!,
    );
  }

  Widget _buildRentFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          decoration: const InputDecoration(
            labelText: 'Loyer mensuel',
            prefixText: 'XOF ',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
          onSaved: (value) {
            if (value != null && value.isNotEmpty) {
              _monthlyRent = double.parse(value);
            }
          },
        ),
        const SizedBox(height: 12),
        TextFormField(
          decoration: const InputDecoration(
            labelText: 'Caution (optionnel)',
            prefixText: 'XOF ',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
          onSaved: (value) {
            if (value != null && value.isNotEmpty) {
              _depositAmount = double.parse(value);
            }
          },
        ),
        const SizedBox(height: 12),
        TextFormField(
          decoration: const InputDecoration(
            labelText: 'Durée (mois)',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
          onSaved: (value) {
            if (value != null && value.isNotEmpty) {
              _durationMonths = int.parse(value);
            }
          },
        ),
      ],
    );
  }

  Widget _buildNotesField() {
    return TextFormField(
      decoration: const InputDecoration(
        labelText: 'Notes (optionnel)',
        hintText: 'Ajoutez des notes supplémentaires...',
        border: OutlineInputBorder(),
      ),
      maxLines: 3,
      onSaved: (value) => _notes = value ?? '',
    );
  }

  Future<void> _selectDate(BuildContext context, Function(DateTime) onDateSelected) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked != null) {
      onDateSelected(picked);
    }
  }

  Future<void> _submitContract() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    _formKey.currentState!.save();

    setState(() => _isLoading = true);

    try {
      final dio = ref.read(dioProvider);
      final repository = ContractRepository(ContractsRemoteDatasource(dio: dio));

      // TODO: Récupérer l'ID de la propriété et du client depuis la sélection
      // Pour l'instant, on utilise des IDs fictifs
      const propertyId = 'prop_123';
      const clientId = 'client_123';
      const agentId = 'agent_123';

      await repository.createContract(
        propertyId: propertyId,
        clientId: clientId,
        agentId: agentId,
        type: _selectedType,
        amount: _amount,
        currency: _currency,
        durationMonths: _durationMonths,
        startDate: _startDate,
        endDate: _endDate,
        terms: _terms,
        depositAmount: _depositAmount,
        monthlyRent: _monthlyRent,
      );

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Contrat créé avec succès'),
            backgroundColor: SwaTheme.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: SwaTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
