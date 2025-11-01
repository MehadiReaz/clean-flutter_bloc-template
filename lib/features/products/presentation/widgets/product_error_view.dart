import 'dart:developer';

import 'package:flutter/material.dart';

/// Widget displayed when an error occurs while loading products
class ProductErrorView extends StatelessWidget {
  final String message;
  final int? statusCode;
  final VoidCallback onRetry;

  const ProductErrorView({
    super.key,
    required this.message,
    this.statusCode,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final displayMessage = message.isNotEmpty ? message : 'An unknown error occurred';
    final displayCode = statusCode ?? 0;
    log('ProductErrorView: $displayMessage (Status Code: $displayCode)');
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 72,
              color: Colors.red[300],
            ),
            const SizedBox(height: 24),
            Text(
              'Oops! Something went wrong',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              displayMessage,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            if (displayCode != 0) ...[
              const SizedBox(height: 8),
              Text(
                'Error Code: $displayCode',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.grey[500],
                    ),
              ),
            ],
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
