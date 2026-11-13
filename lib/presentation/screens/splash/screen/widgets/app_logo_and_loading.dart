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
          SvgPicture.asset(
            'assets/svg/splash_icon.svg',
            colorFilter: ColorFilter.mode(
                Theme.of(context).colorScheme.primaryContainer,
                BlendMode.srcIn),
            width: 90,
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
