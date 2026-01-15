import 'dart:typed_data'; 
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../logic/product_services.dart';

class ProductFormScreen extends StatefulWidget {
  final Map<String, dynamic>? product;
  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _productServices = ProductServices();
  
  Uint8List? _localImageBytes; 
  XFile? _pickedFile; 
  String? _selectedCategory;
  bool _isLoading = false;
  final List<String> _categories = ["Cup", "Cone", "Bread"];

  // Variabel untuk menyimpan pesan error masing-masing field
  String? _priceError;
  String? _stockError;

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _nameController.text = widget.product!['namaproduk'] ?? '';
      final rawHarga = widget.product!['harga'];
    // Konversi ke num dulu, lalu ke int untuk membuang desimal, baru ke string
    _priceController.text = (rawHarga is num) ? rawHarga.toInt().toString() : '0';
      _stockController.text = widget.product!['stok'].toString();
      _selectedCategory = widget.product!['kategori'];
    }
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _pickedFile = picked;
        _localImageBytes = bytes;
      });
    }
  }

  Future<void> _saveProduct() async {
    // Reset error terlebih dahulu
    setState(() {
      _priceError = null;
      _stockError = null;
    });

    bool hasError = false;

    // 1. Validasi Nama Produk & Kategori (Tetap pakai SnackBar karena hanya satu kolom)
    if (_nameController.text.trim().isEmpty || _selectedCategory == null) {
      _showSnackBar("Nama dan Kategori wajib diisi!");
      return;
    }

    // 2. Validasi Harga (Error muncul di bawah field)
    final priceString = _priceController.text.trim();
    final price = int.tryParse(priceString);
    if (priceString.isEmpty || price == null) {
      setState(() => _priceError = "Gunakan angka saja!");
      hasError = true;
    }

    // 3. Validasi Stok (Error muncul di bawah field)
    final stockString = _stockController.text.trim();
    final stock = int.tryParse(stockString);
    if (stockString.isEmpty || stock == null) {
      setState(() => _stockError = "Gunakan angka saja!");
      hasError = true;
    }

    // Jika ada error pada Harga atau Stok, batalkan simpan
    if (hasError) return;

    // 4. Validasi Gambar
    if (widget.product == null && _localImageBytes == null) {
      _showSnackBar("Silahkan tambahkan gambar produk!");
      return;
    }

    setState(() => _isLoading = true);

    try {
      String imageUrl = widget.product?['gambar'] ?? '';
      if (_pickedFile != null) {
        imageUrl = await _productServices.uploadImageWebMobile(_pickedFile!);
      }

      if (widget.product == null) {
        await _productServices.addProduct(
          _nameController.text.trim(), _selectedCategory!, price!, stock!, imageUrl
        );
      } else {
        await _productServices.updateProduct(
          widget.product!['id'], _nameController.text.trim(), _selectedCategory!, price!, stock!, imageUrl
        );
      }

      if (mounted) Navigator.pop(context); 

    } catch (e) {
      if (mounted) _showSnackBar("Gagal menyimpan: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 80,
        centerTitle: true,
        title: Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Text(
          widget.product == null ? "Tambah Produk" : "Edit Produk", 
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      ),
      leading: const Padding(
        padding: const EdgeInsets.only(top: 20), 
        child: const BackButton(),
      ),
    ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildImagePicker(), // box foto
                const SizedBox(height: 35),
                _buildField("Nama Produk", _nameController),
                const SizedBox(height: 20),
                _buildDropdown(),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start, // Agar error teks tidak menggeser posisi
                  children: [
                    Expanded(
                      child: _buildField(
                        "Harga", 
                        _priceController, 
                        hint: "Contoh: 15000", 
                        errorText: _priceError // Pasang error di sini
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildField(
                        "Stok", 
                        _stockController, 
                        errorText: _stockError // Pasang error di sini
                      ),
                    ),
                  ],
                ),
                const SizedBox(height:45),
                _buildSubmitButton(),
              ],
            ),
          ),
    );
  }

  // WIDGET HELPER FIELD DENGAN ERROR TEXT
  Widget _buildField(String label, TextEditingController controller, {String? hint, String? errorText}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryPink)),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            errorText: errorText, // Menampilkan teks merah di bawah field
            // Gaya border saat ada error
            errorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.red, width: 2),
              borderRadius: BorderRadius.circular(10),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.red, width: 2),
              borderRadius: BorderRadius.circular(10),
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: AppColors.primaryPink), 
              borderRadius: BorderRadius.circular(10)
            ),
          ),
        ),
      ],
    );
  }

  // --- Widget pendukung lainnya ---
  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 180, width: 180,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.primaryPink, width: 2),
          borderRadius: BorderRadius.circular(15),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: _localImageBytes != null 
            ? Image.memory(_localImageBytes!, fit: BoxFit.cover) 
            : (widget.product != null && widget.product!['gambar'] != null)
              ? Image.network(widget.product!['gambar'], fit: BoxFit.cover) 
              : const Icon(Icons.add_a_photo, color: AppColors.primaryPink, size: 50),
        ),
      ),
    );
  }

  Widget _buildDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Kategori", style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryPink)),
        DropdownButtonFormField<String>(
          value: _selectedCategory,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            enabledBorder: OutlineInputBorder(borderSide: const BorderSide(color: AppColors.primaryPink), borderRadius: BorderRadius.circular(10)),
          ),
          items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
          onChanged: (v) => setState(() => _selectedCategory = v),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryPink, shape: const StadiumBorder()),
        onPressed: _saveProduct,
        child: const Text("Simpan", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}