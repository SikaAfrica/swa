// Widget de planification de visite SWA
import 'package:flutter/material.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/models/swa_models.dart';
import '../../../core/services/swa_api_service.dart';

class VisitSchedulerWidget extends StatefulWidget {
  final Property? property;
  final Function(Visit)? onSchedule;
  
  const VisitSchedulerWidget({
    super.key,
    this.property,
    this.onSchedule,
  });

  @override
  State<VisitSchedulerWidget> createState() => _VisitSchedulerWidgetState();
}

class _VisitSchedulerWidgetState extends State<VisitSchedulerWidget> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final SwaApiService _apiService = SwaApiService();
  
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 10, minute: 0);
  bool _isLoading = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _scheduleVisit() async {
    if (!_formKey.currentState!.validate()) return;

    if (widget.property == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Propriété invalide'),
          backgroundColor: SwaTheme.error,
        ),
      );
      return;
    }
    
    setState(() => _isLoading = true);
    
    try {
      final scheduledDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      _apiService.initialize();
      final response = await _apiService.requestVisit(
        propertyId: widget.property!.id,
        agentId: widget.property!.agentId ?? '',
        clientName: '',
        clientPhone: '',
        clientEmail: '',
        scheduledDate: scheduledDateTime,
        notes: _notesController.text.trim().isNotEmpty ? _notesController.text.trim() : null,
      );

      if (!response.success || response.data == null) {
        throw Exception(response.message);
      }

      if (widget.onSchedule != null) {
        widget.onSchedule!(response.data!);
      }
      
      Navigator.of(context).pop();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Visite planifiée avec succès'),
          backgroundColor: SwaTheme.success,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: $e'),
          backgroundColor: SwaTheme.error,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: SwaTheme.textTertiary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Titre
              Text(
                'Planifier une visite',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: SwaTheme.textPrimary,
                ),
              ),
              
              const SizedBox(height: 8),
              
              if (widget.property != null) ...[
                Text(
                  widget.property!.title,
                  style: TextStyle(
                    fontSize: 16,
                    color: SwaTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
              ],
              
              // Date et heure
              Text(
                'Date et heure',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: SwaTheme.textPrimary,
                ),
              ),
              
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _selectDate,
                      icon: const Icon(Icons.calendar_today),
                      label: Text(_formatDate(_selectedDate)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: SwaTheme.primary,
                        side: BorderSide(color: SwaTheme.primary),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _selectTime,
                      icon: const Icon(Icons.access_time),
                      label: Text(_formatTime(_selectedTime)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: SwaTheme.primary,
                        side: BorderSide(color: SwaTheme.primary),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Notes
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes (optionnel)',
                  hintText: 'Informations supplémentaires...',
                ),
                maxLines: 3,
              ),
              
              const SizedBox(height: 32),
              
              // Boutons d'action
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: SwaTheme.textSecondary,
                        side: BorderSide(color: SwaTheme.border),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Annuler'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _scheduleVisit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SwaTheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text('Planifier'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final visitDate = DateTime(date.year, date.month, date.day);
    
    if (visitDate == today) {
      return 'Aujourd\'hui';
    } else if (visitDate == tomorrow) {
      return 'Demain';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  String _formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}