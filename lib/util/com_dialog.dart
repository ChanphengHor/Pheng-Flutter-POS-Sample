// import 'package:flutter/material.dart';
//
// import 'dialog_handling.dart';
//
// DialogHandling showAlertConfirm(
//     BuildContext context, {
//       String title = "",
//       String message = "",
//       List<Widget> Function(DialogHandling handle)? actionsBuilder,
//       VoidCallback? onConfirm,
//       bool absorbPointers = true,
//       Color dimColor = const Color(0x73000000), // ~45% black
//       bool dismissible = true
//     }) {
//   final overlay = Overlay.of(context);
//
//   late DialogHandling handle;
//
//   final entry = OverlayEntry(
//     builder: (ctx) {
//       // Use caller-provided actions or a default OK that dismisses via handle.
//       final actions = actionsBuilder?.call(handle) ??
//           <Widget>[
//             TextButton(
//               onPressed: () => {
//                 handle.dismiss(),
//                 onConfirm?.call()
//               },
//               child: const Text('Ok'),
//             ),
//           ];
//
//       return Stack(
//         children: [
//           // Barrier: dim + optional tap-to-dismiss
//           Positioned.fill(
//             child: GestureDetector(
//               onTap: dismissible ? () => handle.dismiss() : null,
//               child: AbsorbPointer(
//                 // If dismissible, let the barrier receive taps;
//                 // otherwise absorb them to block the UI behind.
//                 absorbing: absorbPointers && !dismissible,
//                 child: ColoredBox(color: dimColor),
//               ),
//             ),
//           ),
//           // Dialog
//           Center(
//             child: Material(
//               type: MaterialType.transparency,
//               child: AlertDialog(
//                 title: Text(title),
//                 content: Text(message),
//                 actions: actions,
//               ),
//             ),
//           ),
//         ],
//       );
//     },
//   );
//
//   // Create the handle BEFORE any user interaction can occur.
//   handle = DialogHandling(entry);
//
//   overlay.insert(entry);
//   return handle;
// }
