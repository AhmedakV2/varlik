import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/market.dart';
import '../theme/app_theme.dart';

class TransactionSheet extends StatefulWidget {
  const TransactionSheet({super.key});

  @override
  State<TransactionSheet> createState() => _TransactionSheetState();
}

enum _Side { buy, sell }

class _TransactionSheetState extends State<TransactionSheet> {
  final _form = GlobalKey<FormState>();
  final _quantity = TextEditingController();
  final _unitPrice = TextEditingController();
  _Side _side = _Side.buy;
  MarketAsset? _asset;
  String? _preview;

  @override
  void dispose() {
    _quantity.dispose();
    _unitPrice.dispose();
    super.dispose();
  }

  String? _validateNumber(String? input) {
    final text = input?.trim() ?? '';
    final value = RegExp(r'^\d+(?:[.,]\d+)?$').hasMatch(text)
        ? double.tryParse(text.replaceAll(',', '.'))
        : null;
    return value != null && value.isFinite && value > 0
        ? null
        : 'Sıfırdan büyük bir sayı gir.';
  }

  void _showPreview() {
    if (!(_form.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final format = NumberFormat('0.########', 'tr_TR');
    String display(TextEditingController controller) => format.format(
      double.parse(controller.text.trim().replaceAll(',', '.')),
    );
    final asset = _asset!;
    setState(() {
      _preview =
          '${_side == _Side.buy ? 'Alış' : 'Satış'} · ${asset.name}\n'
          '${display(_quantity)} ${asset.unit} · Birim fiyat ₺${display(_unitPrice)}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppTheme.maxWidth),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Form(
                key: _form,
                onChanged: () {
                  if (_preview != null) setState(() => _preview = null);
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'İşlem ekle',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 6),
                    const Text('Bu sürümde işlemler önizlenebilir.'),
                    const SizedBox(height: 16),
                    SegmentedButton<_Side>(
                      segments: const [
                        ButtonSegment(
                          value: _Side.buy,
                          label: Text('Alış'),
                          icon: Icon(Icons.south_west_rounded),
                        ),
                        ButtonSegment(
                          value: _Side.sell,
                          label: Text('Satış'),
                          icon: Icon(Icons.north_east_rounded),
                        ),
                      ],
                      selected: {_side},
                      onSelectionChanged: (selection) => setState(() {
                        _side = selection.single;
                        _preview = null;
                      }),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<MarketAsset>(
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Varlık'),
                      items: [
                        for (final asset in marketAssets)
                          DropdownMenuItem(
                            value: asset,
                            child: Text(
                              asset.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (asset) => setState(() => _asset = asset),
                      validator: (asset) =>
                          asset == null ? 'Bir varlık seç.' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _quantity,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: _validateNumber,
                      decoration: InputDecoration(
                        labelText: _asset == null
                            ? 'Miktar'
                            : 'Miktar (${_asset!.unit})',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _unitPrice,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: _validateNumber,
                      decoration: const InputDecoration(
                        labelText: 'Birim fiyat (TL)',
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _showPreview,
                      child: const Text('İşlemi önizle'),
                    ),
                    if (_preview case final preview?) ...[
                      const SizedBox(height: 12),
                      Text(
                        preview,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
