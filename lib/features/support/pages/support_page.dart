// Page Support SWA — Messagerie / tickets
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/providers/swa_providers.dart';
import '../../../core/widgets/swa_app_bar.dart';

// ─── Modèles ──────────────────────────────────────────────────────────────────

class SupportMessage {
  final String sender;
  final String content;
  final String sentAt;

  const SupportMessage({required this.sender, required this.content, required this.sentAt});

  factory SupportMessage.fromJson(Map<String, dynamic> j) => SupportMessage(
        sender: j['sender'] as String? ?? 'user',
        content: j['content'] as String? ?? '',
        sentAt: j['sent_at'] as String? ?? '',
      );
}

class SupportTicket {
  final String ticketId;
  final String subject;
  final String category;
  final String priority;
  final String status;
  final List<SupportMessage> messages;
  final String createdAt;

  const SupportTicket({
    required this.ticketId,
    required this.subject,
    required this.category,
    required this.priority,
    required this.status,
    required this.messages,
    required this.createdAt,
  });

  factory SupportTicket.fromJson(Map<String, dynamic> j) => SupportTicket(
        ticketId: j['ticket_id'] as String? ?? '',
        subject: j['subject'] as String? ?? '',
        category: j['category'] as String? ?? 'general',
        priority: j['priority'] as String? ?? 'normal',
        status: j['status'] as String? ?? 'open',
        messages: List<SupportMessage>.from(
            (j['messages'] as List? ?? []).map((m) => SupportMessage.fromJson(Map<String, dynamic>.from(m as Map)))),
        createdAt: j['created_at'] as String? ?? '',
      );
}

// ─── Providers ────────────────────────────────────────────────────────────────

final _ticketsProvider = FutureProvider<List<SupportTicket>>((ref) async {
  final dio = ref.watch(dioProvider);
  try {
    final response = await dio.get('/swa/support/tickets');
    final data = response.data as Map<String, dynamic>;
    return List<SupportTicket>.from(
        (data['tickets'] as List? ?? []).map((t) => SupportTicket.fromJson(Map<String, dynamic>.from(t as Map))));
  } catch (_) {
    return [];
  }
});

// ─── Page ─────────────────────────────────────────────────────────────────────

class SupportPage extends ConsumerWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ticketsAsync = ref.watch(_ticketsProvider);
    final isPro = ref.watch(swaHasProSubscriptionProvider);

    return Scaffold(
      backgroundColor: SwaTheme.background,
      appBar: SwaAppBar(
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: SwaTheme.primary),
            onPressed: () => _showNewTicket(context, ref),
            tooltip: 'Nouveau ticket',
          ),
        ],
      ),
      body: Column(
        children: [
          if (isPro)
            Container(
              color: SwaTheme.primary.withOpacity(0.08),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.star, size: 14, color: SwaTheme.primary),
                  const SizedBox(width: 6),
                  Text('Support prioritaire actif', style: TextStyle(fontSize: 12, color: SwaTheme.primary, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          Expanded(
            child: ticketsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => _buildError(ref),
              data: (tickets) => tickets.isEmpty ? _buildEmpty(context, ref) : _buildList(context, ref, tickets),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context, WidgetRef ref, List<SupportTicket> tickets) {
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(_ticketsProvider),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: tickets.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) => _TicketCard(
          ticket: tickets[i],
          onTap: () => _openTicket(context, ref, tickets[i]),
        ),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context, WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.support_agent_outlined, size: 60, color: SwaTheme.textTertiary),
          const SizedBox(height: 14),
          Text('Aucun ticket ouvert', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: SwaTheme.textPrimary)),
          const SizedBox(height: 6),
          Text('Besoin d\'aide ? Créez un ticket\net notre équipe vous répondra.',
              style: TextStyle(fontSize: 13, color: SwaTheme.textSecondary), textAlign: TextAlign.center),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => _showNewTicket(context, ref),
            icon: const Icon(Icons.add),
            label: const Text('Nouveau ticket'),
            style: ElevatedButton.styleFrom(
                backgroundColor: SwaTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          ),
        ],
      ),
    );
  }

  Widget _buildError(WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 48, color: SwaTheme.error),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => ref.invalidate(_ticketsProvider),
            icon: const Icon(Icons.refresh),
            label: const Text('Réessayer'),
            style: ElevatedButton.styleFrom(backgroundColor: SwaTheme.primary, foregroundColor: Colors.white),
          ),
        ],
      ),
    );
  }

  void _showNewTicket(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _NewTicketSheet(onCreated: () => ref.invalidate(_ticketsProvider)),
    );
  }

  void _openTicket(BuildContext context, WidgetRef ref, SupportTicket ticket) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => _TicketDetailPage(ticket: ticket, onReply: () => ref.invalidate(_ticketsProvider)),
    ));
  }
}

// ─── Carte ticket ─────────────────────────────────────────────────────────────

class _TicketCard extends StatelessWidget {
  final SupportTicket ticket;
  final VoidCallback onTap;

