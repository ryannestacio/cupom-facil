import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class GerarPdfPage extends StatefulWidget {
  const GerarPdfPage({Key? key}) : super(key: key);

  @override
  State<GerarPdfPage> createState() => _GerarPdfPageState();
}

class _GerarPdfPageState extends State<GerarPdfPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _descricaoController = TextEditingController();
  final TextEditingController _valorController = TextEditingController();
  final TextEditingController _dataController = TextEditingController();
  final TextEditingController _obsController = TextEditingController();

  // Novos campos para produtos/serviços
  final TextEditingController _itemNomeController = TextEditingController();
  final TextEditingController _itemValorController = TextEditingController();
  final List<Map<String, String>> _itens = [];

  @override
  void dispose() {
    _nomeController.dispose();
    _descricaoController.dispose();
    _valorController.dispose();
    _dataController.dispose();
    _obsController.dispose();
    _itemNomeController.dispose();
    _itemValorController.dispose();
    super.dispose();
  }

  void _adicionarItem() {
    final nome = _itemNomeController.text.trim();
    final valor = _itemValorController.text.trim().replaceAll(',', '.');
    final valorDouble = double.tryParse(valor);
    if (nome.isNotEmpty && valorDouble != null && valorDouble > 0) {
      setState(() {
        _itens.add({'nome': nome, 'valor': valorDouble.toStringAsFixed(2)});
        _itemNomeController.clear();
        _itemValorController.clear();
      });
    }
  }

  double get _valorTotal {
    double total = 0.0;
    for (var item in _itens) {
      final valor = double.tryParse(item['valor'] ?? '0') ?? 0;
      total += valor;
    }
    return total;
  }

  Future<Uint8List> _gerarPdf() async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return _layoutCupom();
        },
      ),
    );
    return pdf.save();
  }

  pw.Widget _layoutCupom() {
    return pw.Container(
      padding: const pw.EdgeInsets.all(24),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Center(
            child: pw.Text(
              'CUPOM DE SERVIÇO',
              style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Divider(),
          pw.SizedBox(height: 16),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Cliente:',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
              pw.Text(_nomeController.text),
            ],
          ),
          pw.SizedBox(height: 8),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Data:',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
              pw.Text(_dataController.text),
            ],
          ),
          pw.SizedBox(height: 8),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Valor Total:',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
              pw.Text('R\$ ${_valorTotal.toStringAsFixed(2)}'),
            ],
          ),
          pw.SizedBox(height: 16),
          if (_itens.isNotEmpty) ...[
            pw.Text(
              'Produtos/Serviços:',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.Table(
              border: pw.TableBorder.all(),
              children: [
                pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(4),
                      child: pw.Text(
                        'Item',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(4),
                      child: pw.Text(
                        'Valor',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                ..._itens.map(
                  (item) => pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(4),
                        child: pw.Text(item['nome'] ?? ''),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(4),
                        child: pw.Text(
                          'R\$ ${(item['valor'] ?? '').replaceAll('.', ',')}',
                        ),
                      ),
                    ],
                  ),
                ),
                pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(4),
                      child: pw.Text(
                        'Total',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(4),
                      child: pw.Text(
                        'R\$ ${_valorTotal.toStringAsFixed(2)}',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 16),
          ],
          pw.Text(
            'Descrição:',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.Text(_descricaoController.text),
          if (_obsController.text.isNotEmpty) ...[
            pw.SizedBox(height: 12),
            pw.Text(
              'Observações:',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(_obsController.text),
          ],
          pw.SizedBox(height: 32),
          pw.Divider(),
          pw.SizedBox(height: 24),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Assinatura:',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
              //pw.Text('____________________________'),
            ],
          ),
          pw.SizedBox(height: 32),
          pw.Divider(),
          pw.Center(
            child: pw.Column(
              children: [
                pw.Text(
                  'Cupom gerado por Cupom Fácil',
                  style: pw.TextStyle(fontSize: 10, color: PdfColors.grey),
                ),
                pw.Text(
                  'Desenvolvido por: (82) 9 8219-9052',
                  style: pw.TextStyle(fontSize: 10, color: PdfColors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _compartilharPdf(Uint8List pdfData) async {
    try {
      final directory = await getTemporaryDirectory();
      final file = File(
        '${directory.path}/cupom_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );
      await file.writeAsBytes(pdfData);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Cupom de Serviço - ${_nomeController.text}',
        subject: 'Cupom de Serviço',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao compartilhar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _onGerarPdf() async {
    if (_formKey.currentState!.validate()) {
      if (_itens.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Adicione pelo menos um produto ou serviço!'),
          ),
        );
        return;
      }
      final pdfData = await _gerarPdf();

      // Mostrar diálogo com opções
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Cupom Gerado'),
            content: const Text('O que você gostaria de fazer com o cupom?'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Printing.layoutPdf(onLayout: (format) async => pdfData);
                },
                child: const Text('Visualizar'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _compartilharPdf(pdfData);
                },
                child: const Text('Compartilhar'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Printing.layoutPdf(onLayout: (format) async => pdfData);
                  _compartilharPdf(pdfData);
                },
                child: const Text('Ambos'),
              ),
            ],
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Gradiente no topo
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 48, bottom: 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF7B1FA2), Color(0xFF512DA8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
            child: Column(
              children: const [
                Icon(Icons.receipt_long, color: Colors.white, size: 48),
                SizedBox(height: 8),
                Text(
                  'Gerar PDF do Cupom',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nomeController,
                      decoration: const InputDecoration(
                        labelText: 'Nome do Cliente',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Informe o nome do cliente'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descricaoController,
                      decoration: const InputDecoration(
                        labelText: 'Descrição',
                        prefixIcon: Icon(Icons.description_outlined),
                      ),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Informe a descrição'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _dataController,
                      decoration: const InputDecoration(
                        labelText: 'Data',
                        prefixIcon: Icon(Icons.date_range_outlined),
                      ),
                      onTap: () async {
                        FocusScope.of(context).requestFocus(FocusNode());
                        DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          _dataController.text =
                              '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
                        }
                      },
                      readOnly: true,
                      validator: (value) => value == null || value.isEmpty
                          ? 'Informe a data'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _obsController,
                      decoration: const InputDecoration(
                        labelText: 'Observações (opcional)',
                        prefixIcon: Icon(Icons.notes_outlined),
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Adicionar Produto/Serviço',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Color(0xFF512DA8),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _itemNomeController,
                            decoration: const InputDecoration(
                              hintText: 'Nome do item',
                              prefixIcon: Icon(Icons.shopping_bag_outlined),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 100,
                          child: TextField(
                            controller: _itemValorController,
                            decoration: const InputDecoration(
                              hintText: 'Valor',
                              prefixIcon: Icon(Icons.attach_money_outlined),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.add_circle,
                            color: Color(0xFF7B1FA2),
                            size: 32,
                          ),
                          onPressed: _adicionarItem,
                        ),
                      ],
                    ),
                    if (_itens.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 12),
                          const Text(
                            'Itens adicionados:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          ..._itens.map(
                            (item) => Card(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              child: ListTile(
                                leading: const Icon(
                                  Icons.check_circle_outline,
                                  color: Color(0xFF512DA8),
                                ),
                                title: Text(item['nome'] ?? ''),
                                trailing: Text(
                                  'R\$ ${item['valor'] ?? ''}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 32),
                    ElevatedButton.icon(
                      onPressed: _onGerarPdf,
                      icon: const Icon(Icons.picture_as_pdf),
                      label: const Text('Gerar e Compartilhar PDF'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        backgroundColor: const Color(0xFF7B1FA2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        elevation: 4,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
