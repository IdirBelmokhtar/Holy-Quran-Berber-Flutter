part of '../quran.dart';

class QuranPages extends StatelessWidget {
  QuranPages({Key? key}) : super(key: key);
  final quranCtrl = QuranController.instance;
  final bookmarkCtrl = BookmarksController.instance;

  @override
  Widget build(BuildContext context) {
    NotificationManager().updateBookProgress(
      'quran'.tr,
      'notifyQuranBody'.trParams({
        'currentPageNumber': '${quranCtrl.state.currentPageNumber.value}',
      }),
      quranCtrl.state.currentPageNumber.value,
    );
    return InkWell(
      onTap: () => quranCtrl.clearSelection(),
      child: Container(
        height: MediaQuery.sizeOf(context).height,
        child: Focus(
          focusNode: quranCtrl.state.quranPageRLFocusNode,
          autofocus: true,
          onKeyEvent: (node, event) =>
              quranCtrl.controlRLByKeyboard(node, event),
          // Tablet/desktop landscape: two facing pages, like a book.
          child: LayoutBuilder(
            builder: (context, constraints) {
              final spread = BookSpread.use(context, constraints);
              BookSpread.report(spread);
              if (spread) {
                return PreloadPageView.builder(
                  key: const ValueKey('hafs_spread'),
                  controller: quranCtrl.spreadPageController(),
                  itemCount: BookSpread.spreadCount,
                  scrollDirection: Axis.horizontal,
                  physics: const ClampingScrollPhysics(),
                  onPageChanged: (spread) =>
                      quranCtrl.pageChanged(BookSpread.firstPageOf(spread) - 1),
                  itemBuilder: (_, spread) => BookSpreadView(
                    spread: spread,
                    background: quranCtrl.backgroundColor,
                    pageBuilder: (page) => Container(
                      color: quranCtrl.backgroundColor,
                      child: TextBuild(pageIndex: page - 1),
                    ),
                  ),
                );
              }
              // The page is laid out for the area it really has (e.g. next
              // to the translation panel), not for the whole screen.
              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(size: constraints.biggest),
                child: PreloadPageView.builder(
                  key: const ValueKey('hafs_single'),
                  controller: quranCtrl.getPageController(context),
                  itemCount: 604,
                  scrollDirection: Axis.horizontal,
                  physics: const ClampingScrollPhysics(),
                  onPageChanged: quranCtrl.pageChanged,
                  itemBuilder: (_, index) {
                    return !quranCtrl.state.isPageMode.value
                        ? _regularModeWidget(context, index)
                        : _pageModeWidget(context, index);
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _pageModeWidget(BuildContext context, int pageIndex) {
    return
    // Responsive.isMobile(context) || Responsive.isMobileLarge(context)
    //     ?
    Center(
      child: pageIndex.isEven
          ? RightPage(child: TextBuild(pageIndex: pageIndex))
          : LeftPage(child: TextBuild(pageIndex: pageIndex)),
    );
    // : Center(
    //     child: pageIndex.isEven
    //         ? RightPage(
    //             child: Focus(
    //               focusNode: quranCtrl.state.quranPageUDFocusNode,
    //               onKeyEvent: (node, event) =>
    //                   quranCtrl.controlUDByKeyboard(node, event),
    //               child: Padding(
    //                 padding: const EdgeInsets.symmetric(
    //                   horizontal: 32.0,
    //                 ),
    //                 child: TextBuild(pageIndex: pageIndex),
    //               ),
    //             ),
    //           )
    //         : LeftPage(
    //             child: Focus(
    //               focusNode: quranCtrl.state.quranPageUDFocusNode,
    //               onKeyEvent: (node, event) =>
    //                   quranCtrl.controlUDByKeyboard(node, event),
    //               child: Padding(
    //                 padding: const EdgeInsets.symmetric(
    //                   horizontal: 32.0,
    //                 ),
    //                 child: TextBuild(pageIndex: pageIndex),
    //               ),
    //             ),
    //           ));
  }

  Widget _regularModeWidget(BuildContext context, int pageIndex) {
    final size = MediaQuery.sizeOf(context);
    return
    // Responsive.isMobile(context) || Responsive.isMobileLarge(context)
    //     ?
    Center(
      child: pageIndex.isEven
          ? Container(
              height: size.height,
              color: quranCtrl.backgroundColor,
              child: TextBuild(pageIndex: pageIndex),
            )
          : Container(
              height: size.height,
              color: quranCtrl.backgroundColor,
              child: TextBuild(pageIndex: pageIndex),
            ),
    );
    // : Center(
    //     child: pageIndex.isEven
    //         ? Container(
    //             height: MediaQuery.sizeOf(context).height,
    //             color: quranCtrl.backgroundColor,
    //             child: Focus(
    //               focusNode: quranCtrl.state.quranPageUDFocusNode,
    //               onKeyEvent: (node, event) =>
    //                   quranCtrl.controlUDByKeyboard(node, event),
    //               child: Padding(
    //                 padding: const EdgeInsets.symmetric(
    //                   horizontal: 32.0,
    //                 ),
    //                 child: TextBuild(pageIndex: pageIndex),
    //               ),
    //             ),
    //           )
    //         : Container(
    //             height: MediaQuery.sizeOf(context).height,
    //             color: quranCtrl.backgroundColor,
    //             child: Focus(
    //               focusNode: quranCtrl.state.quranPageUDFocusNode,
    //               onKeyEvent: (node, event) =>
    //                   quranCtrl.controlUDByKeyboard(node, event),
    //               child: Padding(
    //                 padding: const EdgeInsets.symmetric(
    //                   horizontal: 32.0,
    //                 ),
    //                 child: TextBuild(pageIndex: pageIndex),
    //               ),
    //             ),
    //           ));
  }
}
