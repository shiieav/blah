import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/screens/admin_order_screen.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});
  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  final _formKey = GlobalKey<FormState>();

  // 2. Controllers for each text field
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageUrlController = TextEditingController();

  bool _isLoading = false;
  bool _seeding = false;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _seedSampleProducts() async {
    if (_seeding) return;
    setState(() => _seeding = true);
    try {
      final samples = [
        {
          'name': 'Estate Reserve Cabernet Sauvignon',
          'description': 'Blackcurrant, cedar, dark chocolate. Full-bodied red.',
          'price': 1499.0,
          'imageUrl': 'https://images.unsplash.com/photo-1514361892635-6b07e31e75a0?q=80&w=1200&auto=format&fit=crop',
        },
        {
          'name': 'Napa Valley Merlot',
          'description': 'Ripe plum, mocha and velvety tannins.',
          'price': 1299.0,
          'imageUrl': 'https://images.unsplash.com/photo-1541558869434-2840d308329a?q=80&w=1200&auto=format&fit=crop',
        },
        {
          'name': 'Sonoma Pinot Noir',
          'description': 'Cherry, raspberry and subtle spice notes.',
          'price': 1399.0,
          'imageUrl': 'https://images.unsplash.com/photo-1542442828-2872251f0d4b?q=80&w=1200&auto=format&fit=crop',
        },
        {
          'name': 'Sancerre Sauvignon Blanc',
          'description': 'Crisp citrus, flinty minerality, refreshing finish.',
          'price': 1199.0,
          'imageUrl': 'https://images.unsplash.com/photo-1497534446932-c925b458314e?q=80&w=1200&auto=format&fit=crop',
        },
        {
          'name': 'Chablis Premier Cru',
          'description': 'Green apple, lemon zest, chalky finish.',
          'price': 1899.0,
          'imageUrl': 'https://images.unsplash.com/photo-1532713930834-5b6b93f1c9a7?q=80&w=1200&auto=format&fit=crop',
        },
        {
          'name': 'Prosecco Extra Dry',
          'description': 'Lively bubbles with pear and white flowers.',
          'price': 899.0,
          'imageUrl': 'https://images.unsplash.com/photo-1603052875280-676a9ed2b513?q=80&w=1200&auto=format&fit=crop',
        },
        {
          'name': 'Champagne Brut',
          'description': 'Toasty brioche, citrus and fine mousse.',
          'price': 3499.0,
          'imageUrl': 'https://images.unsplash.com/photo-1519659528534-7fd733a832a0?q=80&w=1200&auto=format&fit=crop',
        },
        {
          'name': 'Single Malt Scotch 12YO',
          'description': 'Honey, vanilla, gentle oak and heather.',
          'price': 2599.0,
          'imageUrl': 'https://images.unsplash.com/photo-1516594798947-e65505dbb29d?q=80&w=1200&auto=format&fit=crop',
        },
        {
          'name': 'Small Batch Bourbon',
          'description': 'Caramel, spice, and charred oak richness.',
          'price': 1999.0,
          'imageUrl': 'https://images.unsplash.com/photo-1516744096552-aec945acef07?q=80&w=1200&auto=format&fit=crop',
        },
        {
          'name': 'Reposado Tequila',
          'description': 'Agave sweetness with vanilla and oak.',
          'price': 1490.0,
          'imageUrl': 'https://images.unsplash.com/photo-1610398752807-a2fd6774d3bb?q=80&w=1200&auto=format&fit=crop',
        },
        {
          'name': 'London Dry Gin',
          'description': 'Juniper-forward with citrus and botanicals.',
          'price': 1190.0,
          'imageUrl': 'https://images.unsplash.com/photo-1569758264760-d9dcb6d1b7fd?q=80&w=1200&auto=format&fit=crop',
        },
        {
          'name': 'Artisanal Dark Rum',
          'description': 'Molasses, tropical fruit and baking spices.',
          'price': 1390.0,
          'imageUrl': 'https://images.unsplash.com/photo-1548705085-101177834f47?q=80&w=1200&auto=format&fit=crop',
        },
      ];

      final batch = _firestore.batch();
      for (final p in samples) {
        final ref = _firestore.collection('products').doc();
        batch.set(ref, {
          ...p,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Seeded ${samples.length} products.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Seeding failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _seeding = false);
    }
  }

  Future<void> _uploadProduct() async {
    // 1. First, check if all form fields are valid
    if (!_formKey.currentState!.validate()) {
      return; // If not, do nothing
    }

    // 2. Show the loading spinner
    setState(() {
      _isLoading = true;
    });

    try {
      // 3. Get the text from our URL controller
      String imageUrl = _imageUrlController.text.trim();

      // 4. Add the data to a new 'products' collection
      await _firestore.collection('products').add({
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        // 5. Try to parse the price text as a number
        'price': double.tryParse(_priceController.text.trim()) ?? 0.0,
        'imageUrl': imageUrl, // 6. Save the URL string
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 7. If successful, show a confirmation message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product uploaded successfully!')),
      );

      // 8. Clear all the text fields
      _formKey.currentState!.reset();
      _nameController.clear();
      _descriptionController.clear();
      _priceController.clear();
      _imageUrlController.clear();
    } catch (e) {
      // 9. If something went wrong, show an error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to upload product: $e')),
      );
    } finally {
      // 10. ALWAYS hide the loading spinner
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.list_alt),
                label: const Text('Manage All Orders'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 16),
                ),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const AdminOrderScreen(),
                    ),
                  );
                },
              ),
              const Divider(height: 30, thickness: 1),
              const Text(
                'Add New Product',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _imageUrlController,
                      decoration: const InputDecoration(labelText: 'Image URL'),
                      keyboardType: TextInputType.url,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter an image URL';
                        }
                        if (!value.startsWith('http')) {
                          return 'Please enter a valid URL (e.g., http://...)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Product Name'),
                      validator: (value) => value == null || value.isEmpty ? 'Please enter a name' : null,
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(labelText: 'Description'),
                      maxLines: 3,
                      validator: (value) => value == null || value.isEmpty ? 'Please enter a description' : null,
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _priceController,
                      decoration: const InputDecoration(labelText: 'Price'),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a price';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Please enter a valid number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: _isLoading ? null : _uploadProduct,
                      child: _isLoading
                          ? const CircularProgressIndicator()
                          : const Text('Upload Product'),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      icon: _seeding
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.library_add),
                      onPressed: _seeding ? null : _seedSampleProducts,
                      label: const Text('Seed Sample Products'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}