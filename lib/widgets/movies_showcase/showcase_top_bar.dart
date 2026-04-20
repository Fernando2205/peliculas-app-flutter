import 'package:flutter/material.dart';

class ShowcaseTopBar extends StatelessWidget {
  const ShowcaseTopBar({
    super.key,
    required this.profileImageFuture,
    required this.onOpenQrScanner,
    required this.onOpenQrHistory,
    required this.onLogout,
  });

  final Future<String> profileImageFuture;
  final VoidCallback onOpenQrScanner;
  final VoidCallback onOpenQrHistory;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 10, 15, 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          IconButton(
            tooltip: 'Leer QR',
            onPressed: onOpenQrScanner,
            icon: const Icon(
              Icons.qr_code_scanner_rounded,
              color: Colors.white70,
            ),
          ),
          IconButton(
            tooltip: 'Historial QR',
            onPressed: onOpenQrHistory,
            icon: const Icon(Icons.history_rounded, color: Colors.white70),
          ),
          FutureBuilder<String>(
            future: profileImageFuture,
            builder: (context, snapshot) {
              final imgUrl = snapshot.data ?? '';
              return Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFA78BFA).withValues(alpha: 0.5),
                    width: 1.5,
                  ),
                  image: imgUrl.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(imgUrl),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: imgUrl.isEmpty
                    ? const Icon(
                        Icons.person,
                        color: Color(0xFFA78BFA),
                        size: 20,
                      )
                    : null,
              );
            },
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.white70),
            onPressed: onLogout,
          ),
        ],
      ),
    );
  }
}
