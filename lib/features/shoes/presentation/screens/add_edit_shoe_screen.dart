import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/shoe_provider.dart';

class AddEditShoeScreen extends StatefulWidget {
  final String? shoeUid;

  const AddEditShoeScreen({super.key, this.shoeUid});

  @override
  State<AddEditShoeScreen> createState() => _AddEditShoeScreenState();
}

class _AddEditShoeScreenState extends State<AddEditShoeScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _companyController = TextEditingController();
  final _categoryController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _imageUrlController = TextEditingController();

  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();
    if (widget.shoeUid != null) {
      _isEditMode = true;
      // load from provider
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final provider = context.read<ShoeProvider>();
        final idx = provider.shoes.indexWhere((s) => s.uid == widget.shoeUid);
        if (idx != -1) {
          final shoe = provider.shoes[idx];
          _nameController.text = shoe.name;
          _companyController.text = shoe.company;
          _categoryController.text = shoe.category;
          _priceController.text = shoe.price.toString();
          _stockController.text = shoe.stock.toString();
          _imageUrlController.text = shoe.imageUrl != null && shoe.imageUrl!.isNotEmpty ? shoe.imageUrl!.join(', ') : '';
        }
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _companyController.dispose();
    _categoryController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _saveShoe() async {
    if (_formKey.currentState!.validate()) {
      final provider = context.read<ShoeProvider>();
      
      final shoeData = {
        'name': _nameController.text.trim(),
        'company': _companyController.text.trim(),
        'category': _categoryController.text.trim(),
        'price': double.tryParse(_priceController.text) ?? 0.0,
        if (_imageUrlController.text.trim().isNotEmpty)
          'image_url': _imageUrlController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
        'published_at': DateTime.now().toIso8601String().split('T')[0],
        'stock': int.tryParse(_stockController.text) ?? 0,
      };

      if (_isEditMode) {
        final updatedShoe = await provider.updateShoe(widget.shoeUid!, shoeData);
        if (mounted) {
          if (updatedShoe != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Shoe updated successfully!')),
            );
            context.pop(); // Go back to detail page, or wherever it came from
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed: ${provider.errorMessage}')),
            );
          }
        }
      } else {
        final newShoe = await provider.createShoe(shoeData);
        if (mounted) {
          if (newShoe != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Shoe created successfully!')),
            );
            context.go('/home');
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed: ${provider.errorMessage}')),
            );
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Shoe' : 'Add New Shoe'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Shoe Name'),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _companyController,
                decoration: const InputDecoration(labelText: 'Company/Brand'),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(labelText: 'Category'),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      decoration: const InputDecoration(labelText: 'Price (\$)'),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _stockController,
                      decoration: const InputDecoration(labelText: 'Stock Quantity'),
                      keyboardType: TextInputType.number,
                      validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _imageUrlController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Image URLs (comma separated)',
                  hintText: 'https://..., https://...',
                ),
              ),
              const SizedBox(height: 32),
              Consumer<ShoeProvider>(
                builder: (context, provider, child) {
                  return ElevatedButton(
                    onPressed: provider.isLoading ? null : _saveShoe,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: provider.isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Text(
                            _isEditMode ? 'Update Shoe' : 'Create Shoe',
                            style: const TextStyle(fontSize: 16),
                          ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
