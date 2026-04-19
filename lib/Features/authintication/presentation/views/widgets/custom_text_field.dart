import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final String? label;
  final TextInputType keyboardType;
  final bool isPassword;
  final bool isPhone;
  final FormFieldValidator<String>? validator;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;

  const CustomTextField({
    Key? key,
    required this.controller,
    required this.hint,
    this.label,
    this.keyboardType = TextInputType.text,
    this.isPassword = false,
    this.isPhone = false,
    this.validator,
    this.inputFormatters,
    this.maxLength,
  }) : super(key: key);

  @override
  _CustomTextFieldState createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool obscure = true;

  // كل الـ borders نفس اللون لثبات الشكل حتى عند الخطأ
  OutlineInputBorder _border() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(
        color: Colors.grey, // نفس اللون دائمًا
        width: 1.0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: widget.isPassword ? obscure : false,
      validator: widget.validator,
      keyboardType: widget.keyboardType,
      cursorColor: Colors.grey.shade600, // المؤشر فضي
      inputFormatters: widget.inputFormatters ??
          (widget.maxLength != null
              ? [LengthLimitingTextInputFormatter(widget.maxLength)]
              : null),
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        enabledBorder: _border(),
        focusedBorder: _border(),
        border: _border(),
        errorBorder: _border(), // البوردر لا يتغير عند الخطأ
        focusedErrorBorder: _border(), // نفس الشيء عند التركيز والخطأ
        hintStyle: const TextStyle(
          color: Color(0xFF7C7C7C),
          fontWeight: FontWeight.w400,
          fontSize: 14,
        ),
        suffixIcon: widget.isPhone
            ? const Icon(FontAwesomeIcons.phone, size: 16)
            : widget.isPassword
            ? IconButton(
          icon: FaIcon(
            obscure
                ? FontAwesomeIcons.eyeSlash
                : FontAwesomeIcons.eye,
            size: 17,
          ),
          onPressed: () {
            setState(() {
              obscure = !obscure;
            });
          },
        )
            : null,
      ),
    );
  }
}