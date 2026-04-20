import 'package:flutter/material.dart';

class AsyncLoadingState extends StatelessWidget {
  const AsyncLoadingState({
    super.key,
    this.height,
    this.message,
    this.indicatorColor = Colors.white24,
    this.messageStyle,
  });

  final double? height;
  final String? message;
  final Color indicatorColor;
  final TextStyle? messageStyle;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircularProgressIndicator(color: indicatorColor),
        if (message != null && message!.trim().isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            message!,
            textAlign: TextAlign.center,
            style:
                messageStyle ??
                const TextStyle(color: Colors.white54, fontSize: 13),
          ),
        ],
      ],
    );

    if (height != null) {
      return SizedBox(
        height: height,
        child: Center(child: content),
      );
    }

    return Center(child: content);
  }
}

class AsyncCenteredState extends StatelessWidget {
  const AsyncCenteredState({
    super.key,
    required this.message,
    this.title,
    this.icon = Icons.info_outline_rounded,
    this.iconColor = Colors.white54,
    this.messageStyle,
    this.titleStyle,
    this.height,
    this.horizontalPadding = 20,
    this.onRetry,
    this.retryLabel = 'Reintentar',
  });

  final String message;
  final String? title;
  final IconData icon;
  final Color iconColor;
  final TextStyle? messageStyle;
  final TextStyle? titleStyle;
  final double? height;
  final double horizontalPadding;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor),
          const SizedBox(height: 8),
          if (title != null && title!.trim().isNotEmpty) ...[
            Text(
              title!,
              textAlign: TextAlign.center,
              style:
                  titleStyle ??
                  const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
          ],
          Text(
            message,
            textAlign: TextAlign.center,
            style:
                messageStyle ??
                const TextStyle(color: Colors.white54, fontSize: 13),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(retryLabel),
            ),
          ],
        ],
      ),
    );

    if (height != null) {
      return SizedBox(
        height: height,
        child: Center(child: content),
      );
    }

    return Center(child: content);
  }
}

class AsyncCardState extends StatelessWidget {
  const AsyncCardState({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.error_outline_rounded,
    this.iconColor = Colors.white54,
    this.titleStyle,
    this.messageStyle,
    this.padding = const EdgeInsets.all(16),
    this.backgroundColor,
    this.borderColor,
    this.borderRadius = 14,
    this.onRetry,
    this.retryLabel = 'Reintentar',
  });

  final String title;
  final String message;
  final IconData icon;
  final Color iconColor;
  final TextStyle? titleStyle;
  final TextStyle? messageStyle;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderRadius;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final resolvedBackground =
        backgroundColor ?? Colors.white.withValues(alpha: 0.05);
    final resolvedBorder = borderColor ?? Colors.white.withValues(alpha: 0.08);

    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: resolvedBackground,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: resolvedBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style:
                    titleStyle ??
                    const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            message,
            style:
                messageStyle ??
                const TextStyle(color: Colors.white54, fontSize: 12.5),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(retryLabel),
            ),
          ],
        ],
      ),
    );
  }
}
