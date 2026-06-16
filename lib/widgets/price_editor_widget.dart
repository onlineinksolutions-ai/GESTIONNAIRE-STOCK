import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/app_constants.dart';

class PriceEditorWidget extends StatefulWidget {
  final double currentPriceTaxIncl;
  final bool isUpdating;
  final void Function(double newPriceTaxIncl) onUpdate;

  const PriceEditorWidget({
    super.key,
    required this.currentPriceTaxIncl,
    required this.isUpdating,
    required this.onUpdate,
  });

  @override
  State<PriceEditorWidget> createState() => _PriceEditorWidgetState();
}

class _PriceEditorWidgetState extends State<PriceEditorWidget> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentPriceTaxIncl.toStringAsFixed(2));
  }

  @override
  void didUpdateWidget(PriceEditorWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentPriceTaxIncl != widget.currentPriceTaxIncl) {
      _controller.text = widget.currentPriceTaxIncl.toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text  = _controller.text.trim().replaceAll(',', '.');
    final value = double.tryParse(text);
    if (value == null || value < 0) return;
    widget.onUpdate(value);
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
                Text('Prix TTC', style: Theme.of(context).textTheme.titleMedium),
                if (widget.isUpdating)
                  const SizedBox(width: 18, height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              AppConstants.formatPrice(widget.currentPriceTaxIncl),
              style: const TextStyle(
                  fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
            const SizedBox(height: 4),
            Text('TVA incluse · conversion HT automatique',
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Nouveau prix TTC',
                    suffixText: AppConstants.currency,
                  ),
                  onSubmitted: (_) => _submit(),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: widget.isUpdating ? null : _submit,
                child: const Text('Valider'),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
