import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Bloc d'édition rapide du stock avec boutons +/- et saisie manuelle.
class StockEditorWidget extends StatefulWidget {
  final int currentQuantity;
  final bool isUpdating;
  final void Function(String mode, int value) onUpdate;

  const StockEditorWidget({
    super.key,
    required this.currentQuantity,
    required this.isUpdating,
    required this.onUpdate,
  });

  @override
  State<StockEditorWidget> createState() => _StockEditorWidgetState();
}

class _StockEditorWidgetState extends State<StockEditorWidget> {
  final _manualController = TextEditingController();

  @override
  void dispose() {
    _manualController.dispose();
    super.dispose();
  }

  void _submitManual() {
    final text = _manualController.text.trim();
    if (text.isEmpty) return;
    final value = int.tryParse(text);
    if (value == null || value < 0) return;
    widget.onUpdate('absolute', value);
    _manualController.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Stock actuel', style: Theme.of(context).textTheme.titleMedium),
                if (widget.isUpdating)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.currentQuantity}',
              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            Text('Retirer', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Row(
              children: [
                _quickButton('-1', () => widget.onUpdate('delta', -1), StockButtonStyle.minus),
                const SizedBox(width: 8),
                _quickButton('-5', () => widget.onUpdate('delta', -5), StockButtonStyle.minus),
                const SizedBox(width: 8),
                _quickButton('-10', () => widget.onUpdate('delta', -10), StockButtonStyle.minus),
              ],
            ),
            const SizedBox(height: 12),
            Text('Ajouter', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Row(
              children: [
                _quickButton('+1', () => widget.onUpdate('delta', 1), StockButtonStyle.plus),
                const SizedBox(width: 8),
                _quickButton('+5', () => widget.onUpdate('delta', 5), StockButtonStyle.plus),
                const SizedBox(width: 8),
                _quickButton('+10', () => widget.onUpdate('delta', 10), StockButtonStyle.plus),
              ],
            ),
            const SizedBox(height: 16),
            Text('Définir une quantité précise', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _manualController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: 'Nouvelle quantité',
                    ),
                    onSubmitted: (_) => _submitManual(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: widget.isUpdating ? null : _submitManual,
                  child: const Text('OK'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickButton(String label, VoidCallback onPressed, ButtonStyle style) {
    return Expanded(
      child: ElevatedButton(
        onPressed: widget.isUpdating ? null : onPressed,
        style: style,
        child: Text(label),
      ),
    );
  }
}
