import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class DateDivider extends StatelessWidget {
  final String date;

  const DateDivider({super.key, required this.date});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: Divider(
              color: AppTheme.borderSubtle,
              thickness: 1,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              date,
              style: AppTheme.label.copyWith(
                fontSize: 10,
                color: AppTheme.textHint,
              ),
            ),
          ),
          Expanded(
            child: Divider(
              color: AppTheme.borderSubtle,
              thickness: 1,
            ),
          ),
        ],
      ),
    );
  }
}
