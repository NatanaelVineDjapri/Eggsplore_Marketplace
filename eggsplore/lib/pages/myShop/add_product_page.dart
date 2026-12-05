import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/widget/orders/order_widgets.dart';
import 'package:eggsplore/widget/shop_form_widgets.dart';
import 'package:eggsplore/service/product_service.dart';

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();

  File? _selectedImage;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedImage == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Pilih gambar produk terlebih dahulu.")),
        );
        return;
      }

      final Map<String, dynamic> productData = {
        "name": _nameController.text.trim(),
        "description": _descriptionController.text.trim(),
        "price": double.tryParse(_priceController.text.trim()) ?? 0,
        "stock": int.tryParse(_stockController.text.trim()) ?? 0,
      };

      try {
        final success = await ProductService.addProduct(
          productData: productData,
          imagePath: _selectedImage!.path,
        );

        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Produk berhasil ditambahkan!")),
          );
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Gagal menambahkan produk.")),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Terjadi kesalahan: $e")),
        );
      }
    }
  }

  Widget _section(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: orderAppBar(context, 'Tambah Produk'),
      bottomNavigationBar: StickySaveBar(
        label: 'Jual Produk',
        onPressed: _submitForm,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.only(top: 8, bottom: 16),
          children: [
            _section('Foto Produk', [
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 190,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.canvas,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _selectedImage == null
                          ? AppColors.primary
                          : AppColors.border,
                      width: 1.6,
                    ),
                    image: _selectedImage != null
                        ? DecorationImage(
                            image: FileImage(_selectedImage!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: _selectedImage == null
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 40,
                              color: AppColors.ink,
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Ketuk untuk memilih foto',
                              style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        )
                      : null,
                ),
              ),
            ]),
            _section('Informasi Produk', [
              TextFormField(
                controller: _nameController,
                decoration: shopFieldDecoration('Nama produk'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Isi nama produk' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: shopFieldDecoration('Deskripsi produk'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Isi deskripsi produk' : null,
              ),
            ]),
            _section('Harga & Stok', [
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: shopFieldDecoration('Harga', prefix: 'Rp '),
                validator: (v) => v == null || v.isEmpty ? 'Isi harga' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _stockController,
                keyboardType: TextInputType.number,
                decoration: shopFieldDecoration('Stok'),
                validator: (v) => v == null || v.isEmpty ? 'Isi stok' : null,
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
