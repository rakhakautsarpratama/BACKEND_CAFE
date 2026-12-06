import 'package:flutter/material.dart';
import '../constants/api_constants.dart';
import '../constants/colors.dart';

void showServerSettingsDialog(BuildContext context, {VoidCallback? onSaved}) {
  final ipController = TextEditingController(text: ApiConstants.baseUrl);
  showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.dns_rounded, color: AppColors.primary),
            SizedBox(width: 8),
            Text('Pengaturan Server API', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pilih preset koneksi atau ketik IP laptop secara manual:',
                style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.cloud_done_rounded, size: 14, color: AppColors.primary),
                    label: const Text('☁️ Cloud (Vercel)', style: TextStyle(fontSize: 11)),
                    backgroundColor: AppColors.sageLight,
                    onPressed: () {
                      setDialogState(() {
                        ipController.text = ApiConstants.cloudApiUrl;
                      });
                    },
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.phone_android_rounded, size: 14, color: AppColors.primary),
                    label: const Text('📱 HP Fisik (Wi-Fi)', style: TextStyle(fontSize: 11)),
                    backgroundColor: AppColors.sageLight,
                    onPressed: () {
                      setDialogState(() {
                        ipController.text = 'http://${ApiConstants.defaultLocalIp}:5000/api';
                      });
                    },
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.smart_toy_rounded, size: 14, color: Color(0xFF10B981)),
                    label: const Text('🤖 Emulator (10.0.2.2)', style: TextStyle(fontSize: 11)),
                    backgroundColor: const Color(0xFFDCFCE7),
                    onPressed: () {
                      setDialogState(() {
                        ipController.text = 'http://10.0.2.2:5000/api';
                      });
                    },
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.laptop_rounded, size: 14, color: Color(0xFF3B82F6)),
                    label: const Text('💻 Localhost (PC)', style: TextStyle(fontSize: 11)),
                    backgroundColor: const Color(0xFFEFF6FF),
                    onPressed: () {
                      setDialogState(() {
                        ipController.text = 'http://localhost:5000/api';
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: ipController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  hintText: 'http://${ApiConstants.defaultLocalIp}:5000/api',
                  labelText: 'URL Server Backend',
                  prefixIcon: const Icon(Icons.link_rounded, size: 20),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final navigator = Navigator.of(ctx);
              await ApiConstants.setCustomBaseUrl(ipController.text);
              navigator.pop();
              messenger.showSnackBar(
                SnackBar(
                  content: Text('Base URL diatur ke: ${ApiConstants.baseUrl}'),
                  backgroundColor: AppColors.success,
                ),
              );
              onSaved?.call();
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    ),
  );
}
