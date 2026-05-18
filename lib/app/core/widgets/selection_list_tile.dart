import 'package:flutter/material.dart';

/// 설정 페이지에서 단일 선택 옵션을 표시하는 공통 ListTile.
class SelectionListTile extends StatelessWidget {
  final String label;
  final String? description;
  final bool isSelected;
  final VoidCallback onTap;

  const SelectionListTile({
    super.key,
    required this.label,
    this.description,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      subtitle: description != null
          ? Text(description!, style: const TextStyle(fontSize: 12, color: Colors.grey))
          : null,
      trailing: isSelected ? const Icon(Icons.check, color: Colors.blue) : null,
      onTap: onTap,
    );
  }
}
