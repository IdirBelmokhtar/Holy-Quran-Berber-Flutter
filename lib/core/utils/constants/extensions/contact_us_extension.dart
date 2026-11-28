import 'dart:developer' show log;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_app_info/flutter_app_info.dart';
import 'package:url_launcher/url_launcher.dart';

import 'custom_error_snackBar.dart';

const String contactEmail = 'belmokhtaridir@gmail.com';

extension ContactUsExtension on void {
  Future<void> contactUs({required BuildContext context}) async {
    final info = AppInfo.of(context);
    const String stringText =
        '| يرجى كتابة أي ملاحظة أو إستفسار دون حذف المعلومات التي في الأعلى، جزاكم الله خيرًا |';
    final String text = '''-----------------------------------\n'''
        '''تطبيق: ${info.package.appName}\n'''
        '''الإصدار: ${info.package.versionWithoutBuild}\n'''
        '''النظام: ${info.platform.operatingSystem}-${info.platform.version}\n'''
        '''-----------------------------------\n'''
        '''$stringText\n\n\n''';
    String uri =
        'mailto:$contactEmail?subject=${Uri.encodeComponent(info.package.appName)}&body=${Uri.encodeComponent(text)}';
    if (await canLaunchUrl(Uri.parse(uri))) {
      await launchUrl(Uri.parse(uri));
    } else {
      // No mail app: give the address instead of a button that does nothing.
      log('No email client found');
      await Clipboard.setData(const ClipboardData(text: contactEmail));
      if (context.mounted) {
        context.showCustomErrorSnackBar(
          'emailCopied'.trParams({'email': contactEmail}),
          isDone: true,
        );
      }
    }
  }
}
