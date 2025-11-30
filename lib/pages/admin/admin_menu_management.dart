import 'package:flutter/material.dart';
import '../../services/menu_service.dart';
import '../../models/menu_model.dart';

class AdminMenuManagement extends StatefulWidget {
  @override
  _AdminMenuManagementState createState() => _AdminMenuManagementState();
}

class _AdminMenuManagementState extends State<AdminMenuManagement> {
  final MenuService _menuService = MenuService();
  final _formKey = GlobalKey<FormState>();
  
  List<Menu> _menus = [];
  bool _isLoading = true;
  bool _isAdding = false;
  
  // Form controllers
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _categoryController = TextEditingController(text: 'Makanan');

  @override
  void initState() {
    super.initState();
    _loadMenus();
  }

  Future<void> _loadMenus() async {
    try {
      final menus = await _menuService.getMenus();
      setState(() {
        _menus = menus;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showError('Gagal memuat menu: $e');
    }
  }

  Future<void> _addMenu() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isAdding = true;
    });

    try {
      final newMenu = Menu(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        price: double.parse(_priceController.text),
        imageUrl: _getPlaceholderImage(_categoryController.text),
        isAvailable: true,
        category: _categoryController.text.trim(),
        createdAt: DateTime.now(),
      );

      await Future.delayed(Duration(seconds: 1));
      
      setState(() {
        _menus.insert(0, newMenu);
      });
      
      _resetForm();
      _showSuccess('Menu "${newMenu.name}" berhasil ditambahkan!');
    } catch (e) {
      _showError('Gagal menambahkan menu: $e');
    } finally {
      setState(() {
        _isAdding = false;
      });
    }
  }

  String _getPlaceholderImage(String category) {
    switch (category.toLowerCase()) {
      case 'makanan':
        return 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=300&h=200&fit=crop';
      case 'minuman':
        return 'https://images.unsplash.com/photo-1544145945-f90425340c7e?w=300&h=200&fit=crop';
      case 'snack':
        return 'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?w=300&h=200&fit=crop';
      default:
        return 'https://images.unsplash.com/photo-1565299624946-b28f40a0ca4b?w=300&h=200&fit=crop';
    }
  }

  void _resetForm() {
    _formKey.currentState!.reset();
    _nameController.clear();
    _descriptionController.clear();
    _priceController.clear();
    _categoryController.text = 'Makanan';
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 3),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _toggleMenuAvailability(int index) {
    setState(() {
      _menus[index] = Menu(
        id: _menus[index].id,
        name: _menus[index].name,
        description: _menus[index].description,
        price: _menus[index].price,
        imageUrl: _menus[index].imageUrl,
        isAvailable: !_menus[index].isAvailable,
        category: _menus[index].category,
        createdAt: _menus[index].createdAt,
      );
    });
    
    _showSuccess('Status "${_menus[index].name}" diubah!');
  }

  void _deleteMenu(int index) {
    final menuName = _menus[index].name;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Hapus Menu'),
        content: Text('Apakah Anda yakin ingin menghapus menu "$menuName"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('BATAL'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _menus.removeAt(index);
              });
              Navigator.pop(context);
              _showSuccess('Menu "$menuName" berhasil dihapus!');
            },
            child: Text('HAPUS', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Kelola Menu'),
          backgroundColor: Colors.blue[800],
          bottom: TabBar(
            indicatorColor: Colors.white,
            labelStyle: TextStyle(fontWeight: FontWeight.bold),
            tabs: [
              Tab(icon: Icon(Icons.list_alt), text: 'Daftar Menu (${_menus.length})'),
              Tab(icon: Icon(Icons.add_circle), text: 'Tambah Menu'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildMenuList(),
            _buildAddMenuForm(),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuList() {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _loadMenus,
      child: _menus.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.restaurant_menu, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Belum ada menu',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: _menus.length,
              itemBuilder: (context, index) {
                final menu = _menus[index];
                return Card(
                  margin: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      radius: 25,
                      backgroundImage: NetworkImage(menu.imageUrl),
                      backgroundColor: Colors.grey[200],
                    ),
                    title: Text(
                      menu.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Rp ${menu.price.toInt()}'),
                        Text(
                          '${menu.category} • ${menu.isAvailable ? 'Tersedia' : 'Tidak Tersedia'}',
                          style: TextStyle(
                            fontSize: 12,
                            color: menu.isAvailable ? Colors.green : Colors.red,
                          ),
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Switch(
                          value: menu.isAvailable,
                          onChanged: (value) => _toggleMenuAvailability(index),
                          activeColor: Colors.green,
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteMenu(index),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildAddMenuForm() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            // Preview Gambar
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      'Preview Gambar Menu',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    Container(
                      height: 150,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey[100],
                      ),
                      child: Image.network(
                        _getPlaceholderImage(_categoryController.text),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            
            // Nama Menu
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Nama Menu *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.restaurant_menu),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Harap masukkan nama menu';
                }
                return null;
              },
            ),
            SizedBox(height: 16),
            
            // Deskripsi
            TextFormField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: 'Deskripsi Menu *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 3,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Harap masukkan deskripsi menu';
                }
                return null;
              },
            ),
            SizedBox(height: 16),
            
            // Harga dan Kategori
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _priceController,
                    decoration: InputDecoration(
                      labelText: 'Harga *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.attach_money),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Harap masukkan harga';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Harap masukkan angka yang valid';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  flex: 1,
                  child: TextFormField(
                    controller: _categoryController,
                    decoration: InputDecoration(
                      labelText: 'Kategori *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.category),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Harap masukkan kategori';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: 24),
            
            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isAdding ? null : _addMenu,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                ),
                child: _isAdding
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text(
                        'TAMBAH MENU',
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _categoryController.dispose();
    super.dispose();
  }
}