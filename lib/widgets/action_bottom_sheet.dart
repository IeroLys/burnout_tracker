import 'package:flutter/material.dart';

class ActionBottomSheet extends StatelessWidget {
  final String title;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool showDelete; // Для системных пресетов удалять нельзя

  const ActionBottomSheet({
    super.key,
    required this.title,
    required this.onEdit,
    required this.onDelete,
    this.showDelete = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? Colors.white24 : Colors.black;
    final itemBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;
    final bottomPadding = MediaQuery.of(context).padding.bottom + 16.0;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding, left: 20, right: 20, top: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title.toUpperCase(),
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 1, color: textColor),
          ),
          const SizedBox(height: 20),
          
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
              onEdit();
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 15),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: itemBg,
                border: Border.all(color: borderColor, width: 1),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.edit_outlined, size: 18, color: textColor),
                  const SizedBox(width: 8),
                  Text('Редактировать', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: textColor)),
                ],
              ),
            ),
          ),
          
          if (showDelete)
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
                onDelete();
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 15),
                decoration: BoxDecoration(
                  color: itemBg,
                  border: Border.all(color: borderColor, width: 1),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.delete_outline, size: 18, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Удалить', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.red)),
                  ],
                ),
              ),
            ),
          
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}