// //lib/Features/home/views/widgets/SearchCompany
// import 'package:flutter/material.dart';
// import 'package:sales_rep2/core/constants/colors.dart';
// import 'package:sales_rep2/core/constants/theme.dart';
//
// class SearchCompany extends StatefulWidget {
//   final double width;
//   final ValueChanged<String> onChanged;
//
//   const SearchCompany({
//     super.key,
//     this.width = double.infinity,
//     required this.onChanged,
//   });
//
//   @override
//   State<SearchCompany> createState() => _SearchCompanyState();
// }
//
// class _SearchCompanyState extends State<SearchCompany> {
//   final FocusNode _focusNode = FocusNode();
//   final TextEditingController _controller = TextEditingController();
//   bool _isFocused = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _focusNode.addListener(() {
//       setState(() {
//         _isFocused = _focusNode.hasFocus;
//       });
//     });
//   }
//
//   @override
//   void dispose() {
//     _focusNode.dispose();
//     _controller.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       behavior: HitTestBehavior.translucent,
//       onTap: () {
//         _focusNode.requestFocus();
//       },
//       child: Container(
//         height: 52,
//         width: widget.width,
//         padding: const EdgeInsets.symmetric(horizontal: 15),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(50),
//           border: Border.all(color: Colors.grey.shade200),
//         ),
//         child: Row(
//           children: [
//             const Icon(
//               Icons.search,
//               color: Colors.grey,
//               size: 25,
//             ),
//             const SizedBox(width: 10),
//             Expanded(
//               child: TextField(
//                 controller: _controller,
//                 focusNode: _focusNode,
//                 textAlign: TextAlign.end,
//                 onChanged: widget.onChanged,
//                 decoration: InputDecoration(
//                   hintText: _isFocused ? "" : "بحث",
//                   hintStyle: AppTheme.body.copyWith(fontSize: 14),
//                   border: InputBorder.none,
//                   isCollapsed: true,
//                 ),
//                 style:AppTheme.body.copyWith(fontSize: 14),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:sales_rep2/core/constants/theme.dart';

class SearchCompany extends StatefulWidget {
  final double width;
  final ValueChanged<String> onChanged;

  const SearchCompany({
    super.key,
    this.width = double.infinity,
    required this.onChanged,
  });

  @override
  State<SearchCompany> createState() => _SearchCompanyState();
}

class _SearchCompanyState extends State<SearchCompany> {
  final FocusNode _focusNode = FocusNode();
  final TextEditingController _controller = TextEditingController();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        _focusNode.requestFocus();
      },
      child: Container(
        height: 52,
        width: widget.width,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(
              color: Colors.grey.shade200
          ),
        ),
        child: Row(
          textDirection: TextDirection.rtl,
          children: [
            const Icon(
              Icons.search,
              color: Colors.grey,
              size: 25,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                onChanged: widget.onChanged,


                onTapOutside: (event) {
                  _focusNode.unfocus();
                },

                decoration: InputDecoration(
                  hintText: _isFocused ? "" : "بحث",
                  hintStyle: AppTheme.body.copyWith(fontSize: 14),
                  border: InputBorder.none,
                  isCollapsed: true,
                  alignLabelWithHint: true,
                ),
                style: AppTheme.body.copyWith(fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}