import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../Core/models/product.dart'; // Make sure to import GetX

class AddProductScreen extends StatefulWidget {
  final Function(Product)? onProductAdded;

  const AddProductScreen({Key? key, this.onProductAdded}) : super(key: key);

  @override
  _AddProductScreenState createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _thumbnailController = TextEditingController();

  List<String> _images = [];
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(StringTranslateExtension("addProduct").tr()),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.save),
            onPressed: _saveProduct,
            tooltip: StringTranslateExtension('saveProduct').tr(),
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Title
              _buildTextField(
                controller: _titleController,
                label: StringTranslateExtension('productTitle').tr(),
                hint: StringTranslateExtension('titleHint').tr(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return StringTranslateExtension('titleRequired').tr();
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              // Price
              _buildTextField(
                controller: _priceController,
                label: StringTranslateExtension('price').tr(),
                hint: StringTranslateExtension('priceHint').tr(),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return StringTranslateExtension('priceRequired').tr();
                  }
                  if (double.tryParse(value) == null) {
                    return StringTranslateExtension('priceInvalid').tr();
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              // Description
              _buildTextField(
                controller: _descriptionController,
                label: StringTranslateExtension('description').tr(),
                hint: StringTranslateExtension('descriptionHint').tr(),
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return StringTranslateExtension('descriptionRequired').tr();
                  }
                  if (value.length < 10) {
                    return StringTranslateExtension('descriptionTooShort').tr();
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              // Thumbnail URL
              _buildTextField(
                controller: _thumbnailController,
                label: StringTranslateExtension('thumbnail').tr(),
                hint: StringTranslateExtension('thumbnailHint').tr(),
              ),
              SizedBox(height: 8),
              _buildImagePreview(_thumbnailController.text, isThumbnail: true),
              SizedBox(height: 16),

              // Additional Images Section
              _buildImagesSection(),
              SizedBox(height: 24),

              // Save Button
              _buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType? keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
          ),
        ),
        SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          onChanged: (value) {
            if (controller == _thumbnailController) {
              setState(() {});
            }
          },
        ),
      ],
    );
  }

  Widget _buildImagePreview(String imageUrl, {bool isThumbnail = false}) {
    if (imageUrl.isEmpty) return SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isThumbnail ? StringTranslateExtension('thumbnailPreview').tr() : StringTranslateExtension('imagesPreview').tr(),
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
        SizedBox(height: 8),
        Container(
          width: double.infinity,
          height: 150,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey[200],
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.broken_image, color: Colors.grey, size: 40),
                      SizedBox(height: 8),
                      Text(
                        StringTranslateExtension('invalidImage').tr(),
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                );
              },
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 8),
                      Text(StringTranslateExtension('loadingImage').tr()),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImagesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              StringTranslateExtension('additionalImages').tr(),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
              ),
            ),
            Spacer(),
            IconButton(
              icon: Icon(Icons.add_photo_alternate, color: Theme.of(context).colorScheme.primary),
              onPressed: _addImageUrl,
              tooltip: StringTranslateExtension('addImageTooltip').tr(),
            ),
          ],
        ),
        SizedBox(height: 8),
        Text(
          StringTranslateExtension('addImageUrl').tr(),
          style: TextStyle(color: Colors.grey[600], fontSize: 14),
        ),
        SizedBox(height: 12),

        // List of additional images
        ..._images.asMap().entries.map((entry) {
          int index = entry.key;
          String imageUrl = entry.value;
          return Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: imageUrl,
                    decoration: InputDecoration(
                      hintText: StringTranslateExtension('imageUrlHint').tr(),
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    onChanged: (value) {
                      _images[index] = value;
                    },
                  ),
                ),
                SizedBox(width: 8),
                IconButton(
                  icon: Icon(Icons.remove_circle, color: Colors.red),
                  onPressed: () => _removeImage(index),
                  tooltip: StringTranslateExtension('remove').tr(),
                ),
              ],
            ),
          );
        }).toList(),

        // Show preview of all additional images
        if (_images.isNotEmpty) ...[
          SizedBox(height: 16),
          Text(
            StringTranslateExtension('imagesPreview').tr(),
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
          SizedBox(height: 8),
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _images.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: Container(
                    width: 100,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: _images[index].isEmpty
                          ? Container(
                        color: Colors.grey[200],
                        child: Icon(Icons.photo, color: Colors.grey),
                      )
                          : Image.network(
                        _images[index],
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[200],
                            child: Icon(Icons.broken_image, color: Colors.grey),
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _saveProduct,
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
          padding: EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isLoading
            ? Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ),
            SizedBox(width: 12),
            Text(StringTranslateExtension('saving').tr()),
          ],
        )
            : Text(
          StringTranslateExtension('saveProduct').tr(),
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  void _addImageUrl() {
    setState(() {
      _images.add('');
    });
  }

  void _removeImage(int index) {
    setState(() {
      _images.removeAt(index);
    });
  }

  void _saveProduct() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        // Generate a unique ID
        int newId = DateTime.now().millisecondsSinceEpoch;

        // Remove empty images
        List<String> validImages = _images.where((image) => image.isNotEmpty).toList();

        // Create new product
        Product newProduct = Product(
          id: newId,
          title: _titleController.text.trim(),
          price: double.parse(_priceController.text.trim()),
          description: _descriptionController.text.trim(),
          thumbnail: _thumbnailController.text.trim(),
          images: validImages.isNotEmpty ? validImages : null,
        );

        // Print details for debugging
        newProduct.printProductDetails();

        // Simulate API call delay
        await Future.delayed(Duration(seconds: 1));

        // Call callback if provided
        if (widget.onProductAdded != null) {
          widget.onProductAdded!(newProduct);
        }

        // Show success message and navigate back
        Get.snackbar(
          StringTranslateExtension('success').tr(),
          StringTranslateExtension('productAdded').tr(),
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        Get.back(result: newProduct);

      } catch (e) {
        Get.snackbar(
          StringTranslateExtension('error').tr(),
          '${StringTranslateExtension('errorAdding').tr()}: $e',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _thumbnailController.dispose();
    super.dispose();
  }
}