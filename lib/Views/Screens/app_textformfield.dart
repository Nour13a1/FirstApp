import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AppTextformfield extends StatefulWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final bool ispassword;
  final String? Function(String?)? validator; // Add validator parameter
  final TextInputType? keyboardType; // Add keyboardType parameter

  const AppTextformfield({
    Key? key,
    required this.label,
    this.hint,
    this.ispassword = false,
    this.controller,
    this.validator, // Add validator here
    this.keyboardType, // Add keyboardType here
  }) : super(key: key);

  @override
  _AppTextformfieldState createState() => _AppTextformfieldState();
}

class _AppTextformfieldState extends State<AppTextformfield> {
  bool _obscureText = true;
  late TextEditingController _internalController;

  @override
  void initState() {
    super.initState();
    // Use provided controller or create internal one
    _internalController = widget.controller ?? TextEditingController();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _internalController, // Use the controller
      obscureText: widget.ispassword ? _obscureText : false,
      keyboardType: widget.keyboardType, // Use keyboardType
      validator: widget.validator, // Add validator here
      decoration: InputDecoration(
        label: Text(widget.label),
        hintText: widget.hint,
        suffixIcon: widget.ispassword == true
            ? IconButton(
          icon: Icon(
            _obscureText ? Icons.visibility_off : Icons.visibility,
            color: Colors.grey,
          ),
          onPressed: () {
            setState(() {
              _obscureText = !_obscureText;
            });
          },
        )
            : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  @override
  void dispose() {
    // Only dispose the internal controller, not external ones
    if (widget.controller == null) {
      _internalController.dispose();
    }
    super.dispose();
  }
}