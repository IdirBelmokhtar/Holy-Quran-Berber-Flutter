part of '../../splash.dart';

class AppLogoAndLoading extends StatelessWidget {
  const AppLogoAndLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Stack(
        alignment: Alignment.center,
        children: [
          AppLogo(
            size: 90,
            color: Theme.of(context).colorScheme.primaryContainer,
          ),
          Transform.translate(
            offset: const Offset(0, 30),
            child: RotatedBox(
              quarterTurns: 2,
              child: customLottie(LottieConstants.assetsLottieSplashLoading,
                  width: 250.0),
            ),
          ),
        ],
      ),
    );
  }
}
