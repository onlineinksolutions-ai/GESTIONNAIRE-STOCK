import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import '../theme/app_constants.dart';

class PromotionEditorWidget extends StatefulWidget {
  final SpecificPrice? specificPrice;
  final double basePrice;
  final bool isUpdating;
  final void Function({
    int? specificPriceId,
    required String reductionType,
    required double reductionValue,
    String? dateFrom,
    String? dateTo,
  }) onSave;
  final VoidCallback onDelete;

  const PromotionEditorWidget({
    super.key,
    required this.specificPrice,
    required this.basePrice,
    required this.isUpdating,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<PromotionEditorWidget> createState() => _PromotionEditorWidgetState();
}

class _PromotionEditorWidgetState extends State<PromotionEditorWidget> {
  late String _reductionType;
  late TextEditingController _valueController;
  DateTime? _dateFrom;
  DateTime? _dateTo;

  final _dateFormat    = DateFormat('dd/MM/yyyy HH:mm');
  final _apiDateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');

  @override
  void initState() {
    super.initState();
    _initFromSpecificPrice();
  }

  @override
  void didUpdateWidget(PromotionEditorWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.specificPrice?.id != widget.specificPrice?.id) {
      _initFromSpecificPrice();
    }
  }

  void _initFromSpecificPrice() {
    final sp = widget.specificPrice;
    _reductionType  = sp?.reductionType ?? 'percentage';
    _valueController = TextEditingController(
        text: sp != null ? _formatValue(sp.reductionValue) : '');
    _dateFrom = _parseDate(sp?.dateFrom);
    _dateTo   = _parseDate(sp?.dateTo);
  }

  String _formatValue(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  DateTime? _parseDate(String? date) {
    if (date == null || date == '0000-00-00 00:00:00' || date.isEmpty) return null;
    try { return _apiDateFormat.parse(date); } catch (_) { return null; }
  }

  Future<void> _pickDate(bool isFrom) async {
    final initial = (isFrom ? _dateFrom : _dateTo) ?? DateTime.now();
    final date = await showDatePicker(
        context: context, initialDate: initial,
        firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (date == null) return;
    final time = await showTimePicker(
        context: context, initialTime: TimeOfDay.fromDateTime(initial));
    if (time == null) return;
    final combined = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    setState(() { if (isFrom) { _dateFrom = combined; } else { _dateTo = combined; } });
  }

  void _submit() {
    final text  = _valueController.text.trim().replaceAll(',', '.');
    final value = double.tryParse(text);
    if (value == null || value <= 0) return;
    if (_reductionType == 'percentage' && value > 100) return;

    widget.onSave(
      specificPriceId: widget.specificPrice?.id,
      reductionType:   _reductionType,
      reductionValue:  value,
      dateFrom: _dateFrom != null ? _apiDateFormat.format(_dateFrom!) : null,
      dateTo:   _dateTo   != null ? _apiDateFormat.format(_dateTo!)   : null,
    );
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer la promotion'),
        content: const Text('Voulez-vous vraiment supprimer cette promotion ?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Annuler')),
          TextButton(
            onPressed: () { Navigator.of(ctx).pop(); widget.onDelete(); },
            child: const Text('Supprimer', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  double get _estimatedFinalPrice {
    final text  = _valueController.text.trim().replaceAll(',', '.');
    final value = double.tryParse(text);
    if (value == null) return widget.basePrice;
    return _reductionType == 'percentage'
        ? widget.basePrice * (1 - value / 100)
        : (widget.basePrice - value).clamp(0, double.infinity);
  }

  @override
  Widget build(BuildContext context) {
    final hasExisting = widget.specificPrice != null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Promotion', style: Theme.of(context).textTheme.titleMedium),
              if (widget.isUpdating)
                const SizedBox(width: 18, height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2)),
            ]),
            if (hasExisting) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8)),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.local_offer, size: 14, color: AppColors.accent),
                  SizedBox(width: 6),
                  Text('Promotion active',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                ]),
              ),
            ],
            const SizedBox(height: 16),

            // Type de réduction
            Text('Type de réduction', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: [
                const ButtonSegment(
                    value: 'percentage',
                    label: Text('Pourcentage %'),
                    icon: Icon(Icons.percent)),
                ButtonSegment(
                    value: 'amount',
                    label: Text('Montant ${AppConstants.currency}'),
                    icon: const Icon(Icons.attach_money)),
              ],
              selected: {_reductionType},
              onSelectionChanged: (s) => setState(() => _reductionType = s.first),
            ),
            const SizedBox(height: 16),

            // Valeur
            TextField(
              controller: _valueController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: _reductionType == 'percentage'
                    ? 'Réduction (%)'
                    : 'Réduction (${AppConstants.currency})',
                suffixText: _reductionType == 'percentage' ? '%' : AppConstants.currency,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            Text(
              'Prix après réduction : ${AppConstants.formatPrice(_estimatedFinalPrice)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),

            // Dates
            Text('Période (optionnelle)', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today, size: 16),
                  label: Text(
                    _dateFrom != null ? _dateFormat.format(_dateFrom!) : 'Date de début',
                    overflow: TextOverflow.ellipsis,
                  ),
                  onPressed: () => _pickDate(true),
                ),
              ),
              if (_dateFrom != null)
                IconButton(icon: const Icon(Icons.close, size: 18),
                    onPressed: () => setState(() => _dateFrom = null)),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today, size: 16),
                  label: Text(
                    _dateTo != null ? _dateFormat.format(_dateTo!) : 'Date de fin',
                    overflow: TextOverflow.ellipsis,
                  ),
                  onPressed: () => _pickDate(false),
                ),
              ),
              if (_dateTo != null)
                IconButton(icon: const Icon(Icons.close, size: 18),
                    onPressed: () => setState(() => _dateTo = null)),
            ]),
            const SizedBox(height: 16),

            // Actions
            Row(children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: widget.isUpdating ? null : _submit,
                  child: Text(hasExisting ? 'Mettre à jour' : 'Créer la promotion'),
                ),
              ),
              if (hasExisting) ...[
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: widget.isUpdating ? null : _confirmDelete,
                  style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      side: const BorderSide(color: AppColors.danger),
                      minimumSize: const Size(56, 56)),
                  child: const Icon(Icons.delete_outline),
                ),
              ],
            ]),
          ],
        ),
      ),
    );
  }
}
