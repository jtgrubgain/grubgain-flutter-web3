import 'package:flutter/material.dart';

void showErrorSnackBar(BuildContext context, String? message, {bool isError = true}) {
  // First, remove any existing dialogs/snackbars

  if (!isError) {
    ScaffoldMessenger.of(context).clearSnackBars();

    // Check if keyboard is visible
    // final isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    // final bottomMargin = isKeyboardOpen ? MediaQuery.of(context).viewInsets.bottom + 100 : 100;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          key: UniqueKey(),
          content: Text("$message"),
          margin: const EdgeInsets.only(right: 20, left: 20, bottom: 20),
          behavior: SnackBarBehavior.floating,
          dismissDirection: DismissDirection.down,

          backgroundColor: isError ? Colors.red : Colors.green,
        ),
      );
  } else {
    // if (Navigator.of(context, rootNavigator: true).canPop()) {
    //   Navigator.of(context, rootNavigator: true).pop();
    // }

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        Future.delayed(const Duration(seconds: 3), () {
          if (Navigator.of(context).canPop()) Navigator.of(context).pop();
        });

        final mediaQuery = MediaQuery.of(context);
        final bottomPadding = mediaQuery.viewInsets.bottom;

        return Stack(
          children: [
            Positioned(
              bottom: bottomPadding + 20,
              left: 20,
              right: 20,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                  decoration: BoxDecoration(
                    color: isError ? Colors.redAccent : Colors.green,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4))],
                  ),
                  child: Row(
                    children: [
                      Icon(isError ? Icons.error : Icons.check_circle, color: Colors.white),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(message ?? "", style: const TextStyle(color: Colors.white)),
                      ),
                      GestureDetector(
                        onTap: () {
                          if (Navigator.of(context).canPop()) {
                            Navigator.of(context).pop();
                          }
                        },
                        child: const Icon(Icons.close, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
