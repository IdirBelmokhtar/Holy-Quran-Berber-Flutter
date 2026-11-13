import 'package:url_launcher/url_launcher.dart';

extension LaunchFacebookUrlExtension on void {
  Future<void> launchFacebookUrl() async {
    String uri = 'https://www.facebook.com/idir.belmokhtar/';
    if (await canLaunchUrl(Uri.parse(uri))) {
      await launchUrl(Uri.parse(uri));
    } else {
      print("No url client found");
    }
  }
}