  const _TicketCard({required this.ticket, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final statusColor = ticket.status == 'open'
        ? SwaTheme.primary
        : ticket.status == 'in_progress'
            ? SwaTheme.warning
            : SwaTheme.success;
    final statusLabel = {'open': 'Ouvert', 'in_progress': 'En cours', 'resolved': 'Résolu', 'closed': 'Fermé'}[ticket.status] ?? ticket.status;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: SwaTheme.surface,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: Text(ticket.subject, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: SwaTheme.textPrimary))),
              if (ticket.priority == 'high')
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: SwaTheme.warning.withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
                  child: Text('Prioritaire', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: SwaTheme.warning)),
                ),
            ]),
            const SizedBox(height: 6),
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Text(statusLabel, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: statusColor)),
              ),
              const SizedBox(width: 8),
              Text('${ticket.messages.length} message${ticket.messages.length > 1 ? 's' : ''}',
                  style: TextStyle(fontSize: 11, color: SwaTheme.textTertiary)),
              const Spacer(),
              Icon(Icons.chevron_right, size: 18, color: SwaTheme.textTertiary),
            ]),
          ],
        ),
      ),
    );
  }
}

// ─── Détail ticket ────────────────────────────────────────────────────────────

class _TicketDetailPage extends ConsumerStatefulWidget {
  final SupportTicket ticket;
  final VoidCallback onReply;

  const _TicketDetailPage({required this.ticket, required this.onReply});

  @override
  ConsumerState<_TicketDetailPage> createState() => _TicketDetailPageState();
}

class _TicketDetailPageState extends ConsumerState<_TicketDetailPage> {
  final _ctrl = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_ctrl.text.trim().isEmpty) return;
    setState(() => _sending = true);
    try {
      final dio = ref.read(dioProvider);
      await dio.post('/swa/support/tickets/${widget.ticket.ticketId}/reply', data: {'message': _ctrl.text.trim()});
      _ctrl.clear();
      widget.onReply();
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e'), backgroundColor: SwaTheme.error),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SwaTheme.background,
      appBar: AppBar(
        title: Text(widget.ticket.subject, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
        backgroundColor: SwaTheme.surface,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: widget.ticket.messages.length,
              itemBuilder: (context, i) {
                final msg = widget.ticket.messages[i];
                final isUser = msg.sender == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                    decoration: BoxDecoration(
                      color: isUser ? SwaTheme.primary : SwaTheme.surface,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(14),
                        topRight: const Radius.circular(14),
                        bottomLeft: Radius.circular(isUser ? 14 : 4),
                        bottomRight: Radius.circular(isUser ? 4 : 14),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        if (!isUser) Text('Support', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: SwaTheme.primary)),
                        Text(msg.content, style: TextStyle(fontSize: 13, color: isUser ? Colors.white : SwaTheme.textPrimary)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (widget.ticket.status != 'closed' && widget.ticket.status != 'resolved')
            Container(
              color: SwaTheme.surface,
              padding: EdgeInsets.only(left: 12, right: 12, top: 10, bottom: MediaQuery.of(context).viewInsets.bottom + 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      decoration: InputDecoration(
                        hintText: 'Votre réponse...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                        filled: true,
                        fillColor: SwaTheme.background,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _sending ? null : _send,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: SwaTheme.primary, shape: BoxShape.circle),
                      child: _sending
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.send, color: Colors.white, size: 18),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Nouveau ticket ───────────────────────────────────────────────────────────

class _NewTicketSheet extends ConsumerStatefulWidget {
  final VoidCallback onCreated;
  const _NewTicketSheet({required this.onCreated});

  @override
  ConsumerState<_NewTicketSheet> createState() => _NewTicketSheetState();
}

class _NewTicketSheetState extends ConsumerState<_NewTicketSheet> {
  final _subjectCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();
  String _category = 'general';
  bool _loading = false;

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_subjectCtrl.text.trim().isEmpty || _msgCtrl.text.trim().isEmpty) return;
    setState(() => _loading = true);
    try {
      final dio = ref.read(dioProvider);
      await dio.post('/swa/support/tickets', data: {
        'subject': _subjectCtrl.text.trim(),
        'message': _msgCtrl.text.trim(),
        'category': _category,
      });
      widget.onCreated();
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: const Text('Ticket envoyé ! Notre équipe vous répond bientôt.'), backgroundColor: SwaTheme.success),
        );
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e'), backgroundColor: SwaTheme.error),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 14),
              Text('Nouveau ticket', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: SwaTheme.textPrimary)),
              const SizedBox(height: 16),
              TextField(controller: _subjectCtrl, decoration: const InputDecoration(labelText: 'Sujet *', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(labelText: 'Catégorie', border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: 'general', child: Text('Général')),
                  DropdownMenuItem(value: 'technical', child: Text('Technique')),
                  DropdownMenuItem(value: 'billing', child: Text('Facturation')),
                  DropdownMenuItem(value: 'other', child: Text('Autre')),
                ],
                onChanged: (v) => setState(() => _category = v!),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _msgCtrl,
                decoration: const InputDecoration(labelText: 'Message *', border: OutlineInputBorder()),
                maxLines: 4,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: SwaTheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  child: _loading
                      ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Envoyer', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
