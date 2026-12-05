import 'package:flutter/material.dart';
import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/widget/orders/order_widgets.dart';
import 'package:eggsplore/widget/shop_form_widgets.dart';
import 'package:eggsplore/model/shop.dart'; // Pastikan path import ini benar
import 'package:eggsplore/service/shop_service.dart';// Pastikan path ini benar (services vs service)
import 'package:intl/intl.dart';

class ModifyShopInfoPage extends StatefulWidget {
  // Constructor tidak lagi memerlukan shopId
  const ModifyShopInfoPage({super.key});

  @override
  State<ModifyShopInfoPage> createState() => _ModifyShopInfoPageState();
}

class _ModifyShopInfoPageState extends State<ModifyShopInfoPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  
  Shop? _currentShop; 

  @override
  void initState() {
    super.initState();
    _fetchShopData();
  }

  Future<void> _fetchShopData() async {
    Shop? shop = await ShopService.getMyShop(); 
    
    if (shop != null && mounted) {
      setState(() {
        _currentShop = shop; 
        _nameController.text = shop.name;
        _descriptionController.text = shop.description;
        _addressController.text = shop.address;
        _dateController.text = DateFormat('d MMMM yyyy').format(shop.createdAt);
        _isLoading = false;
      });
    } else {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Could not find your shop data.")),
        );
        Navigator.of(context).pop(); 
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate() && !_isSaving && _currentShop != null) {
      setState(() {
        _isSaving = true;
      });

      final Map<String, dynamic> shopData = {
        "name": _nameController.text.trim(),
        "description": _descriptionController.text.trim(),
        "address": _addressController.text.trim(),
      };

      bool success = await ShopService.updateShop(_currentShop!.id, shopData);

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Shop info updated successfully!")),
          );
          Navigator.of(context).pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Failed to update shop info.")),
          );
        }

        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: orderAppBar(context, 'Edit Info Toko'),
      bottomNavigationBar: _isLoading
          ? null
          : StickySaveBar(
              label: 'Simpan Perubahan',
              loading: _isSaving,
              onPressed: _submitForm,
            ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.only(top: 8, bottom: 16),
                children: [
                  Container(
                    color: AppColors.surface,
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Informasi Toko',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _nameController,
                          decoration: shopFieldDecoration('Nama toko'),
                          validator: (v) =>
                              v == null || v.isEmpty ? 'Isi nama toko' : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _descriptionController,
                          maxLines: 4,
                          decoration: shopFieldDecoration('Deskripsi toko'),
                          validator: (v) => v == null || v.isEmpty
                              ? 'Isi deskripsi toko'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _addressController,
                          maxLines: 2,
                          decoration: shopFieldDecoration('Alamat toko'),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _dateController,
                          readOnly: true,
                          style: const TextStyle(color: AppColors.muted),
                          decoration: shopFieldDecoration('Tanggal dibuat'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
