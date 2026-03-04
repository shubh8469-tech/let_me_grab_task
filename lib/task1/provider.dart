import 'dart:async';
import 'dart:developer';
import 'package:flutter/cupertino.dart';
import 'AnimationPage.dart';

class SlideshowProvider extends ChangeNotifier {
  final List<SlideData> slides;
  final PageController pageController = PageController();

  double pageOpacity = 1.0;
  bool _isLoopingBack = false;
  Timer? _timer;

  final Map<int, bool> _entered = {};
  final Map<int, bool> _loaded = {};

  SlideshowProvider(this.slides) {
    _startAutoScroll();
  }

  bool isEntered(int index) => _entered[index] ?? false;
  bool isLoaded(int index) => _loaded[index] ?? false;

  void ensureSlideAnimationsStarted(int index) {
    if (_entered[index] == true && _loaded[index] == true) return;

    if (_entered[index] != true) {
      Future.delayed(Duration(milliseconds: index == 0 ? 100 : 0), () {
        _entered[index] = true;
        notifyListeners();
      });
    }

    if (_loaded[index] != true) {
      log('index-> $index ${_loaded[index]}');
      Future.delayed(Duration(milliseconds: 1500), () {
        _loaded[index] = true;
        notifyListeners();
      });
    }
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!pageController.hasClients || _isLoopingBack) return;

      final currentPage = pageController.page?.round() ?? 0;

      if (currentPage >= slides.length - 1) {
        _isLoopingBack = true;
        pageOpacity = 0.9;
        notifyListeners();

        Future.delayed(const Duration(milliseconds: 1500)).then((_) {
          if (!pageController.hasClients) {
            _isLoopingBack = false;
            return;
          }

          _entered.clear();
          _loaded.clear();

          pageController.jumpToPage(0);
          pageOpacity = 1.0;
          _isLoopingBack = false;

          notifyListeners();
        });
        return;
      }

      pageController.nextPage(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    });
  }

  void skip() {
    _timer?.cancel();
    if (pageController.hasClients) {
      pageController.jumpToPage(slides.length - 1);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    pageController.dispose();
    super.dispose();
  }
}