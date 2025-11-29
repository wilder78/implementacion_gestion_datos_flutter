import 'package:flutter/material.dart';

class AddToCartButton extends StatelessWidget {
  final bool isAddingToCart;
  final VoidCallback onAddToCart;

  const AddToCartButton({
    super.key,
    required this.isAddingToCart,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: ElevatedButton(
        onPressed: isAddingToCart ? null : onAddToCart,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.deepOrange,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: EdgeInsets.zero,
        ),
        child: isAddingToCart
            ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart, size: 13),
                  SizedBox(width: 4),
                  Text(
                    'Añadir',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
      ),
    );
  }
}


// // widgets/widgets_product_list/add_to_cart_button.dart

// import 'package:flutter/material.dart';

// class AddToCartButton extends StatelessWidget {
//   final bool isAddingToCart;
//   final VoidCallback onAddToCart;

//   const AddToCartButton({
//     super.key,
//     required this.isAddingToCart,
//     required this.onAddToCart,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       height: 32,
//       child: ElevatedButton(
//         onPressed: isAddingToCart ? null : onAddToCart,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: Colors.deepOrange,
//           foregroundColor: Colors.white,
//           elevation: 0,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(8),
//           ),
//           padding: EdgeInsets.zero,
//         ),
//         child: isAddingToCart
//             ? const SizedBox(
//                 width: 14,
//                 height: 14,
//                 child: CircularProgressIndicator(
//                   strokeWidth: 2,
//                   valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                 ),
//               )
//             : const Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(Icons.shopping_cart, size: 13),
//                   SizedBox(width: 4),
//                   Text(
//                     'Añadir',
//                     style: TextStyle(
//                       fontSize: 11,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ],
//               ),
//       ),
//     );
//   }
// }